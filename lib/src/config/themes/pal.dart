import 'package:flutter/material.dart';

/// One accent colour on neutral surfaces. Contrast of text on its surface is at least 4.5:1 (checked in test/ui_test.dart).
class Pal {
  final Color bg, card, text, muted, accent, onAccent, line;
  const Pal(
      {required this.bg,
      required this.card,
      required this.text,
      required this.muted,
      required this.accent,
      required this.onAccent,
      required this.line});

  static const light = Pal(
      bg: Color(0xFFF7F8F7),
      card: Color(0xFFFFFFFF),
      text: Color(0xFF0B0F0D),
      muted: Color(0xFF4B5651),
      accent: Color(0xFF0F7A4F),
      onAccent: Color(0xFFFFFFFF),
      line: Color(0xFFDDE3DF));

  static const dark = Pal(
      bg: Color(0xFF09090B),
      card: Color(0xFF151517),
      text: Color(0xFFFAFAFA),
      muted: Color(0xFFA9B2AD),
      accent: Color(0xFF34D399),
      onAccent: Color(0xFF04140D),
      line: Color(0xFF2A2A2E));

  static Pal of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// WCAG contrast ratio between two colours.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
