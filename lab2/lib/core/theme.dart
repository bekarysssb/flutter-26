import 'package:flutter/material.dart';

/// One seed colour, two brightnesses: dark mode through the theme.
ThemeData buildTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF00796B),
    brightness: brightness,
  ),
);
