// ЭНЭ ФАЙЛЫГ ГАРААР ЗАСАХГҮЙ. tokens/tead.json → node tokens/build.mjs
// ignore_for_file: constant_identifier_names
import 'package:flutter/material.dart';

/// Tead semantic өнгө. Light / Dark хоёр хувилбартай.
@immutable
class TeadColors extends ThemeExtension<TeadColors> {
  final Color bgCanvas;
  final Color bgSurface;
  final Color bgSurfaceRaised;
  final Color bgSubtle;
  final Color bgMuted;
  final Color bgInverse;
  final Color bgOverlay;
  final Color bgDisabled;
  final Color bgBrand;
  final Color bgBrandHover;
  final Color bgBrandSubtle;
  final Color bgSelected;
  final Color bgNavActive;
  final Color bgSuccess;
  final Color bgSuccessSubtle;
  final Color bgWarning;
  final Color bgWarningSubtle;
  final Color bgError;
  final Color bgErrorSubtle;
  final Color bgInfo;
  final Color bgInfoSubtle;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textPlaceholder;
  final Color textDisabled;
  final Color textInverse;
  final Color textOnBrand;
  final Color textBrand;
  final Color textLink;
  final Color textSuccess;
  final Color textWarning;
  final Color textError;
  final Color textInfo;
  final Color borderDefault;
  final Color borderSubtle;
  final Color borderStrong;
  final Color borderBrand;
  final Color borderFocus;
  final Color borderError;
  final Color borderSelected;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color iconBrand;
  final Color iconOnBrand;
  final Color iconSuccess;
  final Color iconWarning;
  final Color iconError;
  final Color urgencyEmergencyBg;
  final Color urgencyEmergencyText;
  final Color urgencyTodayBg;
  final Color urgencyTodayText;
  final Color urgencySoonBg;
  final Color urgencySoonText;
  final Color urgencySelfCareBg;
  final Color urgencySelfCareText;
  final Color urgencyTrack;
  final Color statusConfirmedBg;
  final Color statusConfirmedText;
  final Color statusPendingBg;
  final Color statusPendingText;
  final Color statusArrivedBg;
  final Color statusArrivedText;
  final Color statusCompletedBg;
  final Color statusCompletedText;
  final Color statusCancelledBg;
  final Color statusCancelledText;
  final Color statusNoShowBg;
  final Color statusNoShowText;
  final Color chart1;
  final Color chart2;
  final Color chartGrid;
  final Color bgSurfaceHover;
  final Color bgErrorHover;
  final Color borderDisabled;
  final Color borderBrandSubtle;
  final Color borderSuccessSubtle;
  final Color borderWarningSubtle;
  final Color borderErrorSubtle;
  final Color borderInfoSubtle;
  final Color iconTertiary;
  final Color urgencyEmergencyBar;
  final Color urgencyTodayBar;
  final Color urgencySoonBar;
  final Color urgencySelfCareBar;

