import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DignifyTheme {
  static const Color background = Color(0xFF050505);
  static const Color accentCobalt = Color(0xFF0047FF);
  static const Color accentCyan = Color(0xFF00D1FF);
  static const Color glassGrey = Color(0xFF1A1A1A);

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    primaryColor: accentCobalt,
    textTheme: GoogleFonts.outfitTextTheme(
      const TextTheme(
        headlineLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 32),
        titleMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(color: Colors.white70),
      ),
    ),
  );

  static BoxDecoration cobaltGradient = const BoxDecoration(
    gradient: LinearGradient(
      colors: [accentCobalt, accentCyan],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );
}

class BackgroundBrand extends StatelessWidget {
  final Widget child;
  const BackgroundBrand({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // MARCA DE AGUA REAL (0.1 OPACIDAD)
        Positioned.fill(
          child: Opacity(
            opacity: 0.1,
            child: Center(
              child: Image.asset(
                'assets/images/logo_dignify.png',
                width: MediaQuery.of(context).size.width * 0.8,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
