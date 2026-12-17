import 'package:apk_idk/app/theme/neo_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return ((x > y ? x : y) + .05) / ((x < y ? x : y) + .05);
}

void main() {
  test('each theme combines two visibly distinct saturated hues', () {
    for (final variant in NeoThemeVariant.values) {
      final palette = NeoPalette.forVariant(variant);
      final first = HSVColor.fromColor(palette.primary);
      final second = HSVColor.fromColor(palette.secondary);
      final rawDifference = (first.hue - second.hue).abs();
      final hueDifference = rawDifference > 180 ? 360 - rawDifference : rawDifference;
      expect(hueDifference, greaterThanOrEqualTo(15), reason: variant.label);
      expect(first.saturation, greaterThanOrEqualTo(.35), reason: variant.label);
      expect(second.saturation, greaterThanOrEqualTo(.35), reason: variant.label);
      expect(first.value, greaterThanOrEqualTo(.9), reason: variant.label);
      expect(second.value, greaterThanOrEqualTo(.9), reason: variant.label);
    }
  });
  test('text buttons and input hints use readable ink', () {
    for (final variant in NeoThemeVariant.values) {
      final theme = NeoTheme.light(variant);
      final p = NeoPalette.forVariant(variant);
      final foreground = theme.textButtonTheme.style!.foregroundColor!.resolve({})!;
      expect(contrast(foreground, p.surface), greaterThanOrEqualTo(4.5), reason: variant.label);
      expect(contrast(theme.inputDecorationTheme.hintStyle!.color!, p.surface), greaterThanOrEqualTo(4.5));
      expect(contrast(theme.inputDecorationTheme.labelStyle!.color!, p.surface), greaterThanOrEqualTo(4.5));
    }
  });
  test('dark ink remains readable against bright palette colors', () {
    for (final variant in NeoThemeVariant.values) {
      final p = NeoPalette.forVariant(variant);
      for (final background in [p.background, p.surface, p.primary, p.secondary, p.accent, p.highlight, p.mutedSurface]) {
        expect(contrast(p.text, background), greaterThanOrEqualTo(4.5), reason: variant.label);
        expect(contrast(p.muted, background), greaterThanOrEqualTo(4.5), reason: '${variant.label} muted');
      }
    }
  });
}