  const TeadColors({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgSurfaceRaised,
    required this.bgSubtle,
    required this.bgMuted,
    required this.bgInverse,
    required this.bgOverlay,
    required this.bgDisabled,
    required this.bgBrand,
    required this.bgBrandHover,
    required this.bgBrandSubtle,
    required this.bgSelected,
    required this.bgNavActive,
    required this.bgSuccess,
    required this.bgSuccessSubtle,
    required this.bgWarning,
    required this.bgWarningSubtle,
    required this.bgError,
    required this.bgErrorSubtle,
    required this.bgInfo,
    required this.bgInfoSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textPlaceholder,
    required this.textDisabled,
    required this.textInverse,
    required this.textOnBrand,
    required this.textBrand,
    required this.textLink,
    required this.textSuccess,
    required this.textWarning,
    required this.textError,
    required this.textInfo,
    required this.borderDefault,
    required this.borderSubtle,
    required this.borderStrong,
    required this.borderBrand,
    required this.borderFocus,
    required this.borderError,
    required this.borderSelected,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.iconBrand,
    required this.iconOnBrand,
    required this.iconSuccess,
    required this.iconWarning,
    required this.iconError,
    required this.urgencyEmergencyBg,
    required this.urgencyEmergencyText,
    required this.urgencyTodayBg,
    required this.urgencyTodayText,
    required this.urgencySoonBg,
    required this.urgencySoonText,
    required this.urgencySelfCareBg,
    required this.urgencySelfCareText,
    required this.urgencyTrack,
    required this.statusConfirmedBg,
    required this.statusConfirmedText,
    required this.statusPendingBg,
    required this.statusPendingText,
    required this.statusArrivedBg,
    required this.statusArrivedText,
    required this.statusCompletedBg,
    required this.statusCompletedText,
    required this.statusCancelledBg,
    required this.statusCancelledText,
    required this.statusNoShowBg,
    required this.statusNoShowText,
    required this.chart1,
    required this.chart2,
    required this.chartGrid,
    required this.bgSurfaceHover,
    required this.bgErrorHover,
    required this.borderDisabled,
    required this.borderBrandSubtle,
    required this.borderSuccessSubtle,
    required this.borderWarningSubtle,
    required this.borderErrorSubtle,
    required this.borderInfoSubtle,
    required this.iconTertiary,
    required this.urgencyEmergencyBar,
    required this.urgencyTodayBar,
    required this.urgencySoonBar,
    required this.urgencySelfCareBar,
  });

