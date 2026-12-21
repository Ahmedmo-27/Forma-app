import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../core/upload_limits.dart';
import '../help/help_page.dart';
import '../help/tour_controller.dart';
import '../l10n/l10n.dart';
import '../state/session_controller.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import '../widgets/action_feedback.dart';
import '../widgets/privacy_link.dart';
import 'change_password_screen.dart';
import 'coaching/progress_view.dart';
import 'delete_account_screen.dart';
import 'health_screen.dart';
import 'home_shell.dart' show badgeCount;
import 'news_screen.dart';
import 'photo_screens.dart';

/// Member details, InBody (coaching gyms), language, change password, sign out.
/// Opens News (Account row, News tour).
void openNews(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NewsScreen()));

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final l10n = context.l10n;
    final m = session.profile?.member;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final guest = session.appConfig.isGuest;
    final username = m?.username ?? session.lastUsername;

    // (icon, label, value, left-to-right): usernames, IDs and phone numbers read LTR in Arabic too.
    final details = <(IconData, String, String?, bool)>[
      if (guest)
        (Icons.tag, l10n.guestIdLabel, m?.systemId?.toString(), true)
      else
        (Icons.tag, l10n.memberIdLabel, m?.memberId?.toString(), true),
      (Icons.phone_outlined, l10n.phone, m?.phone, true),
      (Icons.cake_outlined, l10n.birthdate, m?.birthdate == null ? null : AppDates.date(context, m!.birthdate!), false),
      (Icons.location_on_outlined, l10n.branch, m?.branch, false),
      (Icons.sports_outlined, l10n.coach, m?.coach, false),
    ].where((d) => d.$3 != null && d.$3!.isNotEmpty).toList();

    final config = session.appConfig;
    final hasProgress = !guest && (config.modules.coaching || (config.modules.training && config.training.measurements));
    final hasHealth = !guest && config.health;

    Widget value(String v) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(v, style: text.bodyMedium?.copyWith(color: r.muted)),
        const SizedBox(width: AppSpace.s4),
        Icon(Icons.chevron_right, color: r.muted),
      ],
    );

    return ListView(
      // Short page; build it all so tours can spotlight rows further down on small phones.
      scrollCacheExtent: const ScrollCacheExtent.pixels(5000),
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s16, AppSpace.gutter, AppSpace.s32),
      children: [
        _ProfileHeader(
          key: TourKeys.of('accountPhoto'),
          name: m?.name,
          username: username,
          photoUrl: m?.photoUrl,
          onTap: () => _editPhoto(context),
        ),
        const SizedBox(height: AppSpace.gapSection),
        ListGroup(
          children: [
            ValueListenableBuilder<int>(
              valueListenable: session.newsUnread,
              builder: (context, n, _) => ListRow(
                key: TourKeys.of('accountNews'),
                icon: Icons.notifications_none,
                title: l10n.newsTitle,
                trailing: n == 0
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            label: l10n.newsUnreadCount(n),
                            excludeSemantics: true,
                            child: Badge(label: Text(badgeCount(n))),
                          ),
                          const SizedBox(width: AppSpace.s4),
                          Icon(Icons.chevron_right, color: r.muted, textDirection: Directionality.of(context)),
                        ],
                      ),
                onTap: () => openNews(context),
              ),
            ),
          ],
        ),
        if (hasProgress || hasHealth) ...[
          const SizedBox(height: AppSpace.gapSection),
          ListGroup(
            children: [
              if (hasProgress)
                ListRow(
                  key: TourKeys.of('accountProgress'),
                  icon: Icons.monitor_weight_outlined,
                  title: l10n.myProgress,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProgressScreen())),
                ),
              if (hasHealth)
                ListRow(
                  key: TourKeys.of('accountHealth'),
                  icon: Icons.watch_outlined,
                  title: l10n.healthTitle,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HealthScreen())),
                ),
            ],
          ),
        ],
        if (details.isNotEmpty)
          ListGroup(
            key: TourKeys.of('accountDetails'),
            header: l10n.accountProfile,
            children: [
              for (final (icon, label, v, ltr) in details)
                ListRow(icon: icon, title: v!, titleLtr: ltr, subtitle: label),
            ],
          ),
        ListGroup(
          header: l10n.accountSettings,
          children: [
            ListRow(
              key: TourKeys.of('accountLanguage'),
              icon: Icons.language,
              title: l10n.language,
              trailing: value(_languageName(l10n, session.locale?.languageCode)),
              onTap: () => _pickLanguage(context),
            ),
            ListRow(
              key: TourKeys.of('accountAppearance'),
              icon: Icons.dark_mode_outlined,
              title: l10n.appearance,
              trailing: value(_appearanceName(l10n, session.themeMode)),
              onTap: () => _pickAppearance(context),
            ),
            ListRow(
              key: TourKeys.of('accountPassword'),
              icon: Icons.lock_outline,
              title: l10n.changePassword,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
            ),
            ListRow(
              icon: Icons.help_outline,
              title: l10n.helpTitle,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HelpPage())),
            ),
          ],
        ),
        ListGroup(
          header: l10n.privacyAndData,
          children: [
            ListRow(
              key: TourKeys.of('accountPrivacy'),
              icon: Icons.privacy_tip_outlined,
              title: l10n.privacyPolicy,
              trailing: Icon(Icons.open_in_new, size: 20, color: r.muted),
              onTap: () => openPrivacyPolicy(context),
            ),
            ListRow(
              key: TourKeys.of('accountDelete'),
              icon: Icons.person_remove_outlined,
              iconColor: r.error,
              title: l10n.deleteAccount,
              titleColor: r.error,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DeleteAccountScreen())),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.s24),
        ListGroup(
          children: [
            ListRow(
              key: TourKeys.of('accountSignOut'),
              icon: AppIcons.signOut,
              iconColor: r.error,
              title: l10n.signOut,
              titleColor: r.error,
              trailing: const SizedBox.shrink(),
              onTap: () => _confirmLogout(context),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.s24),
        Center(
          child: Text(l10n.poweredBy, style: text.bodySmall?.copyWith(color: r.subtle)),
        ),
      ],
    );
  }

  static String _languageName(AppLocalizations l10n, String? code) => switch (code) {
    'en' => l10n.languageEnglish,
    'ar' => l10n.languageArabic,
    _ => l10n.languagePhone,
  };

  static String _appearanceName(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
    ThemeMode.light => l10n.appearanceLight,
    ThemeMode.dark => l10n.appearanceDark,
    ThemeMode.system => l10n.appearancePhone,
  };

  Future<void> _pickAppearance(BuildContext context) async {
    final session = SessionScope.read(context);
    final l10n = context.l10n;
    final picked = await showModalBottomSheet<ThemeMode>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => _ChoiceSheet(
        title: l10n.appearance,
        children: [
          for (final mode in const [ThemeMode.system, ThemeMode.light, ThemeMode.dark])
            _Choice(
              label: _appearanceName(l10n, mode),
              selected: mode == session.themeMode,
              onTap: () => Navigator.pop(ctx, mode),
            ),
        ],
      ),
    );
    if (picked != null) await session.setThemeMode(picked);
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final session = SessionScope.read(context);
    final l10n = context.l10n;
    final current = session.locale?.languageCode;
    // Wrapped in a record so "phone language" (null) is a real choice, not a dismissed sheet.
    final picked = await showModalBottomSheet<(String?,)>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => _ChoiceSheet(
        title: l10n.language,
        children: [
          for (final code in const <String?>[null, 'en', 'ar'])
            _Choice(
              label: _languageName(l10n, code),
              selected: code == current,
              onTap: () => Navigator.pop(ctx, (code,)),
            ),
        ],
      ),
    );
    if (picked != null) await session.setLocale(picked.$1);
  }

  /// View, crop or rotate, take, choose or remove the member's own picture. Only they see it; the gym's check-in photo is separate.
  Future<void> _editPhoto(BuildContext context) async {
    final session = SessionScope.read(context);
    final l10n = context.l10n;
    final hasPhoto = session.profile?.member.photoUrl != null;
    final picked = await showModalBottomSheet<String>(
      context: context,
      // Five rows: taller than the default sheet on small phones.
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => _ChoiceSheet(
        title: l10n.profilePhotoTitle,
        subtitle: '${l10n.profilePhotoHint}\n${l10n.uploadHintPhoto}',
        children: [
          if (hasPhoto) ...[
            ListRow(
              icon: Icons.visibility_outlined,
              title: l10n.profilePhotoView,
              onTap: () => Navigator.pop(ctx, 'view'),
            ),
            ListRow(
              icon: Icons.crop_rotate,
              title: l10n.profilePhotoEdit,
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
          ],
          ListRow(
            icon: Icons.photo_camera_outlined,
            title: l10n.profilePhotoCamera,
            onTap: () => Navigator.pop(ctx, 'camera'),
          ),
          ListRow(
            icon: Icons.photo_library_outlined,
            title: l10n.profilePhotoGallery,
            onTap: () => Navigator.pop(ctx, 'gallery'),
          ),
          if (hasPhoto)
            ListRow(
              icon: Icons.delete_outline,
              iconColor: FormaRoles.of(ctx).error,
              title: l10n.profilePhotoRemove,
              titleColor: FormaRoles.of(ctx).error,
              onTap: () => Navigator.pop(ctx, 'remove'),
            ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;
    try {
      if (picked == 'remove') {
        await session.removePhoto();
        if (context.mounted) showActionSnack(context, l10n.profilePhotoRemoved);
        return;
      }
      if (picked == 'view') {
        // Links last a day; the open screen picks up the new one. Offline it keeps what it has.
        session.refreshProfile().ignore();
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PhotoViewScreen()));
        return;
      }
      Future<Uint8List> Function() load;
      if (picked == 'edit') {
        load = () => _savedPhoto(session);
      } else {
        XFile? file;
        try {
          // Larger than what is saved, so a zoomed-in crop stays sharp.
          file = await ImagePicker().pickImage(
            source: picked == 'camera' ? ImageSource.camera : ImageSource.gallery,
            maxWidth: 2048,
            maxHeight: 2048,
            imageQuality: 85,
          );
        } on PlatformException {
          if (context.mounted) showActionSnack(context, l10n.errImageUnreadable, error: true);
          return;
        }
        if (file == null) return;
        if (overUploadLimit(await file.length())) {
          if (context.mounted) showActionSnack(context, l10n.uploadTooBig(uploadMaxMb), error: true);
          return;
        }
        load = file.readAsBytes;
      }
      if (!context.mounted) return;
      final saved = await Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => PhotoEditScreen(load: load)));
      if (saved == true && context.mounted) showActionSnack(context, l10n.profilePhotoSaved);
    } catch (e) {
      if (context.mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  /// The picture saved now. Links last a day, so the profile is refreshed for a new one first.
  static Future<Uint8List> _savedPhoto(SessionController session) async {
    await session.refreshProfile();
    // Plain http: the storage link is signed and must not get the member's session headers.
    final res = await http.get(Uri.parse(session.profile!.member.photoUrl!)).timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) throw http.ClientException('Picture answered ${res.statusCode}');
    return res.bodyBytes;
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.signOutQuestion),
        content: Text(l10n.signOutBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: FormaRoles.of(ctx).error),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) await SessionScope.read(context).logout();
  }
}

