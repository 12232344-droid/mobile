import 'package:flutter/material.dart';

class AppTheme {
  // Colors
  static const Color darkNavy = Color(0xFF0D0D2B);
  static const Color cardDark = Color(0xFF1A1A3E);
  static const Color purpleAccent = Color(0xFF7B2FFF);
  static const Color bluePSLight = Color(0xFF0070D1);
  static const Color bluePS = Color(0xFF003087);
  static const Color greenXbox = Color(0xFF107C10);
  static const Color greenXboxLight = Color(0xFF52B043);
  static const Color greenBalance = Color(0xFF00C853);
  static const Color steamDark = Color(0xFF1B2838);
  static const Color steamLight = Color(0xFF2A475E);
  static const Color nintendoRed = Color(0xFFE4000F);
  static const Color topBarStart = Color(0xFF1A0A3D);
  static const Color topBarEnd = Color(0xFF0D1A4D);
  static const Color heroBannerStart = Color(0xFF1A1A6E);
  static const Color heroBannerEnd = Color(0xFF0D2080);
  static const Color navBarBg = Color(0xFF12122A);
  static const Color xboxDark = Color(0xFF0D2B0D);
  static const Color textSecondary = Color(0xFFB0B0D0);
  static const Color textMuted = Color(0xFF8888AA);
  static const Color borderSubtle = Color(0xFF2A2A5A);
  static const Color dealAmber = Color(0xFFFF9800);
  static const Color dealCoral = Color(0xFFFF4081);
  static const Color statusPaid = Color(0xFF00C853);
  static const Color statusPending = Color(0xFFFFB300);
  static const Color statusRefunded = Color(0xFF9E9EC0);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkNavy,
      colorScheme: const ColorScheme.dark(
        primary: purpleAccent,
        secondary: greenBalance,
        surface: cardDark,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBarBg,
        indicatorColor: const Color(0xFF1A1A4A),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 10, color: Colors.white),
        ),
      ),
    );
  }
}

