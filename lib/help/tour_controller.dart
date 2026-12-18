import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/session_controller.dart';
import 'tour_catalog.dart';

/// GlobalKeys for tour targets, made on first use. Put one on a widget at the
/// screen's call site with a per-screen id; never inside a shared widget, since
/// IndexedStack keeps every tab mounted and a key may only be used once.
abstract final class TourKeys {
  static final _keys = <String, GlobalKey>{};
  static GlobalKey of(String id) => _keys.putIfAbsent(id, () => GlobalKey(debugLabel: 'tour:$id'));
  static GlobalKey? existing(String id) => _keys[id];
}

/// Runs one guided tour at a time (ported from the Mind Space walkthrough).
///
/// The shell registers [selectTab] / [currentTab]; screens register actions with
/// [bind]. The overlay listens and draws the spotlight on [hole].
class TourController extends ChangeNotifier {
  TourController._();
  static final TourController instance = TourController._();

  final navigatorKey = GlobalKey<NavigatorState>();
  late final NavigatorObserver observer = _TourObserver(this);

  /// Set by HomeShell: switch to a shell tab (and My activity inner tab).
  void Function(String tab, String? section)? selectTab;

  /// Set by HomeShell: the shell tab on screen.
  String Function()? currentTab;

  SessionController? _session;
  final _actions = <String, VoidCallback>{};

  TourScenario? scenario;
  List<TourStep> steps = const [];
  int index = 0;

  /// The target of the current step isn't on screen yet.
  bool waiting = false;

  /// Gave up waiting: the card shows without a spotlight.
  bool noTarget = false;

  bool get active => scenario != null;
  TourStep? get current => active && index < steps.length ? steps[index] : null;
  bool get isLast => index >= steps.length - 1;

  /// ~1.5 s of looking before an optional step is skipped or a fallback is used.
  static const _graceTries = 12;

  Timer? _poll;
  int _tries = 0;
  bool _selfPopping = false;

  /// Which of the step's target / alts was last found on screen.
  String? _visible;

  @visibleForTesting
  String? get visibleId => _visible;

  /// The tab the tour last switched to; switching again would rebuild My activity.
  (String, String?)? _lastDest;
  DateTime? _lastScroll;
  DateTime? _lastNext;

  /// Watches the session: the tour stops if it is no longer available
  /// (the gym switched a module off), on sign-out or a forced password change.
  void attach(SessionController session) {
    if (identical(session, _session)) return;
    _session?.removeListener(_onSession);
    _session = session..addListener(_onSession);
  }

  void _onSession() {
    final s = _session;
    if (!active || s == null) return;
    // AppConfig is rebuilt on every refresh, so compare availability, not identity.
    if (s.status != SessionStatus.signedIn || s.mustChangePassword) return stop();
    // Also stop when the gym switched a screen of this tour off (e.g. Shop during the overview).
    String targets(List<TourStep> list) => list.map((x) => x.target).join(',');
    if (targets(scenario!.stepsFor(s.appConfig, s.profile)) != targets(steps)) stop();
  }

  /// "Next" on [target] runs [action]. Actions only navigate (switch tab, push a
  /// screen); never book, pay, send or delete.
  void bind(String target, VoidCallback action) => _actions[target] = action;

  /// Removes [action] if it is still the one bound (a newer screen may have rebound it).
  void unbind(String target, VoidCallback action) {
    if (_actions[target] == action) _actions.remove(target);
  }

  // ---- per-account memory ----

  /// `<gym-slug>.<member-id>` or `<gym-slug>.g<id>`: unique per gym and person.
  String? get _user => _session?.lastUsername;

