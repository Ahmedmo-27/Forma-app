import 'package:flutter/material.dart';

import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../models/gallery.dart';
import '../screens/gallery_screen.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';

/// Home's Gallery: one cover card per branch, scrolled sideways; a tap opens the whole gallery.
/// Nothing shows while the gym has it off, no branch has a visible photo, or the request failed.
class GallerySection extends StatefulWidget {
  const GallerySection({super.key});

  @override
  State<GallerySection> createState() => _GallerySectionState();
}

class _GallerySectionState extends State<GallerySection> {
  GymGallery? _gallery;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final on = SessionScope.of(context).appConfig.gallery;
    if (!on && _gallery != null) setState(() => _gallery = null);
    if (on && !_requested) {
      _requested = true;
      _load();
    }
    if (!on) _requested = false;
  }

  // shortcut: loads once per Home visit (photos change rarely); pull-to-refresh does not reload it.
  Future<void> _load() async {
    try {
      final g = await SessionScope.read(context).gallery();
      if (mounted) setState(() => _gallery = g);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final gallery = _gallery;
    if (gallery == null || gallery.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    void open([int branch = 0]) => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GalleryScreen(gallery: gallery, initialBranch: branch),
      ),
    );
    return Column(
      key: TourKeys.of('homeGallery'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.galleryTitle, actionLabel: l10n.gallerySeeAll, onAction: open),
        SizedBox(
          height: 140,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: gallery.branches.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s12),
            itemBuilder: (context, i) => _BranchCover(branch: gallery.branches[i], onTap: () => open(i)),
          ),
        ),
      ],
    );
  }
}

class _BranchCover extends StatelessWidget {
  const _BranchCover({required this.branch, required this.onTap});

  final GalleryBranch branch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: '${branch.name}, ${l10n.galleryPhotoCount(branch.photos.length)}',
      excludeSemantics: true,
      child: PressScale(
        pressedScale: .97,
        builder: (context, states) => ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: SizedBox(
            width: 200,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppImage(
                  branch.photos.first,
                  width: 200,
                  height: 140,
                  excludeFromSemantics: true,
                  fallback: ColoredBox(color: r.primaryContainer),
                ),
                // Dark fade at the bottom so the branch name reads on any photo.
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [.45, 1],
                      colors: [Colors.black.withValues(alpha: 0), Colors.black.withValues(alpha: .7)],
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: AppSpace.s12,
                  end: AppSpace.s12,
                  bottom: AppSpace.s8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        branch.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(color: Colors.white),
                      ),
                      Text(
                        l10n.galleryPhotoCount(branch.photos.length),
                        style: text.bodySmall?.copyWith(color: Colors.white.withValues(alpha: .85)),
                      ),
                    ],
                  ),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(statesController: states, onTap: onTap),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
