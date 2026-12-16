import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared geometry for cards, fields and controls across feature pages.
abstract final class NeoTokens {
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space40 = 40;
  static const double space48 = 48;
  static const double spacingSmall = space8;
  static const double spacing = space16;
  static const double spacingLarge = space24;
  static const double radius = 14;
  static const double controlRadius = 10;
  static const double chipRadius = 99;
  static const double dialogRadius = 8;
  static const double minimumTouchTarget = 48;
  static const double border = 2.5;
  static const double controlBorder = 2;
  static const Offset shadowSmall = Offset(3, 3);
  static const Offset shadow = Offset(4, 4);
  static const Offset shadowLarge = Offset(8, 8);
  static const Color ink = Color(0xFF111111);
  static const Color outline = Color(0xFF000000);
  static const Color cream = Color(0xFFFDF8EE);
  static const Color lime = Color(0xFFC6F91F);
  static const Color sunnyYellow = Color(0xFFFFD600);
  static const Color bubblegum = Color(0xFFFF7EB6);
  static const Color sky = Color(0xFF5CE1E6);
  static const Color lavender = Color(0xFFB388FF);
  static const Color peach = Color(0xFFFF9F1C);
  static const Color paper = Color(0xFFF7F3E8);
  static const Color yellow = Color(0xFFFFD23F);
  static const Color coral = Color(0xFFFF6B6B);
  static const Color blue = Color(0xFF74B9FF);
  static const Color green = Color(0xFF88D498);
  // Semantic colors are paired with dark ink on light surfaces.
  static const Color success = Color(0xFF88D498);
  static const Color warning = Color(0xFFFFD23F);
  static const Color error = Color(0xFFB3261E);
  static const Color info = Color(0xFF74B9FF);
}

enum NeoThemeVariant { green, blue, orange, purple }

extension NeoThemeVariantLabel on NeoThemeVariant {
  String get label => switch (this) {
    NeoThemeVariant.green => 'Neo Green',
    NeoThemeVariant.blue => 'Neo Blue',
    NeoThemeVariant.orange => 'Neo Orange',
    NeoThemeVariant.purple => 'Neo Purple',
  };
}

class _PaletteExtension extends ThemeExtension<_PaletteExtension> {
  const _PaletteExtension(this.palette);
  final NeoPalette palette;
  @override
  _PaletteExtension copyWith({NeoPalette? palette}) => _PaletteExtension(palette ?? this.palette);
  @override
  _PaletteExtension lerp(covariant _PaletteExtension? other, double t) => t < .5 ? this : (other ?? this);
}

/// Light-only neobrutalist palette. [muted] is a readable ink tone; [mutedSurface]
/// is the warm neutral used for backgrounds and separators.
class NeoPalette {
  const NeoPalette({required this.background, required this.surface, required this.primary,
    required this.secondary, required this.accent, required this.highlight,
    required this.text, required this.border, required this.shadow, required this.muted,
    required this.mutedSurface});
  final Color background, surface, primary, secondary, accent, highlight;
  final Color text, border, shadow, muted, mutedSurface;

  static const light = NeoPalette(
    background: Color(0xFFFFF5D9), surface: Color(0xFFFFFFFF),
    primary: Color(0xFFFFDF3F), secondary: Color(0xFFFF8DDC),
    accent: Color(0xFF8FC9FF), highlight: Color(0xFFAFF56B),
    text: Color(0xFF171717), border: NeoTokens.outline,
    shadow: NeoTokens.outline, muted: Color(0xFF605F58),
    mutedSurface: Color(0xFFFFE8A8),
  );
  static const green = NeoPalette(
    background: NeoTokens.cream, surface: Color(0xFFFFFFFF),
    primary: NeoTokens.lime, secondary: NeoTokens.sunnyYellow,
    accent: Color(0xFF5CE1E6), highlight: Color(0xFFFFED95),
    text: Color(0xFF162621), border: NeoTokens.outline, shadow: NeoTokens.outline,
    muted: Color(0xFF414141), mutedSurface: Color(0xFFD7F1E5),
  );
  static const blue = NeoPalette(
    background: Color(0xFFF0F9FF), surface: Color(0xFFFFFFFF),
    primary: Color(0xFF74C9FF), secondary: Color(0xFFFFB57E),
    accent: Color(0xFFB1E5FF), highlight: Color(0xFFFFD4A8),
    text: Color(0xFF171717), border: NeoTokens.outline, shadow: NeoTokens.outline,
    muted: Color(0xFF414141), mutedSurface: Color(0xFFE0F2FF),
  );
  static const orange = NeoPalette(
    background: Color(0xFFFFF7EC), surface: Color(0xFFFFFFFF),
    primary: Color(0xFFFFAD55), secondary: Color(0xFF8CDFFF),
    accent: Color(0xFFFFD399), highlight: Color(0xFFB7EFFF),
    text: Color(0xFF171717), border: NeoTokens.outline, shadow: NeoTokens.outline,
    muted: Color(0xFF414141), mutedSurface: Color(0xFFFFE9CE),
  );
  static const purple = NeoPalette(
    background: Color(0xFFFAF5FF), surface: Color(0xFFFFFFFF),
    primary: Color(0xFFCB9AFF), secondary: Color(0xFFA6F289),
    accent: Color(0xFFE2C6FF), highlight: Color(0xFFCDF9BA),
    text: Color(0xFF171717), border: NeoTokens.outline, shadow: NeoTokens.outline,
    muted: Color(0xFF414141), mutedSurface: Color(0xFFF0E4FF),
  );
  static NeoPalette forVariant(NeoThemeVariant variant) => switch (variant) {
    NeoThemeVariant.green => green,
    NeoThemeVariant.blue => blue,
    NeoThemeVariant.orange => orange,
    NeoThemeVariant.purple => purple,
  };
  static NeoPalette of(BuildContext context) => Theme.of(context).extension<_PaletteExtension>()?.palette ?? green;
}

