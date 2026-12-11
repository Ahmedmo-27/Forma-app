import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/env.dart';
import '../l10n/l10n.dart';
import 'action_feedback.dart';

/// Opens the Forma privacy policy in the browser, in the app's language.
Future<void> openPrivacyPolicy(BuildContext context) async {
  final uri = Env.privacyPolicyUri(Localizations.localeOf(context).languageCode);
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) showActionSnack(context, context.l10n.loadFailed, error: true);
}
