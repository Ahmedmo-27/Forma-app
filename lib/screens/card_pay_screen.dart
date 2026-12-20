import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../l10n/l10n.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../models/member_actions.dart';
import '../state/session_scope.dart';
import '../widgets/action_feedback.dart';
import '../ui/ui.dart';
import '../widgets/catalog_widgets.dart';

/// Shows the gym's card payment page and calls [onReturn] once the payment
/// provider sends the payer back to [CardCheckout.returnUrl].
typedef CheckoutViewBuilder = Widget Function(BuildContext context, CardCheckout checkout, void Function(Uri url) onReturn);

enum _Stage { ready, paying, checking, done }

/// Pay one order by card on the gym's own payment page (Paymob), inside the app.
///
/// The app never sees the card: the provider's page takes it, then tells the
/// gym's server, which marks the order paid and starts the package (or confirms
/// the class). The app only stops at the return page and asks the server how
/// the order stands.
class CardPayScreen extends StatefulWidget {
  const CardPayScreen({super.key, required this.order, this.checkoutViewBuilder, this.pollInterval = const Duration(milliseconds: 1500)});

  final MyOrder order;

  /// Tests replace the web page; the app uses [CardCheckoutWebView].
  final CheckoutViewBuilder? checkoutViewBuilder;
  final Duration pollInterval;

  @override
  State<CardPayScreen> createState() => _CardPayScreenState();
}

class _CardPayScreenState extends State<CardPayScreen> {
  late MyOrder _order = widget.order;
  _Stage _stage = _Stage.ready;
  CardCheckout? _checkout;
  bool _starting = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    if (_order.isPaid) _stage = _Stage.done;
  }

  Future<void> _start() async {
    setState(() => _starting = true);
    try {
      final checkout = await SessionScope.read(context).startCardCheckout(_order.id);
      if (!mounted) return;
      setState(() {
        _checkout = checkout;
        _order = checkout.order;
        _stage = _Stage.paying;
      });
    } catch (e) {
      if (mounted) {
        showActionSnack(context, actionErrorText(context, e), error: true);
        await _refresh();
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _refresh() async {
    try {
      final fresh = await SessionScope.read(context).order(_order.id);
      if (mounted) setState(() => _order = fresh);
    } catch (_) {
      // Keep what we have; the member can pull to refresh in My orders.
    }
  }

  /// The provider sent the payer back: ask the server until it has the answer.
  Future<void> _onReturn(Uri _) async {
    if (_stage != _Stage.paying) return;
    setState(() {
      _stage = _Stage.checking;
      _changed = true;
    });
    final session = SessionScope.read(context);
    for (var i = 0; i < 8; i++) {
      try {
        final fresh = await session.order(_order.id);
        if (!mounted) return;
        _order = fresh;
        if (fresh.isPaid || fresh.cardFailure != null || fresh.status != 'pending_payment') break;
      } catch (_) {
        // Network blip: try again on the next tick.
      }
      await Future<void>.delayed(widget.pollInterval);
      if (!mounted) return;
    }
    if (mounted) setState(() => _stage = _Stage.done);
  }

  void _close() => Navigator.of(context).pop(_changed);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    // On the provider's page the bar turns ink: it frames someone else's page as part of the app.
    final ink = _stage == _Stage.paying;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // Leaving the payment page goes back to the summary, not out of the screen.
        if (_stage == _Stage.paying) {
          setState(() => _stage = _Stage.ready);
          _refresh();
          return;
        }
        if (_stage != _Stage.checking) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ink ? r.bar : null,
          foregroundColor: ink ? r.onBar : null,
          // The theme pins icon and title colours to ink, so the ink bar sets its own.
          iconTheme: ink ? IconThemeData(color: r.onBar) : null,
          titleTextStyle: ink ? Theme.of(context).appBarTheme.titleTextStyle?.copyWith(color: r.onBar) : null,
          shape: ink ? const Border() : null,
          systemOverlayStyle: ink ? SystemUiOverlayStyle.light : null,
          title: ink
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, size: 18, color: r.onBar),
                    const SizedBox(width: AppSpace.s8),
                    Text(l10n.payByCard),
                  ],
                )
              : Text(l10n.payByCard),
          leading: _stage == _Stage.paying
              ? IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.cancel,
                  onPressed: () {
                    setState(() => _stage = _Stage.ready);
                    _refresh();
                  },
                )
              : null,
        ),
        body: PageWidth(child: switch (_stage) {
          _Stage.paying when _checkout != null =>
            (widget.checkoutViewBuilder ?? _defaultView)(context, _checkout!, _onReturn),
          _Stage.checking => _Checking(text: l10n.cardChecking),
          _Stage.done => _Result(order: _order, onTryAgain: _start, onDone: _close, busy: _starting),
          _ => _Summary(order: _order, busy: _starting, onPay: _start),
        }),
      ),
    );
  }

  static Widget _defaultView(BuildContext context, CardCheckout checkout, void Function(Uri) onReturn) =>
      CardCheckoutWebView(checkout: checkout, onReturn: onReturn);
}