class NeoTheme {
  static ThemeData light([NeoThemeVariant variant = NeoThemeVariant.green]) {
    final p = NeoPalette.forVariant(variant);
    const ink = NeoTokens.ink;
    final scheme = ColorScheme.fromSeed(seedColor: p.primary, brightness: Brightness.light)
        .copyWith(primary: p.primary, secondary: p.secondary, surface: p.surface,
          onPrimary: ink, onSecondary: ink, onSurface: ink);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(NeoTokens.controlRadius),
      borderSide: BorderSide(color: p.border, width: NeoTokens.controlBorder),
    );
    const display = 'SpaceGrotesk';
    return ThemeData(
      useMaterial3: true,
      extensions: [_PaletteExtension(p)],
      brightness: Brightness.light,
      fontFamily: 'Manrope',
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: AppBarTheme(backgroundColor: p.background, foregroundColor: ink,
        centerTitle: true, systemOverlayStyle: SystemUiOverlayStyle.dark,
        shape: Border(bottom: BorderSide(color: p.border, width: NeoTokens.border)),
        elevation: 0, scrolledUnderElevation: 0,
        titleTextStyle: const TextStyle(fontFamily: display, color: ink, fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -.5)),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: display, color: ink, fontSize: 48, fontWeight: FontWeight.w700, letterSpacing: -2, height: 1),
        displayMedium: TextStyle(fontFamily: display, color: ink, fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: -1.5),
        headlineLarge: TextStyle(fontFamily: display, color: ink, fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -1.5, height: 1.02),
        headlineMedium: TextStyle(fontFamily: display, color: ink, fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -1),
        headlineSmall: TextStyle(fontFamily: display, color: ink, fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -.8),
        titleLarge: TextStyle(fontFamily: display, color: ink, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -.4),
        titleMedium: TextStyle(fontFamily: display, color: ink, fontSize: 16, fontWeight: FontWeight.w700),
        titleSmall: TextStyle(fontFamily: display, color: ink, fontSize: 14, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
        bodyMedium: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w500, height: 1.4),
        bodySmall: TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w500, height: 1.4),
        labelMedium: TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w700),
        labelSmall: TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w700),
        labelLarge: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w700),
      ),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: p.surface,
        labelStyle: TextStyle(color: p.muted),
        floatingLabelStyle: TextStyle(color: p.text, fontWeight: FontWeight.w700),
        hintStyle: TextStyle(color: p.muted),
        border: border, enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: BorderSide(color: p.border, width: 3)),
        errorBorder: border.copyWith(borderSide: const BorderSide(color: NeoTokens.outline, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: p.primary, foregroundColor: ink, elevation: 0,
        minimumSize: const Size(48, 48), textStyle: const TextStyle(fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: p.border, width: NeoTokens.border)))),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(
        foregroundColor: ink, minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontWeight: FontWeight.w700))),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        foregroundColor: ink, minimumSize: const Size(48, 48),
        side: BorderSide(color: p.border, width: NeoTokens.controlBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(NeoTokens.radius)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700))),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        side: BorderSide(color: p.border, width: 2),
        fillColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? p.primary : p.surface),
        checkColor: const WidgetStatePropertyAll(ink),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? p.primary : p.surface),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? p.highlight : p.mutedSurface),
        trackOutlineColor: WidgetStatePropertyAll(p.border),
        trackOutlineWidth: const WidgetStatePropertyAll(2),
      ),
      chipTheme: ChipThemeData(backgroundColor: p.surface, selectedColor: p.primary,
        side: BorderSide(color: p.border, width: 2), shape: const StadiumBorder()),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: p.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16)), side: BorderSide(color: NeoTokens.outline, width: NeoTokens.border))),
      dialogTheme: DialogThemeData(backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: NeoTokens.outline, width: NeoTokens.border))),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1.5),
      snackBarTheme: SnackBarThemeData(backgroundColor: ink, behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
    );
  }
}
