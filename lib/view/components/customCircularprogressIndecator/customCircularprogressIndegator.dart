import 'dart:math';
import 'package:flutter/material.dart';
import '../../utils/appcolors/appcolors.dart';


/// A premium, beautiful, and customizable Circular Progress Indicator
/// that rotates smoothly with support for custom sizing, stroke width,
/// solid colors, or gradients.
class CustomCircularProgressIndicator extends StatefulWidget {
  final double size;
  final double strokeWidth;
  final Color? color;
  final Gradient? gradient;

  const CustomCircularProgressIndicator({
    super.key,
    this.size = 50.0,
    this.strokeWidth = 4.5,
    this.color,
    this.gradient,
  });

  @override
  State<CustomCircularProgressIndicator> createState() =>
      _CustomCircularProgressIndicatorState();
}

class _CustomCircularProgressIndicatorState
    extends State<CustomCircularProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progressColor = widget.color ?? AppColor.backgroundYellow;

    return Center(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.rotate(
              angle: _controller.value * 2 * pi,
              child: ShaderMask(
                shaderCallback: (rect) {
                  return (widget.gradient ??
                      SweepGradient(
                        colors: [
                          progressColor.withOpacity(0.0),
                          progressColor.withOpacity(0.3),
                          progressColor.withOpacity(0.7),
                          progressColor,
                        ],
                        stops: const [0.0, 0.35, 0.7, 1.0],
                      ))
                      .createShader(rect);
                },
                child: CircularProgressIndicator(
                  value: 0.82,
                  strokeWidth: widget.strokeWidth,
                  color: Colors.white,
                  backgroundColor: Colors.transparent,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
