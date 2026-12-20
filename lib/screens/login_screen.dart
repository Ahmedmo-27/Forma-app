import 'package:clock/clock.dart';
import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../l10n/l10n.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import '../widgets/privacy_link.dart';

/// The general Forma member sign-in, same form as the web portal
/// (Frontend/src/pages/memberPortal/MemberLogin.jsx): Forma navy + cream,
/// username `<gym>.<member id>` (guests: `<gym>.g<system id>`) and the password the gym sent on WhatsApp.
///
/// It is always Forma-styled (the app builds it with the Forma palette, light):
/// cream page, navy ink and button. The gym's palette takes over once sign-in
/// succeeds and the backend returns the gym's branding.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final _usernameRe = RegExp(r'^[a-z0-9][a-z0-9._-]*\.g?\d+$', caseSensitive: false);
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;
  bool _loading = false;
  String? _formError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = SessionScope.read(context);
    if (_username.text.isEmpty && session.lastUsername != null) {
      _username.text = session.lastUsername!;
    }
    _formError ??= session.signOutNotice;
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _formError = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await SessionScope.read(context).login(_username.text, _password.text);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _formError = switch (e) {
          _ when e.isMobileAppDisabled => e.message,
          _ when e.statusCode == 401 => context.l10n.wrongCredentials,
          _ when e.statusCode == 0 => context.l10n.errNoConnection,
          _ => e.message,
        };
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: PageWidth(child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s24, vertical: AppSpace.s32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _FormaWordmark(),
                      const SizedBox(height: AppSpace.s4),
                      Text(
                        l10n.platformTagline.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: text.labelSmall,
                      ),
                      const SizedBox(height: AppSpace.s32),
                      Text(l10n.memberSignIn, style: text.headlineMedium),
                      const SizedBox(height: AppSpace.s4),
                      Text(l10n.signInHint, style: text.bodyMedium?.copyWith(color: r.muted)),
                      const SizedBox(height: AppSpace.s24),
                      if (_formError != null) ...[
                        AppAlert(tone: Tone.error, icon: Icons.error_outline, message: _formError!),
                        const SizedBox(height: AppSpace.s16),
                      ],
                      _FieldLabel(l10n.usernameLabel),
                      TextFormField(
                        controller: _username,
                        autofillHints: const [AutofillHints.username],
                        autocorrect: false,
                        enableSuggestions: false,
                        keyboardType: TextInputType.visiblePassword, // no autocapitalize, no spaces
                        textInputAction: TextInputAction.next,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(
                          hintText: 'gym.1024',
                          prefixIcon: Icon(Icons.person_outline, size: 20),
                        ),
                        validator: (value) {
                          final v = (value ?? '').trim();
                          if (v.isEmpty) return l10n.usernameRequired;
                          if (!_usernameRe.hasMatch(v)) return l10n.usernameFormat;
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpace.s16),
                      _FieldLabel(l10n.passwordLabel),
                      TextFormField(
                        controller: _password,
                        obscureText: !_showPassword,
                        autofillHints: const [AutofillHints.password],
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _loading ? null : _submit(),
                        decoration: InputDecoration(
                          hintText: l10n.passwordHint,
                          prefixIcon: const Icon(Icons.lock_outline, size: 20),
                          suffixIcon: IconButton(
                            tooltip: _showPassword ? l10n.hidePassword : l10n.showPassword,
                            icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                            onPressed: () => setState(() => _showPassword = !_showPassword),
                          ),
                        ),
                        validator: (value) => (value ?? '').isEmpty ? l10n.passwordRequired : null,
                      ),
                      const SizedBox(height: AppSpace.s24),
                      PressScale(
                        builder: (_, states) => FilledButton.icon(
                          statesController: states,
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                          onPressed: _loading ? null : _submit,
                          iconAlignment: IconAlignment.end,
                          icon: BusySwap(busy: _loading, child: const Icon(Icons.arrow_forward, size: 18)),
                          label: Text(l10n.signIn),
                        ),
                      ),
                      const SizedBox(height: AppSpace.s16),
                      Text(
                        l10n.forgotPassword,
                        textAlign: TextAlign.center,
                        style: text.bodySmall?.copyWith(color: r.muted),
                      ),
                      const SizedBox(height: AppSpace.s48),
                      Center(
                        child: TextButton(
                          onPressed: () => openPrivacyPolicy(context),
                          child: Text(l10n.privacyPolicy),
                        ),
                      ),
                      Text(
                        l10n.copyright(clock.now().year),
                        textAlign: TextAlign.center,
                        style: text.bodySmall?.copyWith(color: r.subtle),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      )),
    );
  }
}

class _FormaWordmark extends StatelessWidget {
  const _FormaWordmark();

  @override
  Widget build(BuildContext context) {
    // Built from Logos/stacked_lookup.jpeg with the cream background removed.
    // The artwork is navy, so in dark mode it is tinted to the text colour.
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Center(
      child: Image.asset(
        'assets/branding/forma_logo_stacked.png',
        height: 112,
        semanticLabel: 'Forma',
        filterQuality: FilterQuality.medium,
        color: dark ? theme.colorScheme.onSurface : null,
        colorBlendMode: dark ? BlendMode.srcIn : null,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
    child: Text(text.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
  );
}
