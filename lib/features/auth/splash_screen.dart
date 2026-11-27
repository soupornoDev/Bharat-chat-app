import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import '../navigation/app_shell.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';

/// SCREEN 01: Splash Screen
class BharatSplashScreen extends StatefulWidget {
  const BharatSplashScreen({super.key});

  @override
  State<BharatSplashScreen> createState() => _BharatSplashScreenState();
}

class _BharatSplashScreenState extends State<BharatSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _entranceController;
  late AnimationController _particleController;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _footerFade;

  final List<_Particle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: BcTokens.splashDuration,
    );

    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.75, curve: BcTokens.smoothCurve),
      ),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      ),
    );
    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.25, 0.85, curve: Curves.easeOut),
      ),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.25, 0.85, curve: BcTokens.smoothCurve),
      ),
    );
    _footerFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
      ),
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    for (int i = 0; i < 24; i++) {
      _particles.add(_Particle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        radius: _random.nextDouble() * 1.5 + 1.0,
        opacity: _random.nextDouble() * 0.4 + 0.15,
        speed: _random.nextDouble() * 0.08 + 0.04,
      ));
    }

    _entranceController.forward();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;

    Widget target = const OnboardingScreen();
    try {
      final prefs = await SharedPreferences.getInstance();
      final seenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
      final loggedIn = prefs.getBool('is_logged_in') ?? false;
      if (seenOnboarding) {
        target = loggedIn ? const BcAppShell() : const LoginScreen();
      }
    } catch (_) {}

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, _, _) => target,
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: BcTokens.slow,
      ),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final centerGlow = isDark ? const Color(0xFF1A1435) : const Color(0xFFEDE9FE);

    return Scaffold(
      backgroundColor: context.bc.bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: 1.1,
                  colors: [centerGlow, context.bc.surface, context.bc.bg],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _particleController,
              builder: (context, child) => CustomPaint(
                painter: _ParticlePainter(
                  particles: _particles,
                  progress: _particleController.value,
                  color: context.bc.accent.withValues(alpha: isDark ? 0.45 : 0.25),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 4),
                AnimatedBuilder(
                  animation: _entranceController,
                  builder: (context, child) => Opacity(
                    opacity: _logoFade.value,
                    child: Transform.scale(scale: _logoScale.value, child: child),
                  ),
                  child: const BharatChatMark(size: 96),
                ),
                const SizedBox(height: BcTokens.s24),
                SlideTransition(
                  position: _textSlide,
                  child: FadeTransition(
                    opacity: _textFade,
                    child: Column(
                      children: [
                        RichText(
                          text: TextSpan(
                            style: context.tt.displaySmall,
                            children: [
                              const TextSpan(text: 'Bharat'),
                              TextSpan(
                                text: 'Chat',
                                style: TextStyle(color: context.bc.accent),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'YOUR CONVERSATIONS. YOUR PRIVACY. YOUR CONTROL.',
                          textAlign: TextAlign.center,
                          style: context.tt.labelSmall?.copyWith(letterSpacing: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 5),
                FadeTransition(
                  opacity: _footerFade,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: BcTokens.s32),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(BcTokens.rFull),
                          child: SizedBox(
                            width: 48,
                            height: 3,
                            child: LinearProgressIndicator(
                              backgroundColor: context.bc.border,
                              valueColor: AlwaysStoppedAnimation<Color>(context.bc.accent),
                            ),
                          ),
                        ),
                        const SizedBox(height: BcTokens.s16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.lock_outline_rounded, size: 13, color: context.bc.textSecondary),
                            const SizedBox(width: 6),
                            Text('End-to-End Encrypted', style: context.tt.bodySmall),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Particle {
  final double x, y, radius, opacity, speed;
  const _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.opacity,
    required this.speed,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final Color color;

  _ParticlePainter({required this.particles, required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final currentY = (p.y - progress * p.speed) % 1.0;
      final paint = Paint()
        ..color = color.withValues(alpha: p.opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
      canvas.drawCircle(Offset(p.x * size.width, currentY * size.height), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
