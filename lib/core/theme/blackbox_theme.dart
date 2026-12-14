import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BlackboxColors {
  static const obsidian = Color(0xFF09090B);
  static const carbon = Color(0xFF121215);
  static const steelBorder = Color(0xFF232329);
  static const bone = Color(0xFFF4F4F5);
  static const ash = Color(0xFF8B8B95);
  static const signalOrange = Color(0xFFFF5A1F);
  static const telemetryGreen = Color(0xFF10B981);
}

class BlackboxTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: BlackboxColors.obsidian,
        colorScheme: const ColorScheme.dark(
          surface: BlackboxColors.carbon,
          primary: BlackboxColors.signalOrange,
          onPrimary: Colors.white,
        ),
        textTheme: GoogleFonts.spaceGroteskTextTheme(ThemeData.dark().textTheme)
            .apply(
          bodyColor: BlackboxColors.bone,
          displayColor: BlackboxColors.bone,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: BlackboxColors.carbon,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: BlackboxColors.steelBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: BlackboxColors.steelBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: BlackboxColors.signalOrange,
              width: 1.4,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: BlackboxColors.signalOrange),
          ),
          labelStyle: GoogleFonts.jetBrainsMono(
            color: BlackboxColors.ash,
            fontSize: 12,
            letterSpacing: 1.1,
          ),
          hintStyle: const TextStyle(color: Color(0xFF52525B)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: BlackboxColors.bone,
            foregroundColor: BlackboxColors.obsidian,
            elevation: 0,
            minimumSize: const Size.fromHeight(58),
            shape: const StadiumBorder(),
            textStyle: GoogleFonts.spaceGrotesk(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
      );
}

/// Renders the subtle architectural dot-matrix grid behind every screen.
class DotMatrixBackground extends StatelessWidget {
  final Widget child;
  const DotMatrixBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
        child,
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    const spacing = 22.0;
    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
