import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/features/timer/application/timer_bloc.dart';

class TimerProgressIndicator extends StatelessWidget {
  const TimerProgressIndicator({
    super.key,
    this.size = 200,
    this.strokeWidth = 14,
  });

  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      builder: (context, state) {
        final double progressValue = (state.initialDuration > 0)
            ? (state.duration / state.initialDuration).clamp(0.0, 1.0)
            : 0.0;

        // Tween the visual progress so changes are smooth
        return SizedBox(
          width: size,
          height: size,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 1.0, end: progressValue),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut, // smooth easing
            builder: (context, animatedValue, child) {
              return CustomPaint(
                painter: _GradientArcPainter(
                  progress: animatedValue,
                  strokeWidth: strokeWidth,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _GradientArcPainter extends CustomPainter {
  _GradientArcPainter({required this.progress, required this.strokeWidth});

  final double progress; // 0.0 .. 1.0
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Draw background circle (subtle)
    final bgPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    // Shadow / glow under the progress arc
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 6
      ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, strokeWidth / 1.2);
    // draw shadow arc for the visible portion slightly offset
    final startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(rect, startAngle, sweepAngle, false, shadowPaint);

    // Gradient arc paint
    final gradient = SweepGradient(
      startAngle: 0.0,
      endAngle: 2 * math.pi,
      stops: const [0.0, 0.5, 1.0],
      colors: [Colors.greenAccent, Colors.teal, Colors.blueAccent],
      transform: GradientRotation(-math.pi / 2),
    );

    final progressPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    // To draw only the arc portion with gradient we use a saveLayer and clip the arc path
    final path = Path()..addArc(rect, startAngle, sweepAngle);
    canvas.drawPath(path, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _GradientArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
