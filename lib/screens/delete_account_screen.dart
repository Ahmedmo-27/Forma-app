import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../l10n/l10n.dart';
import '../widgets/action_feedback.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';

/// Deletes the member's app account (App Store and Google Play rule).
/// Says what goes and what the gym keeps, then asks for the password and a last confirmation.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _show = false;
  bool _deleting = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteAccountQuestion),
        content: Text(l10n.deleteAccountConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: FormaRoles.of(ctx).error),
            child: Text(l10n.deleteAccount),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _deleting = true);
    final session = SessionScope.read(context);
    final navigator = Navigator.of(context);
    try {
      await session.deleteAccount(_password.text, notice: l10n.accountDeletedNotice);
      // Signed out: the app shows the sign-in screen at the root.
      navigator.popUntil((route) => route.isFirst);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = actionErrorText(context, e));
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;

    Widget point(IconData icon, Color color, String body) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: AppSpace.s12),
          Expanded(child: Text(body, style: text.bodyMedium?.copyWith(height: 1.5))),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.deleteAccount)),
      body: PageWidth(child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s16, AppSpace.gutter, AppSpace.s24),
          children: [
            Text(l10n.deleteAccountIntro, style: text.bodyLarge?.copyWith(height: 1.5)),
            const SizedBox(height: AppSpace.s24),
            point(Icons.delete_outline, r.error, l10n.deleteAccountRemoves),
            point(Icons.store_outlined, r.muted, l10n.deleteAccountGymKeeps),
            point(Icons.refresh, r.muted, l10n.deleteAccountComeBack),
            const SizedBox(height: AppSpace.s16),
            if (_error != null) ...[
              AppAlert(tone: Tone.error, icon: Icons.error_outline, message: _error!),
              const SizedBox(height: AppSpace.s16),
            ],
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
              child: Text(l10n.passwordLabel.toUpperCase(), style: text.labelSmall),
            ),
            TextFormField(
              controller: _password,
              obscureText: !_show,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _deleting ? null : _delete(),
              decoration: InputDecoration(
                helperText: l10n.deleteAccountPasswordHelper,
                helperMaxLines: 2,
                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                suffixIcon: IconButton(
                  tooltip: _show ? l10n.hidePassword : l10n.showPassword,
                  icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                  onPressed: () => setState(() => _show = !_show),
                ),
              ),
              validator: (v) => (v ?? '').isEmpty ? l10n.passwordRequired : null,
            ),
          ],
        ),
      )),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: r.surface,
          border: Border(top: BorderSide(color: r.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s12, AppSpace.gutter, AppSpace.s12),
            child: PressScale(
              builder: (_, states) => FilledButton(
                statesController: states,
                onPressed: _deleting ? null : _delete,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: r.error,
                  foregroundColor: r.onError,
                ),
                child: BusySwap(busy: _deleting, color: r.error, child: Text(l10n.deleteAccount)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
