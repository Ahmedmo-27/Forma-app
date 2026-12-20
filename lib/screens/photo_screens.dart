import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;

import '../l10n/l10n.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../ui/ui.dart';
import '../widgets/action_feedback.dart';

/// The member's own picture, as large as the screen allows. Pinch to zoom.
class PhotoViewScreen extends StatelessWidget {
  const PhotoViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final url = SessionScope.of(context).profile?.member.photoUrl;
    final failed = Center(child: Text(l10n.profilePhotoLoadFailed));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profilePhotoTitle)),
      body: PageWidth(child: SafeArea(
        child: url == null
            ? failed
            : InteractiveViewer(
                maxScale: 5,
                child: SizedBox.expand(child: AppImage(url, fit: BoxFit.contain, fallback: failed)),
              ),
      )),
    );
  }
}

/// Moves, zooms and turns a picture inside a square, then saves what the square shows as the member's picture.
/// Pops true once saved.
class PhotoEditScreen extends StatefulWidget {
  const PhotoEditScreen({super.key, required this.load});

  final Future<Uint8List> Function() load;

  @override
  State<PhotoEditScreen> createState() => _PhotoEditScreenState();
}

class _PhotoEditScreenState extends State<PhotoEditScreen> {
  // Even a picture of pure noise stays under the server's 2 MB as PNG; above that it would cut the colours down.
  static const _savedPixels = 768;

  final _frame = GlobalKey();
  final _view = TransformationController();
  ui.Image? _image;
  int _turns = 0;
  double? _centredFor;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _view.dispose();
    _image?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    Uint8List? bytes;
    try {
      bytes = await widget.load();
      final image = await decodeImageFromList(bytes);
      if (!mounted) return image.dispose();
      setState(() => _image = image);
    } catch (_) {
      if (!mounted) return;
      final l10n = context.l10n;
      showActionSnack(context, bytes == null ? l10n.profilePhotoLoadFailed : l10n.errImageUnreadable, error: true);
      Navigator.of(context).pop();
    }
  }

  void _rotate() => setState(() {
    _turns = (_turns + 1) % 4;
    _centredFor = null;
  });

  Future<void> _save() async {
    final session = SessionScope.read(context);
    final boundary = _frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    setState(() => _saving = true);
    try {
      final shot = await boundary.toImage(pixelRatio: _savedPixels / boundary.size.width);
      final png = await shot.toByteData(format: ui.ImageByteFormat.png);
      shot.dispose();
      await session.uploadPhoto(bytes: png!.buffer.asUint8List(), filename: 'me.png');
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  Widget _crop(ui.Image image) => LayoutBuilder(
    builder: (context, box) {
      // Whole points, so the saved picture is exactly square.
      final side = math.min(box.maxWidth, box.maxHeight).floorToDouble();
      final sideways = _turns.isOdd;
      final w = (sideways ? image.height : image.width).toDouble();
      final h = (sideways ? image.width : image.height).toDouble();
      // The picture always covers the square, so no empty edge can be saved.
      final cover = side / math.min(w, h);
      final size = Size(w * cover, h * cover);
      if (_centredFor != side) {
        _centredFor = side;
        _view.value = Matrix4.translationValues((side - size.width) / 2, (side - size.height) / 2, 0);
      }
      return Center(
        child: SizedBox.square(
          dimension: side,
          child: RepaintBoundary(
            key: _frame,
            child: InteractiveViewer(
              // A new turn is a new layout; the viewer keeps no gesture from the old one.
              key: ValueKey(_turns),
              transformationController: _view,
              constrained: false,
              minScale: 1,
              maxScale: 5,
              child: SizedBox.fromSize(
                size: size,
                child: RotatedBox(
                  quarterTurns: _turns,
                  child: RawImage(image: image, fit: BoxFit.fill, filterQuality: FilterQuality.medium),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final image = _image;
    final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.profilePhotoEditHint, textAlign: TextAlign.center),
        const SizedBox(height: AppSpace.s16),
        OutlinedButton.icon(
          onPressed: _saving ? null : _rotate,
          icon: const Icon(Icons.rotate_90_degrees_cw_outlined),
          label: Text(l10n.profilePhotoRotate),
        ),
        const SizedBox(height: AppSpace.s8),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: BusySwap(busy: _saving, child: Text(l10n.coachingSave)),
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profilePhotoEdit)),
      body: PageWidth(child: SafeArea(
        child: image == null
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsetsDirectional.all(AppSpace.gutter),
                child: Flex(
                  // Side by side when the phone is on its side, so the square keeps a usable size.
                  direction: landscape ? Axis.horizontal : Axis.vertical,
                  children: [
                    Expanded(child: AbsorbPointer(absorbing: _saving, child: _crop(image))),
                    const SizedBox.square(dimension: AppSpace.s16),
                    if (landscape) Expanded(child: Center(child: SingleChildScrollView(child: controls))) else controls,
                  ],
                ),
              ),
      )),
    );
  }
}
