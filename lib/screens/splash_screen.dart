import 'dart:math';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _carController;
  late AnimationController _fadeController;
  late AnimationController _roadController;
  late AnimationController _bounceController;

  late Animation<double> _carPosition;
  late Animation<double> _fadeIn;
  late Animation<double> _roadDash;
  late Animation<double> _bounce;
  late Animation<double> _carRotation;

  @override
  void initState() {
    super.initState();

    // Car drives in from left to center
    _carController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _carPosition = Tween<double>(begin: -1.5, end: 0.0).animate(
      CurvedAnimation(parent: _carController, curve: Curves.easeOutCubic),
    );
    _carRotation = Tween<double>(begin: -0.05, end: 0.0).animate(
      CurvedAnimation(parent: _carController, curve: Curves.easeOut),
    );

    // Bounce after car arrives
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _bounce = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    // Road dashes animation
    _roadController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _roadDash = Tween<double>(begin: 0, end: 1).animate(_roadController);

    // Fade in text and logo
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _startAnimation();
  }

  void _startAnimation() async {
    // Road starts moving
    _roadController.repeat();

    // Wait a moment, then car drives in
    await Future.delayed(const Duration(milliseconds: 300));
    _carController.forward();

    // After car arrives, bounce
    await Future.delayed(const Duration(milliseconds: 1200));
    _bounceController.forward();

    // Fade in text
    await Future.delayed(const Duration(milliseconds: 200));
    _fadeController.forward();

    // Wait then go to main screen
    await Future.delayed(const Duration(milliseconds: 1800));
    widget.onFinished();
  }

  @override
  void dispose() {
    _carController.dispose();
    _fadeController.dispose();
    _roadController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0047A0), Color(0xFF002D6B)],
          ),
        ),
        child: Stack(
          children: [
            // Animated road dashes at bottom
            Positioned(
              bottom: 160,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _roadDash,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size(MediaQuery.of(context).size.width, 80),
                    painter: _RoadPainter(_roadDash.value),
                  );
                },
              ),
            ),

            // Car animation
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),

                  // App icon
                  AnimatedBuilder(
                    animation: _fadeIn,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _fadeIn.value,
                        child: Transform.scale(
                          scale: 0.5 + _fadeIn.value * 0.5,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/icon/app_icon.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  // Car
                  AnimatedBuilder(
                    animation: Listenable.merge([_carPosition, _bounce]),
                    builder: (context, child) {
                      final bounceOffset = _bounce.value > 0
                          ? sin(_bounce.value * pi * 2) * 5 * (1 - _bounce.value)
                          : 0.0;
                      return Transform.translate(
                        offset: Offset(
                          _carPosition.value * MediaQuery.of(context).size.width * 0.5,
                          bounceOffset,
                        ),
                        child: Transform.rotate(
                          angle: _carRotation.value,
                          child: const _CarWidget(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  // App name
                  AnimatedBuilder(
                    animation: _fadeIn,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _fadeIn.value,
                        child: Transform.translate(
                          offset: Offset(0, 20 * (1 - _fadeIn.value)),
                          child: Column(
                            children: [
                              const Text(
                                '한국 운전면허 시험',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Korean Driver License Test',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withValues(alpha: 0.7),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 50),

                  // Loading indicator
                  AnimatedBuilder(
                    animation: _fadeIn,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _fadeIn.value,
                        child: SizedBox(
                          width: 180,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              backgroundColor: Colors.white.withValues(alpha: 0.15),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                              minHeight: 4,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Wheel tracks (particles behind car)
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _fadeIn,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeIn.value,
                    child: const Center(
                      child: Text(
                        'Unchon App  •  v1.0',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== CAR WIDGET ====================
class _CarWidget extends StatelessWidget {
  const _CarWidget();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 90,
      child: CustomPaint(
        painter: _CarPainter(),
      ),
    );
  }
}

class _CarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.92),
        width: w * 0.85,
        height: h * 0.12,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );

    // Car body (main)
    final bodyPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final bodyPath = Path()
      ..moveTo(w * 0.05, h * 0.55)
      ..lineTo(w * 0.15, h * 0.55)
      ..lineTo(w * 0.22, h * 0.2)
      ..lineTo(w * 0.78, h * 0.2)
      ..lineTo(w * 0.85, h * 0.55)
      ..lineTo(w * 0.95, h * 0.55)
      ..quadraticBezierTo(w, h * 0.55, w, h * 0.62)
      ..lineTo(w, h * 0.78)
      ..quadraticBezierTo(w, h * 0.85, w * 0.95, h * 0.85)
      ..lineTo(w * 0.05, h * 0.85)
      ..quadraticBezierTo(0, h * 0.85, 0, h * 0.78)
      ..lineTo(0, h * 0.62)
      ..quadraticBezierTo(0, h * 0.55, w * 0.05, h * 0.55)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Windows (blue tinted)
    final windowPaint = Paint()..color = const Color(0xFF5BA8FF);

    // Left window
    final leftWindow = Path()
      ..moveTo(w * 0.24, h * 0.25)
      ..lineTo(w * 0.48, h * 0.25)
      ..lineTo(w * 0.48, h * 0.5)
      ..lineTo(w * 0.18, h * 0.5)
      ..close();
    canvas.drawPath(leftWindow, windowPaint);

    // Right window
    final rightWindow = Path()
      ..moveTo(w * 0.52, h * 0.25)
      ..lineTo(w * 0.76, h * 0.25)
      ..lineTo(w * 0.82, h * 0.5)
      ..lineTo(w * 0.52, h * 0.5)
      ..close();
    canvas.drawPath(rightWindow, windowPaint);

    // Headlights
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.02, h * 0.58, w * 0.1, h * 0.12),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFFD700),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.88, h * 0.58, w * 0.1, h * 0.12),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFF4444),
    );

    // Wheels
    final wheelPaint = Paint()..color = const Color(0xFF333333);
    canvas.drawCircle(Offset(w * 0.25, h * 0.85), h * 0.14, wheelPaint);
    canvas.drawCircle(Offset(w * 0.75, h * 0.85), h * 0.14, wheelPaint);
    // Rims
    final rimPaint = Paint()..color = const Color(0xFFCCCCCC);
    canvas.drawCircle(Offset(w * 0.25, h * 0.85), h * 0.07, rimPaint);
    canvas.drawCircle(Offset(w * 0.75, h * 0.85), h * 0.07, rimPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==================== ROAD PAINTER ====================
class _RoadPainter extends CustomPainter {
  final double progress;
  _RoadPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Road background
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.2, w, h * 0.6),
      Paint()..color = const Color(0xFF1A1A2E).withValues(alpha: 0.3),
    );

    // Road lines (dashes moving)
    final dashPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    const dashWidth = 30.0;
    const dashGap = 25.0;
    final offset = (progress * (dashWidth + dashGap)) % (dashWidth + dashGap);

    for (double x = -dashWidth + offset; x < w; x += dashWidth + dashGap) {
      canvas.drawLine(
        Offset(x, h * 0.5),
        Offset(x + dashWidth, h * 0.5),
        dashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) =>
      progress != oldDelegate.progress;
}
