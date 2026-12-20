import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../core/api_client.dart';
import '../l10n/l10n.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../ui/page_width.dart';
import '../widgets/action_feedback.dart';

/// Opens the camera, reads the class QR shown by staff and checks the member in.
/// The server picks the package: only one that includes this class is used.
Future<void> scanClassQr(BuildContext context) async {
  final raw = await Navigator.of(context).push<String>(
    MaterialPageRoute(builder: (_) => const _ClassScanScreen(), fullscreenDialog: true),
  );
  if (raw == null || !context.mounted) return;
  final l10n = context.l10n;
  if (!raw.contains('classCheckIn=')) {
    showActionSnack(context, l10n.classScanNotClassCode, error: true);
    return;
  }
  try {
    final res = await SessionScope.read(context).classCheckIn(raw);
    if (!context.mounted) return;
    final left = res['sessionCreditsLeft'];
    showActionSnack(context, left is num ? l10n.classScanDoneCredits(left.toInt()) : l10n.classScanDone);
    SessionScope.read(context).refreshProfile().ignore();
  } catch (e) {
    if (!context.mounted) return;
    final expired = e is ApiException && e.code == 'CLASS_QR_EXPIRED';
    showActionSnack(context, expired ? l10n.classScanExpired : actionErrorText(context, e), error: true);
  }
}

class _ClassScanScreen extends StatefulWidget {
  const _ClassScanScreen();

  @override
  State<_ClassScanScreen> createState() => _ClassScanScreenState();
}

class _ClassScanScreenState extends State<_ClassScanScreen> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    final value = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
    if (value == null || value.isEmpty) return;
    _done = true;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.classScanTitle)),
      body: PageWidth(child: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, _) => Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSpace.s24),
                child: Text(l10n.classScanCameraFailed, textAlign: TextAlign.center),
              ),
            ),
          ),
          PositionedDirectional(
            start: AppSpace.s16,
            end: AppSpace.s16,
            bottom: AppSpace.s32,
            child: Text(
              l10n.classScanHint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, shadows: [Shadow(blurRadius: 6)]),
            ),
          ),
        ],
      )),
    );
  }
}
