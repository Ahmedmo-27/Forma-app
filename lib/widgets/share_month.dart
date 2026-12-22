import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show DeviceGestureSettings;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/l10n.dart';
import '../models/coaching.dart';
import '../screens/coaching/coaching_screen.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/app_type.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import 'action_feedback.dart';

/// Shows a member's month as a picture they can share. [days] are the days of the month with a visit. [streak] is the weeks in a row up to now, so only for the
/// current month. Records are looked up when the gym has My training on.
Future<void> shareVisitMonth(
  BuildContext context, {
  required DateTime month,
  required int visits,
  required Set<int> days,
  int? streak,
}) {
  final session = SessionScope.read(context);
  Future<int> records() async {
    if (!session.appConfig.modules.training) return 0;
    final key = DateKey.of(month).substring(0, 7);
    try {
      final overview = (await coachingApiFor(session).training()).overview;
      return overview.records.where((r) => r.beatsEarlier && r.date.startsWith(key)).length;
    } catch (_) {
      return 0; // The picture is fine without them.
    }
  }

  final l10n = context.l10n;
  return showShareMonth(
    context,
    month: month,
    days: days,
    stats: [(visits, l10n.reportVisits), if ((streak ?? 0) > 0) (streak!, l10n.progressWeekStreak)],
    records: records(),
  );
}

/// The sheet itself: the picture as it will be sent, and the button. The first of [stats] is drawn large.
Future<void> showShareMonth(
  BuildContext context, {
  required DateTime month,
  required List<(int, String)> stats,
  Set<int> days = const {},
  Future<int>? records,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => ShareMonthSheet(month: month, stats: stats, days: days, records: records),
);

class ShareMonthSheet extends StatefulWidget {
  const ShareMonthSheet({super.key, required this.month, required this.stats, this.days = const {}, this.records, this.send, this.pick});

  final DateTime month;
  final List<(int, String)> stats;

  /// Days with a visit, drawn as dots; empty leaves it out.
  final Set<int> days;

  /// New records that month, when they take a moment to load.
  final Future<int>? records;

  /// For tests; the phone's share sheet otherwise.
  final Future<void> Function(Uint8List png)? send;
  final Future<Uint8List?> Function(ImageSource source)? pick;

  @override
  State<ShareMonthSheet> createState() => _ShareMonthSheetState();
}

class _ShareMonthSheetState extends State<ShareMonthSheet> {
  final _picture = GlobalKey();
  final _button = GlobalKey();
  int _records = 0;
  bool _busy = false;
  ui.Image? _photo;

  /// Why the last photo could not be used.
  String? _photoError;

  /// Only the numbers, to place on top of a story. Saved, not shared: many apps turn the see-through part black.
  bool _seeThrough = false;

  @override
  void initState() {
    super.initState();
    widget.records?.then((n) {
      if (mounted) setState(() => _records = n);
    });
  }

  static Future<Uint8List?> _pickFromPhone(ImageSource source) async =>
      (await ImagePicker().pickImage(source: source, maxWidth: 2160, maxHeight: 2160, imageQuality: 90))?.readAsBytes();

  @override
  void dispose() {
    _photo?.dispose();
    super.dispose();
  }

  /// The photo stays on the phone: it is only drawn into the picture.
  Future<void> _pickPhoto(ImageSource source) async {
    final l10n = context.l10n;
    ui.Image? photo;
    var error = l10n.errImageUnreadable;
    try {
      final bytes = await (widget.pick ?? _pickFromPhone)(source);
      if (bytes == null || !mounted) return;
      photo = await decodeImageFromList(bytes);
    } on PlatformException catch (e) {
      // image_picker: camera_access_denied, photo_access_denied, camera_access_restricted…
      if (e.code.contains('_access_')) error = l10n.errPhotoAccess;
    } catch (_) {} // Not a picture.
    if (!mounted) return photo?.dispose();
    setState(() {
      _photoError = photo == null ? error : null;
      if (photo == null) return;
      _setPhoto(photo);
      _seeThrough = false;
    });
  }

  /// The old one goes once the frame that still draws it is over.
  void _setPhoto(ui.Image? photo) {
    final old = _photo;
    _photo = photo;
    if (old != null) WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    ui.Image? image;
    try {
      final boundary = _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      image = await boundary.toImage(pixelRatio: 3); // 1080 wide
      final png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      if (!mounted) return;
      final send = widget.send ?? (_seeThrough ? _saveToPhotos : _sendToPhone);
      await send(png);
      if (_seeThrough && mounted) {
        showActionSnack(context, context.l10n.shareSaved);
        Navigator.of(context).pop();
        return;
      }
    } catch (_) {
      if (!mounted) return;
      showActionSnack(context, _seeThrough ? context.l10n.shareSaveFailed : context.l10n.shareFailed, error: true);
      Navigator.of(context).pop(); // The sheet would cover the message.
      return;
    } finally {
      image?.dispose();
    }
    if (mounted) setState(() => _busy = false);
  }

  String get _fileName => DateKey.of(widget.month).substring(0, 7);

  Future<void> _saveToPhotos(Uint8List png) => Gal.putImageBytes(png, name: _fileName);

  Future<void> _sendToPhone(Uint8List png) {
    // An iPad opens its share sheet from the button, and fails without this.
    final box = _button.currentContext!.findRenderObject()! as RenderBox;
    return SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(png, mimeType: 'image/png')],
        fileNameOverrides: ['$_fileName.png'],
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: IgnorePointer(
                ignoring: _busy,
                child: ColoredBox(
                  // Behind the picture, not in it: white numbers need something dark to be seen on.
                  color: _seeThrough ? Colors.black54 : Colors.transparent, // literal-ok: preview only
                  child: RepaintBoundary(
                    key: _picture,
                    child: _MonthPicture(
                      month: widget.month,
                      days: widget.days,
                      photo: _photo,
                      seeThrough: _seeThrough,
                      stats: [...widget.stats, if (_records > 0) (_records, l10n.reportRecords)],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s8),
          if (_photo != null && !_seeThrough) Text(l10n.profilePhotoEditHint, textAlign: TextAlign.center),
          if (_photoError case final error?) AppAlert(tone: Tone.error, message: error),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final (icon, label, onTap) in [
                (Icons.photo_camera_outlined, l10n.profilePhotoCamera, () => _pickPhoto(ImageSource.camera)),
                (Icons.photo_library_outlined, l10n.profilePhotoGallery, () => _pickPhoto(ImageSource.gallery)),
                if (!_seeThrough) (Icons.layers_outlined, l10n.shareSeeThrough, () => setState(() => _seeThrough = true)),
                if (_photo != null || _seeThrough)
                  (
                    Icons.palette_outlined,
                    l10n.shareGymColours,
                    () => setState(() {
                      _setPhoto(null);
                      _seeThrough = false;
                    }),
                  ),
              ])
                TextButton.icon(onPressed: _busy ? null : onTap, icon: Icon(icon), label: Text(label)),
            ],
          ),
          const SizedBox(height: AppSpace.s8),
          FilledButton(
            key: _button,
            onPressed: _busy ? null : _share,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSpace.targetMin)),
            child: BusySwap(busy: _busy, child: Text(_seeThrough ? l10n.shareSave : l10n.shareAction)),
          ),
        ],
      ),
    );
  }
}