  static const light = TeadColors(
    bgCanvas: Color(0xFFF9FAFB),
    bgSurface: Color(0xFFFFFFFF),
    bgSurfaceRaised: Color(0xFFFFFFFF),
    bgSubtle: Color(0xFFF3F4F6),
    bgMuted: Color(0xFFE5E7EB),
    bgInverse: Color(0xFF111827),
    bgOverlay: Color(0x99000000),
    bgDisabled: Color(0xFFF3F4F6),
    bgBrand: Color(0xFF0E6E85),
    bgBrandHover: Color(0xFF075C70),
    bgBrandSubtle: Color(0xFFECFAFE),
    bgSelected: Color(0xFFECFAFE),
    bgNavActive: Color(0xFFECFAFE),
    bgSuccess: Color(0xFF15803D),
    bgSuccessSubtle: Color(0xFFF0FDF4),
    bgWarning: Color(0xFFB45309),
    bgWarningSubtle: Color(0xFFFFFBEB),
    bgError: Color(0xFFDC2626),
    bgErrorSubtle: Color(0xFFFEF2F2),
    bgInfo: Color(0xFF2563EB),
    bgInfoSubtle: Color(0xFFEFF6FF),
    textPrimary: Color(0xFF111827),
    textSecondary: Color(0xFF374151),
    textTertiary: Color(0xFF4B5563),
    textPlaceholder: Color(0xFF6B7280),
    textDisabled: Color(0xFF9CA3AF),
    textInverse: Color(0xFFFFFFFF),
    textOnBrand: Color(0xFFFFFFFF),
    textBrand: Color(0xFF0E6E85),
    textLink: Color(0xFF075C70),
    textSuccess: Color(0xFF15803D),
    textWarning: Color(0xFFB45309),
    textError: Color(0xFFB91C1C),
    textInfo: Color(0xFF1D4ED8),
    borderDefault: Color(0xFFE5E7EB),
    borderSubtle: Color(0xFFF3F4F6),
    borderStrong: Color(0xFF6B7280),
    borderBrand: Color(0xFF0E6E85),
    borderFocus: Color(0xFF3690A9),
    borderError: Color(0xFFEF4444),
    borderSelected: Color(0xFF0E6E85),
    iconPrimary: Color(0xFF374151),
    iconSecondary: Color(0xFF6B7280),
    iconBrand: Color(0xFF0E6E85),
    iconOnBrand: Color(0xFFFFFFFF),
    iconSuccess: Color(0xFF16A34A),
    iconWarning: Color(0xFFD97706),
    iconError: Color(0xFFDC2626),
    urgencyEmergencyBg: Color(0xFFDC2626),
    urgencyEmergencyText: Color(0xFFFFFFFF),
    urgencyTodayBg: Color(0xFFFFFBEB),
    urgencyTodayText: Color(0xFFB45309),
    urgencySoonBg: Color(0xFFEFF6FF),
    urgencySoonText: Color(0xFF1D4ED8),
    urgencySelfCareBg: Color(0xFFF0FDF4),
    urgencySelfCareText: Color(0xFF15803D),
    urgencyTrack: Color(0xFFE5E7EB),
    statusConfirmedBg: Color(0xFFECFAFE),
    statusConfirmedText: Color(0xFF075C70),
    statusPendingBg: Color(0xFFFFFBEB),
    statusPendingText: Color(0xFFB45309),
    statusArrivedBg: Color(0xFFF0FDF4),
    statusArrivedText: Color(0xFF15803D),
    statusCompletedBg: Color(0xFFF3F4F6),
    statusCompletedText: Color(0xFF374151),
    statusCancelledBg: Color(0xFFF9FAFB),
    statusCancelledText: Color(0xFF6B7280),
    statusNoShowBg: Color(0xFFFEF2F2),
    statusNoShowText: Color(0xFFB91C1C),
    chart1: Color(0xFF0E6E85),
    chart2: Color(0xFF94CFE2),
    chartGrid: Color(0xFFE5E7EB),
    bgSurfaceHover: Color(0xFFF9FAFB),
    bgErrorHover: Color(0xFFB91C1C),
    borderDisabled: Color(0xFFE5E7EB),
    borderBrandSubtle: Color(0xFFBEE4F0),
    borderSuccessSubtle: Color(0xFFBBF7D0),
    borderWarningSubtle: Color(0xFFFDE68A),
    borderErrorSubtle: Color(0xFFFECACA),
    borderInfoSubtle: Color(0xFFBFDBFE),
    iconTertiary: Color(0xFF9CA3AF),
    urgencyEmergencyBar: Color(0xFFDC2626),
    urgencyTodayBar: Color(0xFFB45309),
    urgencySoonBar: Color(0xFF1D4ED8),
    urgencySelfCareBar: Color(0xFF15803D),
  );

