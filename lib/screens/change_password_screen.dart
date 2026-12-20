import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../l10n/l10n.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import '../widgets/action_feedback.dart';

/// Change password. With [forced] it is the first screen after signing in with
/// the password the gym sent (mustChangePassword), and there is no way back.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, this.forced = false});

  final bool forced;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Same rule as validateMemberPassword() on the backend.
  String? _validateNew(String? v) {
    final l10n = context.l10n;
    final value = v ?? '';
    if (value.length < 8) return l10n.useAtLeast8;
    if (!RegExp(r'[A-Za-z]').hasMatch(value) || !RegExp(r'\d').hasMatch(value)) {
      return l10n.useLetterAndNumber;
    }
    if (value == _current.text) return l10n.differentPassword;
    return null;
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await SessionScope.read(context).changePassword(_current.text, _next.text);
      if (!mounted) return;
      showActionSnack(context, context.l10n.passwordChanged);
      if (!widget.forced) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = actionErrorText(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.changePassword),
        automaticallyImplyLeading: !widget.forced,
        actions: [
          if (widget.forced)
            TextButton(onPressed: () => SessionScope.read(context).logout(), child: Text(l10n.signOut)),
        ],
      ),
      body: PageWidth(child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s16, AppSpace.gutter, AppSpace.s24),
          children: [
            if (widget.forced) ...[
              Text(l10n.welcomeChoosePassword, style: text.bodyLarge?.copyWith(height: 1.5)),
              const SizedBox(height: AppSpace.s24),
            ],
            if (_error != null) ...[
              AppAlert(tone: Tone.error, icon: Icons.error_outline, message: _error!),
              const SizedBox(height: AppSpace.s16),
            ],
            _PasswordField(
              controller: _current,
              label: l10n.currentPassword,
              autofill: AutofillHints.password,
              validator: (v) => (v ?? '').isEmpty ? l10n.currentPasswordRequired : null,
            ),
            const SizedBox(height: AppSpace.s24),
            _PasswordField(
              controller: _next,
              label: l10n.newPassword,
              helper: l10n.newPasswordHelper,
              autofill: AutofillHints.newPassword,
              validator: _validateNew,
            ),
            const SizedBox(height: AppSpace.s16),
            _PasswordField(
              controller: _confirm,
              label: l10n.confirmNewPassword,
              autofill: AutofillHints.newPassword,
              last: true,
              onSubmitted: _saving ? null : _save,
              validator: (v) => v != _next.text ? l10n.passwordsDoNotMatch : null,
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
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                child: BusySwap(busy: _saving, child: Text(l10n.savePassword)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A password field with its label above and a show/hide button.
class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.validator,
    required this.autofill,
    this.helper,
    this.last = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final String autofill;
  final FormFieldValidator<String> validator;
  final bool last;
  final VoidCallback? onSubmitted;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
          child: Text(widget.label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
        ),
        TextFormField(
          controller: widget.controller,
          obscureText: !_show,
          autofillHints: [widget.autofill],
          textInputAction: widget.last ? TextInputAction.done : TextInputAction.next,
          onFieldSubmitted: widget.last ? (_) => widget.onSubmitted?.call() : null,
          decoration: InputDecoration(
            helperText: widget.helper,
            helperMaxLines: 2,
            prefixIcon: const Icon(Icons.lock_outline, size: 20),
            suffixIcon: IconButton(
              tooltip: _show ? l10n.hidePassword : l10n.showPassword,
              icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
              onPressed: () => setState(() => _show = !_show),
            ),
          ),
          validator: widget.validator,
        ),
      ],
    );
  }
}
