import 'package:flutter/material.dart';

const _primary = Color(0xFF075E54);
const _darkBg  = Color(0xFF121B22);

final lightWhatsappTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: _primary),
  primaryColor: _primary,
  useMaterial3: true,
);

final darkWhatsappTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: _darkBg,
  colorScheme: ColorScheme.fromSeed(
    seedColor: _primary,
    brightness: Brightness.dark,
  ),
  useMaterial3: true,
);