  static const dark = TeadColors(
    bgCanvas: Color(0xFF030712),
    bgSurface: Color(0xFF111827),
    bgSurfaceRaised: Color(0xFF1F2937),
    bgSubtle: Color(0xFF1F2937),
    bgMuted: Color(0xFF374151),
    bgInverse: Color(0xFFFFFFFF),
    bgOverlay: Color(0xCC000000),
    bgDisabled: Color(0xFF1F2937),
    bgBrand: Color(0xFF0E6E85),
    bgBrandHover: Color(0xFF075C70),
    bgBrandSubtle: Color(0xFF00242D),
    bgSelected: Color(0xFF00242D),
    bgNavActive: Color(0xFF023947),
    bgSuccess: Color(0xFF15803D),
    bgSuccessSubtle: Color(0xFF052E16),
    bgWarning: Color(0xFFB45309),
    bgWarningSubtle: Color(0xFF451A03),
    bgError: Color(0xFFDC2626),
    bgErrorSubtle: Color(0xFF450A0A),
    bgInfo: Color(0xFF2563EB),
    bgInfoSubtle: Color(0xFF172554),
    textPrimary: Color(0xFFF9FAFB),
    textSecondary: Color(0xFFD1D5DB),
    textTertiary: Color(0xFF9CA3AF),
    textPlaceholder: Color(0xFF9CA3AF),
    textDisabled: Color(0xFF4B5563),
    textInverse: Color(0xFF111827),
    textOnBrand: Color(0xFFFFFFFF),
    textBrand: Color(0xFF65B1C8),
    textLink: Color(0xFF94CFE2),
    textSuccess: Color(0xFF4ADE80),
    textWarning: Color(0xFFFBBF24),
    textError: Color(0xFFF87171),
    textInfo: Color(0xFF60A5FA),
    borderDefault: Color(0xFF374151),
    borderSubtle: Color(0xFF1F2937),
    borderStrong: Color(0xFF6B7280),
    borderBrand: Color(0xFF65B1C8),
    borderFocus: Color(0xFF65B1C8),
    borderError: Color(0xFFEF4444),
    borderSelected: Color(0xFF65B1C8),
    iconPrimary: Color(0xFFE5E7EB),
    iconSecondary: Color(0xFF9CA3AF),
    iconBrand: Color(0xFF65B1C8),
    iconOnBrand: Color(0xFFFFFFFF),
    iconSuccess: Color(0xFF4ADE80),
    iconWarning: Color(0xFFFBBF24),
    iconError: Color(0xFFF87171),
    urgencyEmergencyBg: Color(0xFFB91C1C),
    urgencyEmergencyText: Color(0xFFFFFFFF),
    urgencyTodayBg: Color(0xFF451A03),
    urgencyTodayText: Color(0xFFFCD34D),
    urgencySoonBg: Color(0xFF172554),
    urgencySoonText: Color(0xFF93C5FD),
    urgencySelfCareBg: Color(0xFF052E16),
    urgencySelfCareText: Color(0xFF86EFAC),
    urgencyTrack: Color(0xFF374151),
    statusConfirmedBg: Color(0xFF00242D),
    statusConfirmedText: Color(0xFF94CFE2),
    statusPendingBg: Color(0xFF451A03),
    statusPendingText: Color(0xFFFCD34D),
    statusArrivedBg: Color(0xFF052E16),
    statusArrivedText: Color(0xFF86EFAC),
    statusCompletedBg: Color(0xFF1F2937),
    statusCompletedText: Color(0xFFD1D5DB),
    statusCancelledBg: Color(0xFF111827),
    statusCancelledText: Color(0xFF9CA3AF),
    statusNoShowBg: Color(0xFF450A0A),
    statusNoShowText: Color(0xFFFCA5A5),
    chart1: Color(0xFF65B1C8),
    chart2: Color(0xFF0E6E85),
    chartGrid: Color(0xFF1F2937),
    bgSurfaceHover: Color(0xFF1F2937),
    bgErrorHover: Color(0xFFB91C1C),
    borderDisabled: Color(0xFF1F2937),
    borderBrandSubtle: Color(0xFF024959),
    borderSuccessSubtle: Color(0xFF166534),
    borderWarningSubtle: Color(0xFF92400E),
    borderErrorSubtle: Color(0xFF991B1B),
    borderInfoSubtle: Color(0xFF1E40AF),
    iconTertiary: Color(0xFF6B7280),
    urgencyEmergencyBar: Color(0xFFEF4444),
    urgencyTodayBar: Color(0xFFFBBF24),
    urgencySoonBar: Color(0xFF60A5FA),
    urgencySelfCareBar: Color(0xFF4ADE80),
  );

  @override
  TeadColors copyWith() => this;

  @override
  TeadColors lerp(ThemeExtension<TeadColors>? other, double t) => t < 0.5 || other is! TeadColors ? this : other;
}

/// Зай, радиус (px)
abstract final class TeadSize {
  static const double radiusSm = 4;
  static const double radiusMd = 8;
  static const double radiusLg = 12;
  static const double radiusXl = 16;
  static const double radius2xl = 24;
  static const double radiusFull = 9999;
  static const double radiusButton = 8;
  static const double radiusInput = 8;
  static const double radiusCard = 16;
  static const double radiusSheet = 24;
  static const double spaceScreenX = 16;
  static const double spaceSection = 24;
  static const double spaceStackSm = 8;
  static const double spaceStackMd = 12;
  static const double spaceStackLg = 16;
  static const double spaceCardPadding = 16;
  static const double spacePageDesktop = 32;
}

