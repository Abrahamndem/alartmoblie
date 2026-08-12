import 'package:flutter/material.dart';

class MiniChart extends StatelessWidget {
  final List<double> data;
  final Color color;
  final bool isPositive;

  const MiniChart({
    super.key,
    required this.data,
    required this.color,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 28,
      child: CustomPaint(
        painter: _MiniChartPainter(
          data: data,
          color: color,
          isPositive: isPositive,
        ),
      ),
    );
  }
}

class _MiniChartPainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final bool isPositive;

  _MiniChartPainter({
    required this.data,
    required this.color,
    required this.isPositive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final minData = data.reduce((a, b) => a < b ? a : b);
    final maxData = data.reduce((a, b) => a > b ? a : b);
    final range = maxData - minData == 0 ? 1 : maxData - minData;

    final path = Path();
    final stepX = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      // Invert Y axis for drawing
      final y = size.height - ((data[i] - minData) / range) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    // Add subtle gradient fill below the line
    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.3),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
