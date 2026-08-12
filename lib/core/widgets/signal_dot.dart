import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../features/watchlist/models/watchlist_coin.dart';

/// Reusable widget — glowing signal indicator dot based on criteria context.
class SignalDot extends StatefulWidget {
  final CoinSignalState state;
  final List<String> criteriaIds;

  const SignalDot({
    super.key,
    required this.state,
    this.criteriaIds = const ['gcdw_sar_cloud'],
  });

  @override
  State<SignalDot> createState() => _SignalDotState();
}

class _SignalDotState extends State<SignalDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.9).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.state == CoinSignalState.signalActive) {
      _pulseController.repeat();
    }
  }

  @override
  void didUpdateWidget(SignalDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == CoinSignalState.signalActive) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat();
      }
    } else {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  bool get _isCriteria2 =>
      widget.criteriaIds.length == 1 &&
      widget.criteriaIds.contains('gcdw_bearish_trigger');

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        if (widget.state == CoinSignalState.signalActive) {
          final opacity = 1.0 - ((_pulseAnimation.value - 0.8) / 1.1);
          return SizedBox(
            width: 14,
            height: 14,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.yellow,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.yellow.withValues(alpha: 0.28),
                        spreadRadius: 4,
                      )
                    ],
                  ),
                ),
                Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.yellow
                            .withValues(alpha: opacity.clamp(0.0, 1.0)),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        Color bgColor;
        Color? borderColor;
        List<BoxShadow>? shadow;

        if (_isCriteria2) {
          // Criteria 2 flow: IDLE → SETUP (green/GCDW) → SIGNAL
          switch (widget.state) {
            case CoinSignalState.setupPhase:
              bgColor = AppColors.green;
              shadow = [BoxShadow(color: context.greenDim, spreadRadius: 3)];
              break;
            case CoinSignalState.idle:
            case CoinSignalState.waitingRed:
            case CoinSignalState.redDetected:
            case CoinSignalState.waitingSar:
              bgColor = Colors.transparent;
              borderColor = context.greyDot;
              break;
            default:
              bgColor = Colors.transparent;
          }
        } else {
          // Criteria 1 flow: IDLE → RED → GREEN/SETUP → SIGNAL
          switch (widget.state) {
            case CoinSignalState.redDetected:
              bgColor = AppColors.red;
              shadow = [BoxShadow(color: context.redDim, spreadRadius: 3)];
              break;
            case CoinSignalState.setupPhase:
              bgColor = AppColors.green;
              shadow = [BoxShadow(color: context.greenDim, spreadRadius: 3)];
              break;
            case CoinSignalState.waitingRed:
            case CoinSignalState.idle:
              bgColor = Colors.transparent;
              borderColor = context.greyDot;
              break;
            default:
              bgColor = Colors.transparent;
          }
        }

        return Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bgColor,
            border: borderColor != null
                ? Border.all(color: borderColor, width: 2)
                : null,
            boxShadow: shadow,
          ),
        );
      },
    );
  }
}
