import 'package:flutter/material.dart';

import '../utils/managers/app_constants.dart';
import 'pal.dart';

ThemeData _build(Pal p, Brightness b) {
  final base = b == Brightness.dark ? ThemeData.dark() : ThemeData.light();
  final tt = base.textTheme.apply(
      fontFamily: AppConstants.appFontFamily,
      bodyColor: p.text,
      displayColor: p.text);
  OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: c, width: 1.2));
  return base.copyWith(
    scaffoldBackgroundColor: p.bg,
    canvasColor: p.bg,
    primaryColor: p.accent,
    primaryColorLight: p.accent,
    hoverColor: p.card,
    dividerColor: p.line,
    colorScheme: (b == Brightness.dark
            ? const ColorScheme.dark()
            : const ColorScheme.light())
        .copyWith(
            primary: p.accent,
            onPrimary: p.onAccent,
            surface: p.card,
            onSurface: p.text,
            onSurfaceVariant: p.muted,
            outline: p.line),
    textTheme: tt,
    primaryTextTheme: tt,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.card,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      hintStyle: TextStyle(color: p.muted, fontSize: 16),
      border: border(p.line),
      enabledBorder: border(p.line),
      focusedBorder: border(p.accent),
    ),
    snackBarTheme: SnackBarThemeData(
        backgroundColor: p.text,
        contentTextStyle: TextStyle(color: p.bg, fontSize: 15),
        behavior: SnackBarBehavior.floating),
  );
}

ThemeData getApplicationTheme() => _build(Pal.light, Brightness.light);

ThemeData getDarkApplicationTheme() => _build(Pal.dark, Brightness.dark);
