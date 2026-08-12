import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Circular quality score gauge widget.
class QualityGauge extends StatelessWidget {
  final double score; // 0 - 100
  final double size;

  const QualityGauge({
    super.key,
    required this.score,
    this.size = 80,
  });

  Color get _color {
    if (score >= 70) return AppColors.green;
    if (score >= 40) return AppColors.yellow;
    return AppColors.red;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ring
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 6,
              color: _color.withValues(alpha: 0.15),
              strokeCap: StrokeCap.round,
            ),
          ),
          // Value ring
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: score / 100),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 6,
                  color: _color,
                  strokeCap: StrokeCap.round,
                ),
              );
            },
          ),
          // Score text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                score.toStringAsFixed(0),
                style: TextStyle(
                  color: _color,
                  fontSize: size * 0.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _tier,
                style: TextStyle(
                  color: _color.withValues(alpha: 0.7),
                  fontSize: size * 0.12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String get _tier {
    if (score >= 70) return 'HIGH';
    if (score >= 40) return 'MED';
    return 'LOW';
  }
}
