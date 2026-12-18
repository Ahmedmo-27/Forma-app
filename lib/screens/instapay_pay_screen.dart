import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/upload_limits.dart';
import '../l10n/l10n.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../models/app_config.dart';
import '../models/member_actions.dart';
import '../state/session_scope.dart';
import '../widgets/action_feedback.dart';
import '../ui/ui.dart';
import '../widgets/catalog_widgets.dart';
import '../widgets/order_progress.dart';

/// "jpg", "png" or "webp" from the file's first bytes; null for anything else.
String? imageExtension(List<int> bytes) {
  bool starts(List<int> sig, [int at = 0]) =>
      bytes.length >= at + sig.length && [for (var i = 0; i < sig.length; i++) bytes[at + i] == sig[i]].every((x) => x);
  if (starts([0xFF, 0xD8, 0xFF])) return 'jpg';
  if (starts([0x89, 0x50, 0x4E, 0x47])) return 'png';
  if (starts([0x52, 0x49, 0x46, 0x46]) && starts([0x57, 0x45, 0x42, 0x50], 8)) return 'webp';
  return null;
}

/// Pay one order by InstaPay: the amount, the order number to put in the
/// transfer note, where to send the money (copy buttons, or the gym's payment
/// link), then "Send screenshot". After that it shows where the check stands.
///
/// There is no InstaPay merchant API: staff compare the screenshot with their
/// account in the App inbox and approve or reject it.
class InstapayPayScreen extends StatefulWidget {
  const InstapayPayScreen({super.key, required this.order});

  final MyOrder order;

  @override
  State<InstapayPayScreen> createState() => _InstapayPayScreenState();
}

class _InstapayPayScreenState extends State<InstapayPayScreen> {
  late MyOrder _order = widget.order;
  bool _sending = false;
  bool _changed = false;

  Future<void> _refresh() async {
    try {
      final fresh = await SessionScope.read(context).order(_order.id);
      if (mounted) setState(() => _order = fresh);
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) showActionSnack(context, context.l10n.copiedLabel);
  }

  Future<void> _openLink(String link) async {
    final uri = Uri.tryParse(link);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) showActionSnack(context, context.l10n.loadFailed, error: true);
  }

  Future<void> _sendScreenshot() async {
    final l10n = context.l10n;
    final session = SessionScope.read(context);
    XFile? picked;
    try {
      // Scaled down on the phone: a receipt stays readable well under the server's limit.
      picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1800, maxHeight: 3200, imageQuality: 85);
    } on PlatformException {
      if (mounted) showActionSnack(context, l10n.errImageUnreadable, error: true);
      return;
    }
    if (picked == null || !mounted) return;
    if (overUploadLimit(await picked.length())) {
      if (mounted) showActionSnack(context, l10n.uploadTooBig(uploadMaxMb), error: true);
      return;
    }
    setState(() => _sending = true);
    try {
      final bytes = await picked.readAsBytes();
      // The server checks the extension against the content; name it by what it is.
      final ext = imageExtension(bytes);
      if (ext == null) {
        if (mounted) showActionSnack(context, l10n.errImageUnreadable, error: true);
        return;
      }
      final name = 'transfer.$ext';
      final updated = await session.uploadPaymentProof(_order.id, bytes: bytes, filename: name);
      if (!mounted) return;
      setState(() {
        _order = updated;
        _changed = true;
      });
      showActionSnack(context, l10n.proofSent);
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = SessionScope.of(context).appConfig.instapay;
    final order = _order;
    final stepper = orderStepperFor(context, order);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.payByInstapay)),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s8, AppSpace.gutter, AppSpace.s32),
            children: [
              _StatusAlert(order: order),
              if (stepper != null) ...[
                const SizedBox(height: AppSpace.s16),
                stepper,
              ],
              const SizedBox(height: AppSpace.s16),
              _AmountCard(order: order, onCopied: () => showActionSnack(context, l10n.copiedLabel)),
              if (order.needsProof) ...[
                if (details != null)
                  _Destination(details: details, onCopy: _copy, onOpenLink: _openLink)
                else
                  EmptyState(icon: Icons.block, message: l10n.errNotAvailable),
              ],
            ],
          ),
        ),
        // The one main action stays on screen while the member reads the details.
        bottomNavigationBar: order.needsProof
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: FormaRoles.of(context).bg,
                  border: Border(top: BorderSide(color: FormaRoles.of(context).border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s12, AppSpace.gutter, AppSpace.s12),
                    child: _UploadTile(
                      busy: _sending,
                      label: _sending
                          ? l10n.sendingScreenshot
                          : order.rejectionReason != null
                          ? l10n.sendNewScreenshot
                          : l10n.sendScreenshot,
                      onTap: _sendScreenshot,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

/// Where the order stands, as one alert.
class _StatusAlert extends StatelessWidget {
  const _StatusAlert({required this.order});
  final MyOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (Tone tone, IconData icon, String text) = switch (order.status) {
      'pending_payment' when order.rejectionReason != null =>
        (Tone.error, Icons.error_outline, l10n.proofRejected(order.rejectionReason!)),
      'pending_payment' => (
        Tone.warning,
        Icons.schedule,
        order.expiresAt != null ? l10n.proofDueBy(AppDates.dateTime(context, order.expiresAt!)) : l10n.instapaySteps,
      ),
      'awaiting_verification' => (Tone.info, Icons.hourglass_top, l10n.proofSent),
      'paid' => (Tone.success, Icons.verified_outlined, l10n.paymentConfirmed),
      'fulfilled' => (Tone.success, Icons.check_circle_outline, l10n.orderStatusDone),
      _ => (Tone.neutral, Icons.info_outline, l10n.orderClosedNote),
    };
    return AppAlert(tone: tone, icon: icon, message: text);
  }
}

/// What is being paid, the amount, and the reference to put in the transfer note.
class _AmountCard extends StatelessWidget {
  const _AmountCard({required this.order, required this.onCopied});
  final MyOrder order;
  final VoidCallback onCopied;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(order.itemName, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          if (order.amount != null) ...[
            const SizedBox(height: AppSpace.s12),
            Text(l10n.instapayAmount.toUpperCase(), style: text.labelSmall),
            const SizedBox(height: AppSpace.s2),
            PriceText(order.amount, size: 44),
          ],
          const SizedBox(height: AppSpace.s16),
          Text(l10n.instapayReference.toUpperCase(), style: text.labelSmall),
          const SizedBox(height: AppSpace.s8),
          OrderCode(orderNo: order.orderNo, onCopied: onCopied),
          if (order.needsProof) ...[
            const SizedBox(height: AppSpace.s8),
            Text(l10n.instapayReferenceHint, style: text.bodySmall?.copyWith(color: r.muted)),
          ],
        ],
      ),
    );
  }
}

