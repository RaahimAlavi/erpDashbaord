import 'package:flutter/material.dart';

/// Design tokens, exposed as a [ThemeExtension] so every widget reads the same
/// values from `context` and light/dark stay in lockstep. Nothing in the app
/// should hardcode a hex value - if a colour is missing here, add it here.
///
/// The data colours are the validated palette from the project's dataviz
/// guidance: hues were checked for colour-blind separation and contrast
/// against these exact surfaces, so swapping one for a "nicer" shade is not a
/// neutral change.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  // Surfaces
  final Color pageBackground;
  final Color surface;
  final Color surfaceMuted;
  final Color border;

  // Ink
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  // Brand
  final Color brand;
  final Color brandDeep;
  final Color brandSoft;

  // Status - always paired with a text label, never used as the sole signal.
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  // Chart chrome
  final Color gridLine;
  final Color axisLabel;

  const AppPalette({
    required this.pageBackground,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.brand,
    required this.brandDeep,
    required this.brandSoft,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.gridLine,
    required this.axisLabel,
  });

  static const light = AppPalette(
    pageBackground: Color(0xFFF5F6F8),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF0F2F5),
    border: Color(0x14101828),
    textPrimary: Color(0xFF101828),
    textSecondary: Color(0xFF5A6472),
    textMuted: Color(0xFF8A929E),
    brand: Color(0xFF2A78D6),
    brandDeep: Color(0xFF184F95),
    brandSoft: Color(0xFFEAF2FC),
    success: Color(0xFF0A8A0A),
    warning: Color(0xFFB07D00),
    danger: Color(0xFFC2312F),
    info: Color(0xFF2A78D6),
    gridLine: Color(0xFFE8EAEE),
    axisLabel: Color(0xFF8A929E),
  );

  static const dark = AppPalette(
    pageBackground: Color(0xFF0D0F13),
    surface: Color(0xFF171A21),
    surfaceMuted: Color(0xFF1F232B),
    border: Color(0x1AFFFFFF),
    textPrimary: Color(0xFFF7F8FA),
    textSecondary: Color(0xFFA8B0BC),
    textMuted: Color(0xFF79828F),
    brand: Color(0xFF3987E5),
    brandDeep: Color(0xFF1C5CAB),
    brandSoft: Color(0xFF16233A),
    success: Color(0xFF0CA30C),
    warning: Color(0xFFFAB219),
    danger: Color(0xFFE66767),
    info: Color(0xFF3987E5),
    gridLine: Color(0xFF262A32),
    axisLabel: Color(0xFF79828F),
  );

  /// Colour for a delta figure. Positive isn't automatically good - for
  /// "pending orders" a rise is bad - so callers pass what up means.
  Color deltaColor(double value, {bool upIsGood = true}) {
    if (value == 0) return textMuted;
    final good = value > 0 ? upIsGood : !upIsGood;
    return good ? success : danger;
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
      case 'completed':
      case 'paid':
      case 'active':
      case 'in_stock':
        return success;
      case 'pending':
      case 'unpaid':
      case 'low_stock':
        return warning;
      case 'cancelled':
      case 'canceled':
      case 'refunded':
      case 'failed':
      case 'out_of_stock':
        return danger;
      case 'processing':
      case 'shipped':
      default:
        return info;
    }
  }

  @override
  AppPalette copyWith({
    Color? pageBackground,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? brand,
    Color? brandDeep,
    Color? brandSoft,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
    Color? gridLine,
    Color? axisLabel,
  }) {
    return AppPalette(
      pageBackground: pageBackground ?? this.pageBackground,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      brand: brand ?? this.brand,
      brandDeep: brandDeep ?? this.brandDeep,
      brandSoft: brandSoft ?? this.brandSoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      gridLine: gridLine ?? this.gridLine,
      axisLabel: axisLabel ?? this.axisLabel,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      pageBackground: Color.lerp(pageBackground, other.pageBackground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandDeep: Color.lerp(brandDeep, other.brandDeep, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
      gridLine: Color.lerp(gridLine, other.gridLine, t)!,
      axisLabel: Color.lerp(axisLabel, other.axisLabel, t)!,
    );
  }
}

/// `context.palette` instead of `Theme.of(context).extension<AppPalette>()!`
extension PaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

/// Spacing scale - keeps gaps on a 4pt rhythm instead of ad-hoc numbers.
class Gap {
  Gap._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;

  static const Widget h4 = SizedBox(height: 4);
  static const Widget h8 = SizedBox(height: 8);
  static const Widget h12 = SizedBox(height: 12);
  static const Widget h16 = SizedBox(height: 16);
  static const Widget h20 = SizedBox(height: 20);
  static const Widget h24 = SizedBox(height: 24);
  static const Widget h32 = SizedBox(height: 32);

  static const Widget w4 = SizedBox(width: 4);
  static const Widget w8 = SizedBox(width: 8);
  static const Widget w12 = SizedBox(width: 12);
  static const Widget w16 = SizedBox(width: 16);
}
