import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static const textTheme = TextTheme(
    headlineSmall: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5),
    titleLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.4),
    titleMedium: TextStyle(fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(height: 1.5),
    bodyMedium: TextStyle(height: 1.45),
  );
}