class _Summary extends StatelessWidget {
  const _Summary({required this.order, required this.busy, required this.onPay});
  final MyOrder order;
  final bool busy;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final amount = order.amount != null ? formatAmount(order.amount!) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s8, AppSpace.gutter, AppSpace.s24),
            children: [
              if (order.cardFailure != null) ...[
                AppAlert(tone: Tone.error, icon: Icons.error_outline, message: l10n.cardDeclined(order.cardFailure!)),
                const SizedBox(height: AppSpace.s16),
              ],
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.itemName, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    if (order.slotStartAt != null) ...[
                      const SizedBox(height: AppSpace.s4),
                      Text(AppDates.dateTime(context, order.slotStartAt!), style: text.bodySmall?.copyWith(color: r.muted)),
                    ],
                    if (order.amount != null) ...[
                      const SizedBox(height: AppSpace.s12),
                      PriceText(order.amount, size: 56),
                    ],
                    const SizedBox(height: AppSpace.s4),
                    Text(l10n.orderNumber(order.orderNo), style: text.bodySmall?.copyWith(color: r.muted)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.s16),
              Text(order.isPackage ? l10n.cardPackageHint : l10n.cardClassHint, style: text.bodyMedium),
              if (order.expiresAt != null) ...[
                const SizedBox(height: AppSpace.s8),
                Text(
                  l10n.cardHeldUntil(AppDates.dateTime(context, order.expiresAt!)),
                  style: text.bodySmall?.copyWith(color: r.muted),
                ),
              ],
              if (!order.needsCardPayment) ...[
                const SizedBox(height: AppSpace.s16),
                EmptyState(icon: Icons.block, message: l10n.orderNotPayable),
              ],
            ],
          ),
        ),
        if (order.needsCardPayment)
          _BottomAction(
            note: l10n.cardSecureNote,
            child: PressScale(
              builder: (_, states) => FilledButton.icon(
                statesController: states,
                onPressed: busy ? null : onPay,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                icon: BusySwap(busy: busy, child: const Icon(Icons.lock_outline)),
                label: Text(amount != null ? l10n.payAmountByCard(amount) : l10n.payByCard),
              ),
            ),
          ),
      ],
    );
  }
}

