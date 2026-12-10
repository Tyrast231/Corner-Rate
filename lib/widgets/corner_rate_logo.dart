import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Widget logo teks "Corner Rate" dengan lengkungan senyum kuning
/// di bawah kata "Rate".
class CornerRateLogo extends StatelessWidget {
  final double fontSize;
  final Color textColor;
  final bool showSmile;

  const CornerRateLogo({
    super.key,
    this.fontSize = 22,
    this.textColor = AppColors.white,
    this.showSmile = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: showSmile ? _SmilePainter(fontSize: fontSize) : null,
      child: Padding(
        padding: EdgeInsets.only(bottom: showSmile ? fontSize * 0.25 : 0),
        child: RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: textColor,
              letterSpacing: 0.5,
            ),
            children: const [
              TextSpan(text: 'Corner '),
              TextSpan(text: 'Rate'),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmilePainter extends CustomPainter {
  final double fontSize;

  _SmilePainter({required this.fontSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accentYellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = fontSize * 0.12
      ..strokeCap = StrokeCap.round;

    // Lengkungan senyum di bawah kata "Rate" (sisi kanan teks)
    final smileWidth = fontSize * 2.2;
    final startX = size.width - smileWidth;
    final y = size.height - fontSize * 0.08;

    final path = Path()
      ..moveTo(startX, y)
      ..quadraticBezierTo(
        startX + smileWidth / 2,
        y + fontSize * 0.35,
        startX + smileWidth,
        y,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
