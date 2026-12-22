import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/gallery.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';

/// All branch photos: a chip per branch (when there are several) over a photo grid.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key, required this.gallery, this.initialBranch = 0});

  final GymGallery gallery;
  final int initialBranch;

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  late int _branch = widget.initialBranch.clamp(0, widget.gallery.branches.length - 1);

  void _open(GalleryBranch branch, int photo) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => GalleryViewer(title: branch.name, photos: branch.photos, initial: photo),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final branches = widget.gallery.branches;
    final branch = branches[_branch];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.galleryTitle)),
      body: PageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (branches.length > 1)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.gutter, vertical: AppSpace.s4),
                child: Row(
                  spacing: AppSpace.s8,
                  children: [
                    for (final (i, b) in branches.indexed)
                      ChoiceChip(
                        label: Text(b.name),
                        selected: i == _branch,
                        onSelected: (_) => setState(() => _branch = i),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: GridView.builder(
                key: ValueKey(_branch), // Another branch starts at the top.
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpace.gutter,
                  AppSpace.s8,
                  AppSpace.gutter,
                  AppSpace.s32,
                ),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 180,
                  mainAxisSpacing: AppSpace.s8,
                  crossAxisSpacing: AppSpace.s8,
                ),
                itemCount: branch.photos.length,
                itemBuilder: (context, i) => Semantics(
                  button: true,
                  label: l10n.galleryPhotoOf(i + 1, branch.photos.length),
                  excludeSemantics: true,
                  onTap: () => _open(branch, i),
                  child: PressScale(
                    pressedScale: .97,
                    builder: (context, states) => ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AppImage(
                            branch.photos[i],
                            width: 180,
                            height: 180,
                            excludeFromSemantics: true,
                            fallback: ColoredBox(color: r.primaryContainer),
                          ),
                          Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              statesController: states,
                              onTap: () => _open(branch, i),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One branch's photos full screen: swipe between them, pinch to zoom.
class GalleryViewer extends StatefulWidget {
  const GalleryViewer({super.key, required this.title, required this.photos, this.initial = 0});

  final String title;
  final List<String> photos;
  final int initial;

  @override
  State<GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<GalleryViewer> {
  late final _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  /// The zoom of the photo on screen.
  late final _zoom = TransformationController()..addListener(_onZoom);
  bool _zoomed = false;

  void _onZoom() {
    final zoomed = _zoom.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
  }

  @override
  void dispose() {
    _pages.dispose();
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failed = Center(
      child: Text(l10n.galleryPhotoFailed, style: const TextStyle(color: Colors.white)),
    );
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(color: Colors.white),
        shape: const Border(),
        title: Text(widget.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Text(
            l10n.galleryPhotoOf(_index + 1, widget.photos.length),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
        ),
      ),
      body: SafeArea(
        child: PageView.builder(
          controller: _pages,
          // Zoomed in, a drag moves the photo instead of turning the page.
          physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
          itemCount: widget.photos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => InteractiveViewer(
            transformationController: i == _index ? _zoom : null,
            maxScale: 5,
            child: SizedBox.expand(
              child: AppImage(widget.photos[i], fit: BoxFit.contain, fallback: failed),
            ),
          ),
        ),
      ),
    );
  }
}