/// The picture: a story (9:16), the same size whatever the phone or its text size. Everything sits in the middle, clear of
/// the bars that story apps draw over the top and bottom. Nothing that identifies the member: no name, member number, QR or weight.
class _MonthPicture extends StatelessWidget {
  const _MonthPicture({required this.month, required this.stats, required this.days, this.photo, this.seeThrough = false});

  final DateTime month;
  final List<(int, String)> stats;
  final Set<int> days;

  /// The member's own photo behind the numbers; the gym's colours otherwise.
  final ui.Image? photo;

  /// No background at all, and shorter, since it goes on top of another picture.
  final bool seeThrough;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final branding = SessionScope.of(context).gym;
    final gym = branding?.name ?? '';
    final (hero, heroLabel) = stats.first;
    final ink = photo == null && !seeThrough ? r.onPrimary : Colors.white; // literal-ok: over a photo
    // Keeps white readable on a bright story.
    final shadows = seeThrough ? const [Shadow(color: Colors.black54, blurRadius: 6)] : null; // literal-ok: over a photo
    TextStyle? on(TextStyle? style, [FontWeight? weight]) => style?.copyWith(color: ink, fontWeight: weight, shadows: shadows);
    final content = Column(
      children: [
        Text(AppDates.month(context, month), style: on(text.headlineSmall, FontWeight.w800)),
        const Spacer(),
        if (days.isNotEmpty) ...[
          CustomPaint(
            size: const Size(264, 184),
            painter: _MonthDots(month: month, days: days, color: ink, dir: Directionality.of(context), shadow: seeThrough),
          ),
          const Spacer(),
        ],
        Text(
          '$hero',
          style: ScoreText.score.copyWith(color: ink, shadows: shadows, fontSize: days.isEmpty ? 190 : 112), // literal-ok: a fixed-size picture
        ),
        Text(heroLabel, style: on(text.titleLarge, FontWeight.w800)),
        const SizedBox(height: AppSpace.s16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (value, label) in stats.skip(1))
              Expanded(
                child: Column(
                  children: [
                    Text('$value', style: on(ScoreText.stat)),
                    Text(label, textAlign: TextAlign.center, style: on(text.labelMedium)),
                  ],
                ),
              ),
          ],
        ),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // On a plain tile, so a logo of any colour shows.
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpace.s4),
              decoration: BoxDecoration(color: r.surface, borderRadius: BorderRadius.circular(AppRadius.md)),
              child: GymLogo(name: gym, url: branding?.logoUrl, size: 32),
            ),
            const SizedBox(width: AppSpace.s12),
            Flexible(
              child: Text(
                gym,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: on(text.titleMedium, FontWeight.w800),
              ),
            ),
          ],
        ),
      ],
    );
    final padding = EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s32, vertical: seeThrough ? AppSpace.s16 : AppSpace.s64);
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: 360,
        height: seeThrough ? 520 : 640,
        child: seeThrough
            ? Padding(padding: padding, child: content)
            : photo == null
            // Sharp corners: see-through ones turn black in some apps.
            ? BrandBlock(radius: 0, padding: padding, child: content)
            : Stack(
                fit: StackFit.expand,
                children: [
                  _MovablePhoto(key: ObjectKey(photo), photo: photo!, size: const Size(360, 640)),
                  // Touches go through to the photo.
                  IgnorePointer(
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: .5), // literal-ok: dark enough for white text on any photo
                      child: Padding(padding: padding, child: content),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// The member's photo, always covering [size]: a drag moves it and a pinch zooms it.
class _MovablePhoto extends StatefulWidget {
  const _MovablePhoto({super.key, required this.photo, required this.size});

  final ui.Image photo;
  final Size size;

  @override
  State<_MovablePhoto> createState() => _MovablePhotoState();
}

class _MovablePhotoState extends State<_MovablePhoto> {
  late final Size _covering = () {
    final (w, h) = (widget.photo.width.toDouble(), widget.photo.height.toDouble());
    return Size(w, h) * math.max(widget.size.width / w, widget.size.height / h);
  }();
  // Starts in the middle.
  late final _view = TransformationController(
    Matrix4.translationValues((widget.size.width - _covering.width) / 2, (widget.size.height - _covering.height) / 2, 0),
  );

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MediaQuery(
    // Reacts to a shorter drag than the sheet does, or an up-and-down drag would close the sheet instead.
    data: MediaQuery.of(context).copyWith(gestureSettings: const DeviceGestureSettings(touchSlop: 4)),
    child: InteractiveViewer(
      transformationController: _view,
      constrained: false,
      minScale: 1,
      maxScale: 5,
      child: SizedBox.fromSize(
        size: _covering,
        child: RawImage(image: widget.photo, fit: BoxFit.fill, filterQuality: FilterQuality.medium),
      ),
    ),
  );
}

/// The month as a dot per day in calendar rows (weeks start on Saturday), solid on the days trained.
class _MonthDots extends CustomPainter {
  const _MonthDots({required this.month, required this.days, required this.color, required this.dir, required this.shadow});

  final DateTime month;
  final Set<int> days;
  final Color color;
  final TextDirection dir;
  final bool shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final blanks = (DateTime(month.year, month.month).weekday + 1) % 7; // Saturday = 0.
    final count = DateTime(month.year, month.month + 1, 0).day;
    final rows = ((blanks + count) / 7).ceil();
    Offset at(int day) {
      final cell = blanks + day - 1;
      final x = (cell % 7 + .5) * size.width / 7;
      return Offset(dir == TextDirection.ltr ? x : size.width - x, (cell ~/ 7 + .5) * size.height / rows);
    }

    for (var d = 1; d <= count; d++) {
      if (shadow && days.contains(d)) {
        const blur = MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawCircle(at(d), 13, Paint()..color = Colors.black54..maskFilter = blur); // literal-ok: over a photo
      }
      canvas.drawCircle(at(d), 13, Paint()..color = days.contains(d) ? color : color.withValues(alpha: .16));
    }
  }

  @override
  bool shouldRepaint(_MonthDots old) => old.month != month || old.days != days || old.color != color || old.dir != dir || old.shadow != shadow;
}