/// Sticky bottom band holding the screen's one main button.
class _BottomAction extends StatelessWidget {
  const _BottomAction({required this.child, this.note});
  final Widget child;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: r.surface,
        border: Border(top: BorderSide(color: r.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpace.s12).copyWith(start: AppSpace.gutter, end: AppSpace.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              child,
              if (note != null) ...[
                const SizedBox(height: AppSpace.s8),
                Text(
                  note!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: r.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Checking extends StatelessWidget {
  const _Checking({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsetsDirectional.all(AppSpace.s32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 40, height: 40, child: CircularProgressIndicator(strokeWidth: 3)),
          const SizedBox(height: AppSpace.s24),
          Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    ),
  );
}

/// One large status (paid, failed, still pending, closed) and one action.
class _Result extends StatelessWidget {
  const _Result({required this.order, required this.onTryAgain, required this.onDone, required this.busy});
  final MyOrder order;
  final VoidCallback onTryAgain;
  final VoidCallback onDone;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final (Tone tone, IconData icon, String title, String body) = order.isPaid
        ? (
            Tone.success,
            Icons.check_rounded,
            l10n.cardPaidTitle,
            order.needsGym
                ? l10n.cardPaidNeedsGym
                : order.status == 'fulfilled'
                ? (order.isPackage ? l10n.cardPaidPackage : l10n.cardPaidClass)
                : l10n.cardPaidFinishing,
          )
        : order.cardFailure != null
        ? (Tone.error, Icons.close_rounded, l10n.cardFailedTitle, l10n.cardDeclined(order.cardFailure!))
        : order.needsCardPayment
        ? (Tone.warning, Icons.hourglass_top_rounded, l10n.cardPendingTitle, l10n.cardPendingBody)
        : (Tone.neutral, Icons.info_outline, l10n.cardClosedTitle, l10n.orderNotPayable);
    final (badge, onBadge) = tone.filled(r);
    final retry = !order.isPaid && order.needsCardPayment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s24, vertical: AppSpace.s48),
            children: [
              Center(
                child: Semantics(
                  label: title,
                  excludeSemantics: true,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
                    child: Icon(icon, size: 52, color: onBadge),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.s24),
              Text(title, textAlign: TextAlign.center, style: text.headlineSmall),
              const SizedBox(height: AppSpace.s8),
              Text(body, textAlign: TextAlign.center, style: text.bodyLarge?.copyWith(height: 1.5)),
              const SizedBox(height: AppSpace.s16),
              if (order.isPaid && order.cardLast4 != null)
                Text(l10n.cardEnding(order.cardLast4!), textAlign: TextAlign.center, style: text.bodySmall?.copyWith(color: r.muted)),
              Text(l10n.orderNumber(order.orderNo), textAlign: TextAlign.center, style: text.bodySmall?.copyWith(color: r.muted)),
            ],
          ),
        ),
        _BottomAction(
          child: retry
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      onPressed: busy ? null : onTryAgain,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                      child: Text(l10n.tryAgain),
                    ),
                    const SizedBox(height: AppSpace.s4),
                    TextButton(onPressed: onDone, child: Text(l10n.done)),
                  ],
                )
              : FilledButton(
                  onPressed: onDone,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  child: Text(l10n.done),
                ),
        ),
      ],
    );
  }
}

/// The provider's hosted card page. Only https pages load; the return page
/// itself is never loaded: the app takes over as soon as it is requested.
class CardCheckoutWebView extends StatefulWidget {
  const CardCheckoutWebView({super.key, required this.checkout, required this.onReturn});
  final CardCheckout checkout;
  final void Function(Uri url) onReturn;

  @override
  State<CardCheckoutWebView> createState() => _CardCheckoutWebViewState();
}

class _CardCheckoutWebViewState extends State<CardCheckoutWebView> {
  late final WebViewController _controller;
  int _progress = 0;

  @override
  void initState() {
    super.initState();
    final returnUrl = widget.checkout.returnUrl;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
        onNavigationRequest: (request) {
          if (isReturnUrl(request.url, returnUrl)) {
            widget.onReturn(Uri.parse(request.url));
            return NavigationDecision.prevent;
          }
          return isAllowedCheckoutUrl(request.url) ? NavigationDecision.navigate : NavigationDecision.prevent;
        },
      ))
      ..loadRequest(Uri.parse(widget.checkout.checkoutUrl));
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_progress < 100) LinearProgressIndicator(value: _progress == 0 ? null : _progress / 100),
        ],
      );
}

/// The provider is sending the payer back to the gym (any query string).
bool isReturnUrl(String url, String returnUrl) {
  final at = Uri.tryParse(url);
  final want = Uri.tryParse(returnUrl);
  if (at == null || want == null) return false;
  return at.scheme == want.scheme && at.host == want.host && at.port == want.port && at.path == want.path;
}

/// Card pages, 3-D Secure and bank pages: https only.
bool isAllowedCheckoutUrl(String url) => const {'https', 'about'}.contains(Uri.tryParse(url)?.scheme);