/// The gym's InstaPay account: copyable rows, its payment link, and how to pay.
class _Destination extends StatelessWidget {
  const _Destination({required this.details, required this.onCopy, required this.onOpenLink});
  final InstapayDetails details;
  final ValueChanged<String> onCopy;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    Widget copy(String value) => IconButton(
      tooltip: l10n.copyLabel,
      icon: const Icon(Icons.content_copy, size: 20),
      onPressed: () => onCopy(value),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListGroup(
          header: l10n.instapaySendTo,
          children: [
            if (details.accountName != null)
              ListRow(icon: Icons.person_outline, title: details.accountName!, subtitle: l10n.instapayAccountName),
            if (details.ipa != null)
              ListRow(
                icon: Icons.alternate_email,
                title: details.ipa!,
                titleLtr: true,
                subtitle: l10n.instapayAddress,
                trailing: copy(details.ipa!),
              ),
            if (details.mobile != null)
              ListRow(
                icon: Icons.phone_iphone,
                title: details.mobile!,
                titleLtr: true,
                subtitle: l10n.instapayMobile,
                trailing: copy(details.mobile!),
              ),
          ],
        ),
        if (details.paymentLink != null) ...[
          const SizedBox(height: AppSpace.s12),
          OutlinedButton.icon(
            onPressed: () => onOpenLink(details.paymentLink!),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            icon: const Icon(Icons.open_in_new),
            label: Text(l10n.openInstapay),
          ),
        ],
        const SizedBox(height: AppSpace.s12),
        Text(
          details.instructions ?? l10n.instapaySteps,
          style: text.bodyMedium?.copyWith(height: 1.5, color: r.muted),
        ),
      ],
    );
  }
}

/// The one main action: pick the transfer screenshot from the gallery.
class _UploadTile extends StatelessWidget {
  const _UploadTile({required this.busy, required this.label, required this.onTap});
  final bool busy;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      enabled: !busy,
      child: Material(
        color: r.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpace.s16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: r.primary, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: busy
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: r.onPrimary),
                        )
                      : Icon(Icons.upload_rounded, color: r.onPrimary),
                ),
                const SizedBox(width: AppSpace.s16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: r.onPrimaryContainer),
                      ),
                      const SizedBox(height: AppSpace.s2),
                      Text(
                        context.l10n.uploadScreenshotHint,
                        style: text.bodySmall?.copyWith(color: r.onPrimaryContainer),
                      ),
                      Text(
                        context.l10n.uploadHintPhoto,
                        style: text.bodySmall?.copyWith(color: r.onPrimaryContainer.withValues(alpha: 0.75)),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: r.onPrimaryContainer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
