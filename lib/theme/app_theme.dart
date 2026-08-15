import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF1E3A8A); // biru tua (header)
  static const accentYellow = Color(0xFFFFC107);
  static const accentGreen = Color(0xFF16A34A);
  static const accentRed = Color(0xFFDC2626);
  static const background = Color(0xFFF7F7F9);
  static const cardGrey = Color(0xFFE9E9EC);
  static const textDark = Color(0xFF1F2937);
  static const textMuted = Color(0xFF6B7280);
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentYellow,
          foregroundColor: Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
      ),
      fontFamily: 'Roboto',
    );
  }
}

/// Widget dekorasi garis diagonal merah-kuning-hijau, seperti pada wireframe header.
class DiagonalStripe extends StatelessWidget {
  const DiagonalStripe({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 20,
      child: CustomPaint(painter: _StripePainter()),
    );
  }
}

class _StripePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final colors = [AppColors.accentRed, AppColors.accentYellow, AppColors.accentGreen];
    for (int i = 0; i < colors.length; i++) {
      final paint = Paint()..color = colors[i];
      final dx = i * (size.width / colors.length);
      final path = Path()
        ..moveTo(dx + 10, 0)
        ..lineTo(dx + 20, 0)
        ..lineTo(dx + 10, size.height)
        ..lineTo(dx, size.height)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}