  Future<Set<String>> completed() async {
    final user = _user;
    if (user == null) return {};
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('tour_done_$user') ?? const []).toSet();
  }

  Future<void> _markDone(String id) async {
    final user = _user;
    if (user == null) return;
    final prefs = await SharedPreferences.getInstance();
    final done = (prefs.getStringList('tour_done_$user') ?? const []).toSet()..add(id);
    await prefs.setStringList('tour_done_$user', done.toList());
  }

  /// True once per account: the first-run overview offer may show. Marks it shown.
  Future<bool> claimFirstRunOffer() async {
    final user = _user;
    if (user == null) return false;
    final prefs = await SharedPreferences.getInstance();
    final key = 'tour_offered_$user';
    if (prefs.getBool(key) == true) return false;
    await prefs.setBool(key, true);
    return true;
  }

  // ---- running ----

  void start(String id) {
    final s = _session;
    final sc = scenarioById(id);
    if (s == null || sc == null) return;
    final list = sc.stepsFor(s.appConfig, s.profile);
    if (list.isEmpty) return;
    // Tours start from the shell: close any screen on top (Help, package detail).
    _selfPopping = true;
    navigatorKey.currentState?.popUntil((r) => r.isFirst);
    _selfPopping = false;
    scenario = sc;
    steps = list;
    index = 0;
    _lastDest = null;
    _lastNext = null;
    _lastScroll = null;
    _enterStep();
  }

  void stop() {
    if (!active) return;
    _poll?.cancel();
    scenario = null;
    steps = const [];
    index = 0;
    waiting = false;
    noTarget = false;
    notifyListeners();
  }

  void next() {
    final step = current;
    if (step == null) return;
    final now = clock.now();
    if (_lastNext != null && now.difference(_lastNext!) < const Duration(milliseconds: 300)) return;
    _lastNext = now;
    if (isLast) {
      // "Done" on a tappable target does the tap (e.g. ends on the My plan tab).
      final action = step.blockAction ? null : _actions[_visible ?? step.target];
      unawaited(_markDone(scenario!.id));
      stop();
      action?.call();
      return;
    }
    // No action when the next step points at the same widget (Shop's flat list
    // shows "browse" and "open a package" on the first card).
    final nextIds = [steps[index + 1].target, ...steps[index + 1].alts];
    if (!step.blockAction && !nextIds.contains(_visible)) _actions[_visible ?? step.target]?.call();
    index++;
    _enterStep();
  }

  /// A tap inside the spotlight: the same as Next, unless the step only explains.
  void onHoleTap() {
    if (current?.blockAction == false) next();
  }

  void _enterStep() {
    final step = current;
    final s = _session;
    if (step == null || s == null) return;
    if (step.tab != null) {
      final dest = resolveTab(s.appConfig, step.tab!);
      if (dest != null && (dest != _lastDest || currentTab?.call() != dest.$1)) {
        _lastDest = dest;
        selectTab?.call(dest.$1, dest.$2);
      }
    }
    _seek();
  }

  /// The target left the screen after it was found (a list reloaded): look again.
  void refind() {
    if (current != null && !waiting && !noTarget) _seek();
  }

  void _seek() {
    waiting = true;
    noTarget = false;
    _visible = null;
    _tries = 0;
    notifyListeners();
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(milliseconds: 120), (_) => _tick());
  }

  void _tick() {
    final step = current;
    if (step == null) {
      _poll?.cancel();
      return;
    }
    if (hole() != null) {
      // On a fallback, keep looking: the real section may still be loading.
      final standIn = step.fallbacks.contains(_visible);
      if (!standIn) _poll?.cancel();
      if (standIn && !waiting) return;
      waiting = false;
      notifyListeners();
      return;
    }
    _tries++;
    // ~1.5 s for runtime-only targets, ~6 s for the rest (data still loading).
    if (_tries < (step.optional ? _graceTries : 50)) return;
    _poll?.cancel();
    if (step.optional) {
      if (isLast) {
        unawaited(_markDone(scenario!.id));
        stop();
      } else {
        index++;
        _enterStep();
      }
      return;
    }
    // Never stuck: explain the step without a spotlight.
    waiting = false;
    noTarget = true;
    notifyListeners();
  }

  /// Where the current step's target is on screen, or null while it isn't
  /// visible (other tab, under a pushed screen, mid-animation, scrolling in).
  Rect? hole({bool scroll = true}) {
    final step = current;
    if (step == null) return null;
    final s = _session;
    if (step.tab != null && s != null) {
      final dest = resolveTab(s.appConfig, step.tab!);
      // IndexedStack keeps hidden tabs laid out: only measure the visible one.
      if (dest == null || currentTab?.call() != dest.$1) return null;
    }
    for (final id in [step.target, ...step.alts, if (_tries >= _graceTries) ...step.fallbacks]) {
      final rect = _rectOf(id, scroll);
      if (rect != null) {
        _visible = id;
        return rect;
      }
    }
    return null;
  }

  /// Under a child of an [IndexedStack] that is not the one on show. (Not Visibility.of:
  /// this runs from a timer, outside build, and must not add a dependency.)
  static bool _inHiddenStackChild(BuildContext ctx) {
    final trail = <Widget>[ctx.widget];
    var hidden = false;
    ctx.visitAncestorElements((e) {
      final w = e.widget;
      if (w is IndexedStack && w.index != null && w.index! < w.children.length) {
        final shown = w.children[w.index!];
        if (!trail.any((x) => identical(x, shown))) hidden = true;
      }
      trail.add(w);
      return !hidden;
    });
    return hidden;
  }

  Rect? _rectOf(String id, bool scroll) {
    final ctx = TourKeys.existing(id)?.currentContext;
    if (ctx == null || !ctx.mounted) return null;
    // A hidden tab of the shell's IndexedStack keeps its size: never spotlight it.
    if (_inHiddenStackChild(ctx)) return null;
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize || box.size.isEmpty) return null;
    final route = ModalRoute.of(ctx);
    if (route != null) {
      if (!route.isCurrent) return null; // Covered by a pushed screen.
      if (route.animation?.isCompleted == false) return null;
      if (route.secondaryAnimation?.isDismissed == false) return null;
    }
    final media = MediaQuery.maybeOf(navigatorKey.currentContext ?? ctx);
    final screen = media?.size ?? Size.zero;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final offScreen = rect.right <= 0 || rect.left >= screen.width || rect.bottom <= 0 || rect.top >= screen.height;
    if (offScreen && !scroll) return null;
    if (scroll && media != null) {
      final safeTop = media.padding.top + kToolbarHeight;
      final safeBottom = screen.height - media.padding.bottom - 96;
      // Below the fold too (a card further down Home): scroll it in, not give up.
      final outside = offScreen || rect.top < safeTop || rect.bottom > safeBottom;
      final now = clock.now();
      if (outside && (_lastScroll == null || now.difference(_lastScroll!) > const Duration(milliseconds: 400))) {
        _lastScroll = now;
        final reduce = media.disableAnimations;
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.35,
          duration: reduce ? Duration.zero : const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
        );
        return null; // Measure again after the scroll.
      }
    }
    return offScreen ? null : rect;
  }

  void _onPopped() {
    // The member pressed back during a tour: they want out.
    if (active && !_selfPopping) stop();
  }
}

class _TourObserver extends NavigatorObserver {
  _TourObserver(this.controller);
  final TourController controller;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => controller._onPopped();
}
