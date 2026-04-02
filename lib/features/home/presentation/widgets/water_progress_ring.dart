import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:water_tracker/core/theme/app_theme.dart';

class WaterProgressRing extends StatefulWidget {
  final int currentMl;
  final int goalMl;

  const WaterProgressRing({
    super.key,
    required this.currentMl,
    required this.goalMl,
  });

  @override
  State<WaterProgressRing> createState() => _WaterProgressRingState();
}

class _WaterProgressRingState extends State<WaterProgressRing>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _fillController;
  late Animation<double> _fillAnimation;
  double _previousProgress = 0;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fillAnimation = Tween<double>(begin: 0, end: _currentProgress).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeOutCubic),
    );

    _fillController.forward();
  }

  double get _currentProgress {
    if (widget.goalMl <= 0) return 0;
    return (widget.currentMl / widget.goalMl).clamp(0.0, 1.0);
  }

  @override
  void didUpdateWidget(WaterProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentMl != widget.currentMl ||
        oldWidget.goalMl != widget.goalMl) {
      _previousProgress = _fillAnimation.value;
      _fillAnimation =
          Tween<double>(
            begin: _previousProgress,
            end: _currentProgress,
          ).animate(
            CurvedAnimation(
              parent: _fillController,
              curve: Curves.easeOutCubic,
            ),
          );
      _fillController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _fillController.dispose();
    super.dispose();
  }

  String _formatVolume(int ml) {
    if (ml >= 1000) {
      return '${(ml / 1000).toStringAsFixed(1)} L';
    }
    return '$ml ml';
  }

  @override
  Widget build(BuildContext context) {
    final pct = ((widget.currentMl / widget.goalMl) * 100).clamp(0, 100).toInt();
    return Semantics(
      label:
          '${_formatVolume(widget.currentMl)} of ${_formatVolume(widget.goalMl)} — $pct% complete',
      child: AnimatedBuilder(
        animation: Listenable.merge([_waveController, _fillController]),
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
          children: [
            // Decorative floating bubbles
            Positioned(
              top: 10,
              right: -10,
              child: Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: AppColors.softMistBlue,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: -15,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.softMistBlue.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // Main Ring Container
            Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  width: 8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipOval(
                child: Stack(
                  children: [
                    // Wave Painter
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _WavePainter(
                          progress: _fillAnimation.value,
                          waveAnimationValue: _waveController.value,
                          color: AppColors.oceanSkyBlue,
                        ),
                      ),
                    ),

                    // Central Text Overlay
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'CURRENT',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.slateText,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatVolume(widget.currentMl),
                            style: Theme.of(context).textTheme.headlineLarge
                                ?.copyWith(
                                  fontSize: 52,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.charcoalInk,
                                  height: 1.1,
                                ),
                          ),
                          const SizedBox(height: 8),
                          // Goal Pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceContainerLow.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Goal: ${_formatVolume(widget.goalMl)}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.slateText,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double progress;
  final double waveAnimationValue;
  final Color color;

  _WavePainter({
    required this.progress,
    required this.waveAnimationValue,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // We animate a wave traveling right-to-left.
    final path = Path();

    final fillLevel = size.height - (size.height * progress);

    // Decrease amplitude as it gets full or empty
    final waveAmplitude = 12.0 * math.sin(progress * math.pi);
    final waveFrequency = (math.pi * 2) / size.width;
    final offset = waveAnimationValue * size.width;

    path.moveTo(0, size.height);
    path.lineTo(0, fillLevel);

    for (double x = 0; x <= size.width; x++) {
      final y =
          fillLevel + math.sin((x + offset) * waveFrequency) * waveAmplitude;
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.waveAnimationValue != waveAnimationValue ||
        oldDelegate.color != color;
  }
}
