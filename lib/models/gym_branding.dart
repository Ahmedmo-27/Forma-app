import '../config/env.dart';
import '../theme/forma_palette.dart';

/// The gym summary the member portal returns on login and /me
/// (`gymSummary()` in Backend/src/controllers/memberPortalController.js).
class GymBranding {
  const GymBranding({
    required this.name,
    required this.slug,
    required this.palette,
    this.logoPath,
    this.timezone = 'Africa/Cairo',
  });

  final String name;
  final String slug;

  /// Server-relative logo path such as /uploads/logo-123.png.
  final String? logoPath;

  /// Raw palette as saved in Tenant.settings.branding.palette (hex strings).
  final Map<String, String> palette;
  final String timezone;

  String? get logoUrl => Env.resolveAssetUrl(logoPath);

  /// The palette merged over Forma defaults, same rules as the web portal.
  FormaPalette get resolvedPalette => FormaPalette.fromTenant(palette);

  factory GymBranding.fromJson(Map<String, dynamic> json) {
    final rawPalette = json['palette'];
    final palette = <String, String>{};
    if (rawPalette is Map) {
      rawPalette.forEach((key, value) {
        if (value is String) palette[key.toString()] = value;
      });
    }
    return GymBranding(
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      logoPath: json['logoUrl'] as String?,
      palette: palette,
      timezone: (json['timezone'] ?? 'Africa/Cairo').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'slug': slug,
        'logoUrl': logoPath,
        'palette': palette,
        'timezone': timezone,
      };
}