/// Текстийн хэв маяг (Golos Text)
abstract final class TeadText {
  static const String font = 'Golos Text';
  static const TextStyle displayLarge = TextStyle(fontFamily: font, fontSize: 40, height: 1.200, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], letterSpacing: -0.80);
  static const TextStyle displayMedium = TextStyle(fontFamily: font, fontSize: 36, height: 1.222, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], letterSpacing: -0.72);
  static const TextStyle headingH1 = TextStyle(fontFamily: font, fontSize: 30, height: 1.267, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], letterSpacing: -0.30);
  static const TextStyle headingH2 = TextStyle(fontFamily: font, fontSize: 24, height: 1.333, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: -0.24);
  static const TextStyle headingH3 = TextStyle(fontFamily: font, fontSize: 20, height: 1.400, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: 0.00);
  static const TextStyle headingH4 = TextStyle(fontFamily: font, fontSize: 18, height: 1.444, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: 0.00);
  static const TextStyle bodyLarge = TextStyle(fontFamily: font, fontSize: 18, height: 1.556, fontWeight: FontWeight.w400, fontVariations: [FontVariation('wght', 400)], letterSpacing: 0.00);
  static const TextStyle bodyLargeSemibold = TextStyle(fontFamily: font, fontSize: 18, height: 1.556, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: 0.00);
  static const TextStyle bodyMedium = TextStyle(fontFamily: font, fontSize: 16, height: 1.500, fontWeight: FontWeight.w400, fontVariations: [FontVariation('wght', 400)], letterSpacing: 0.00);
  static const TextStyle bodyMediumSemibold = TextStyle(fontFamily: font, fontSize: 16, height: 1.500, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: 0.00);
  static const TextStyle bodySmall = TextStyle(fontFamily: font, fontSize: 14, height: 1.429, fontWeight: FontWeight.w400, fontVariations: [FontVariation('wght', 400)], letterSpacing: 0.00);
  static const TextStyle bodySmallSemibold = TextStyle(fontFamily: font, fontSize: 14, height: 1.429, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: 0.00);
  static const TextStyle labelLarge = TextStyle(fontFamily: font, fontSize: 16, height: 1.500, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)], letterSpacing: 0.00);
  static const TextStyle labelMedium = TextStyle(fontFamily: font, fontSize: 14, height: 1.429, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)], letterSpacing: 0.00);
  static const TextStyle labelSmall = TextStyle(fontFamily: font, fontSize: 12, height: 1.333, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)], letterSpacing: 0.00);
  static const TextStyle labelXSmall = TextStyle(fontFamily: font, fontSize: 11, height: 1.273, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)], letterSpacing: 0.00);
  static const TextStyle caption = TextStyle(fontFamily: font, fontSize: 12, height: 1.333, fontWeight: FontWeight.w400, fontVariations: [FontVariation('wght', 400)], letterSpacing: 0.00);
  static const TextStyle buttonLarge = TextStyle(fontFamily: font, fontSize: 18, height: 1.556, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: 0.00);
  static const TextStyle buttonMedium = TextStyle(fontFamily: font, fontSize: 16, height: 1.500, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: 0.00);
  static const TextStyle buttonSmall = TextStyle(fontFamily: font, fontSize: 14, height: 1.429, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: 0.00);
  static const TextStyle overline = TextStyle(fontFamily: font, fontSize: 12, height: 1.333, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)], letterSpacing: 0.72);
  static const TextStyle dataKPI = TextStyle(fontFamily: font, fontSize: 28, height: 1.286, fontWeight: FontWeight.w700, fontVariations: [FontVariation('wght', 700)], letterSpacing: 0.00);
}
