import 'package:flutter/material.dart';

import 'tokens.g.dart';

export 'tokens.g.dart';

/// Хэрэглэгчийн сонгосон үсгийн хэмжээ (OB.4 / 5.7 Хүртээмж)
enum TextSizeOption {
  normal(1.0),
  large(1.2),
  xlarge(1.4);

  const TextSizeOption(this.scale);
  final double scale;
}

ThemeData buildTheme(Brightness brightness, {bool highContrast = false}) {
  final c = brightness == Brightness.dark ? TeadColors.dark : TeadColors.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.bgBrand,
    onPrimary: c.textOnBrand,
    secondary: c.bgBrandSubtle,
    onSecondary: c.textBrand,
    error: c.bgError,
    onError: c.textOnBrand,
    surface: c.bgSurface,
    onSurface: c.textPrimary,
    outline: highContrast ? c.borderStrong : c.borderDefault,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: TeadText.font,
    scaffoldBackgroundColor: c.bgCanvas,
    extensions: [c],
    textTheme: const TextTheme(
      displayLarge: TeadText.displayLarge,
      displayMedium: TeadText.displayMedium,
      headlineLarge: TeadText.headingH1,
      headlineMedium: TeadText.headingH2,
      headlineSmall: TeadText.headingH3,
      titleLarge: TeadText.headingH4,
      titleMedium: TeadText.bodyLargeSemibold,
      bodyLarge: TeadText.bodyLarge,
      bodyMedium: TeadText.bodyMedium,
      bodySmall: TeadText.bodySmall,
      labelLarge: TeadText.labelLarge,
      labelMedium: TeadText.labelMedium,
      labelSmall: TeadText.labelSmall,
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary),
    // Figma Button icon · Tertiary · md (40x40, 8 радиус, 20 икон)
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        fixedSize: const Size(40, 40),
        minimumSize: const Size(40, 40),
        padding: EdgeInsets.zero,
        iconSize: 20,
        foregroundColor: c.textSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
      ),
    ),
    // Figma Button · Link
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.textBrand,
        textStyle: TeadText.buttonSmall,
        minimumSize: const Size(40, 36),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.borderDefault, thickness: 1, space: 1),
    // Харааны бэрхшээлтэй хэрэглэгчид: focus-ийг тод харуулна
    focusColor: c.borderFocus.withValues(alpha: 0.25),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}

/// context.colors.bgBrand гэх мэтээр Tead өнгө авах
extension TeadThemeX on BuildContext {
  TeadColors get colors => Theme.of(this).extension<TeadColors>()!;
}