/// The member's own picture (or initials), name and username. Tapping the picture changes it.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({super.key, required this.name, required this.username, this.photoUrl, this.onTap});
  final String? name;
  final String? username;
  final String? photoUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final initials = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w.characters.first.toUpperCase())
        .join();
    final radius = BorderRadius.circular(AppRadius.lg);
    final tile = Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(gradient: r.brandGradient, borderRadius: radius),
      child: initials.isEmpty
          ? Icon(Icons.person_outline, color: r.onPrimary, size: 32)
          : Text(
              initials,
              style: text.titleLarge?.copyWith(color: r.onPrimary, fontWeight: FontWeight.w900),
            ),
    );
    return Row(
      children: [
        Semantics(
          button: true,
          label: context.l10n.profilePhotoTitle,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // The link expires after a day; a saved profile then falls back to initials until it refreshes.
                photoUrl == null
                    ? tile
                    : ClipRRect(
                        borderRadius: radius,
                        child: AppImage(photoUrl!, width: 64, height: 64, fallback: tile),
                      ),
                PositionedDirectional(
                  end: -4,
                  bottom: -4,
                  child: Container(
                    padding: const EdgeInsetsDirectional.all(AppSpace.s4),
                    decoration: BoxDecoration(
                      color: r.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: r.border),
                    ),
                    child: Icon(Icons.photo_camera_outlined, size: 14, color: r.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpace.s16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (name != null) Text(name!, style: text.headlineSmall),
              if (username != null)
                Text(
                  username!,
                  textDirection: TextDirection.ltr,
                  style: text.bodyMedium?.copyWith(color: r.muted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A bottom sheet of choices with a title.
class _ChoiceSheet extends StatelessWidget {
  const _ChoiceSheet({required this.title, required this.children, this.subtitle});
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, 0, AppSpace.gutter, AppSpace.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (subtitle != null)
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: FormaRoles.of(context).muted),
            ),
          const SizedBox(height: AppSpace.s8),
          ListGroup(children: children),
        ],
      ),
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = FormaRoles.of(context);
    return Semantics(
      selected: selected,
      child: ListRow(
        title: label,
        trailing: selected ? Icon(Icons.check_circle, color: r.primaryInk) : const SizedBox(width: 24),
        onTap: onTap,
      ),
    );
  }
}
