import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../design_system/tokens/app_colors.dart';

/// Animated background with floating particles and waves
/// Now uses design system colors for theme consistency
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller1;
  late AnimationController _controller2;
  late AnimationController _controller3;
  late AnimationController _controller4;

  @override
  void initState() {
    super.initState();
    
    _controller1 = AnimationController(
      duration: const Duration(seconds: 25),
      vsync: this,
    )..repeat();
    
    _controller2 = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    _controller3 = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();
    
    _controller4 = AnimationController(
      duration: const Duration(seconds: 18),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
    _controller4.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    
    // Use theme-aware colors for the animated elements
    final accentColor = isDark ? colors.primaryLight : Colors.white;
    
    return Stack(
      children: [
        // Large animated circles
        Positioned(
          top: -150,
          left: -150,
          child: AnimatedBuilder(
            animation: _controller1,
            builder: (context, child) {
              return Transform.rotate(
                angle: _controller1.value * 2 * math.pi,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accentColor.withOpacity(0.1),
                        accentColor.withOpacity(0.05),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        
        Positioned(
          top: 100,
          right: -100,
          child: AnimatedBuilder(
            animation: _controller2,
            builder: (context, child) {
              return Transform.rotate(
                angle: -_controller2.value * 2 * math.pi,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accentColor.withOpacity(0.08),
                        accentColor.withOpacity(0.03),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        
        Positioned(
          bottom: -120,
          left: 50,
          child: AnimatedBuilder(
            animation: _controller3,
            builder: (context, child) {
              return Transform.rotate(
                angle: _controller3.value * 2 * math.pi,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accentColor.withOpacity(0.06),
                        accentColor.withOpacity(0.02),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        
        Positioned(
          top: 300,
          left: 100,
          child: AnimatedBuilder(
            animation: _controller4,
            builder: (context, child) {
              return Transform.rotate(
                angle: -_controller4.value * 2 * math.pi,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accentColor.withOpacity(0.04),
                        accentColor.withOpacity(0.01),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        
        // Floating particles with different sizes
        ...List.generate(30, (index) {
          final size = (index % 3 + 1) * 2.0;
          final speed = (index % 4 + 1) * 0.5;
          
          return Positioned(
            left: (index * 47) % MediaQuery.of(context).size.width,
            top: (index * 73) % MediaQuery.of(context).size.height,
            child: AnimatedBuilder(
              animation: _controller1,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    math.sin(_controller1.value * 2 * math.pi * speed + index) * 15,
                    math.cos(_controller1.value * 2 * math.pi * speed + index) * 15,
                  ),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withOpacity(0.3 - (index % 3) * 0.1),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withOpacity(0.2),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }),
        
        // Subtle wave effect
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: AnimatedBuilder(
            animation: _controller2,
            builder: (context, child) {
              return CustomPaint(
                size: Size(MediaQuery.of(context).size.width, 100),
                painter: WavePainter(
                  animation: _controller2,
                  color: accentColor.withOpacity(0.05),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class WavePainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  WavePainter({required this.animation, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);

    for (double i = 0; i <= size.width; i++) {
      final y = size.height * 0.5 +
          math.sin((i / size.width * 2 * math.pi) + (animation.value * 2 * math.pi)) * 20;
      path.lineTo(i, y);
    }

    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) => true;
}
