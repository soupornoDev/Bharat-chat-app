import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/bc_widgets.dart';
import 'login_screen.dart';

/// SCREEN 02: 3-Step Onboarding Experience
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _pages = [
    _OnboardingSlide(
      type: _SlideType.privacy,
      tag: 'END-TO-END ENCRYPTED',
      title: 'Private Conversations',
      description:
          'Every message and call is protected with zero-knowledge encryption. Only you and your recipient hold the keys.',
    ),
    _OnboardingSlide(
      type: _SlideType.devices,
      tag: 'SEAMLESS MULTI-DEVICE',
      title: 'Connect Everywhere',
      description:
          'Switch effortlessly between your phone, tablet, and desktop with instant encrypted synchronization.',
    ),
    _OnboardingSlide(
      type: _SlideType.communities,
      tag: 'CALLS, GROUPS & CHANNELS',
      title: 'Stay Connected',
      description:
          'Enjoy crystal-clear voice and video calls, rich group chats, and verified communities built for Bharat.',
    ),
  ];

  Future<void> _finishOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_seen_onboarding', true);
    } catch (_) {}

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, _, _) => const LoginScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: BcTokens.medium,
      ),
    );
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(duration: BcTokens.medium, curve: Curves.easeInOutCubic);
    } else {
      _finishOnboarding();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: context.bc.bg,
      body: SafeArea(
        child: BcResponsiveCenter(
          maxWidth: 560,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: BcTokens.s24, vertical: BcTokens.s12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const BharatChatMark(size: 34),
                        const SizedBox(width: 10),
                        Text('BharatChat', style: context.tt.titleLarge),
                      ],
                    ),
                    AnimatedOpacity(
                      opacity: isLast ? 0 : 1,
                      duration: BcTokens.fast,
                      child: TextButton(
                        onPressed: isLast ? null : _finishOnboarding,
                        child: Text('Skip', style: context.tt.titleSmall?.copyWith(color: context.bc.textSecondary)),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, index) {
                    final item = _pages[index];
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final illusHeight = math.min(270.0, math.max(150.0, constraints.maxHeight * 0.44));
                        return SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: BcTokens.s24, vertical: BcTokens.s8),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: constraints.maxHeight - 16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: illusHeight,
                                  decoration: BoxDecoration(
                                    color: context.bc.surface,
                                    borderRadius: BorderRadius.circular(BcTokens.r24),
                                    border: Border.all(color: context.bc.border),
                                  ),
                                  child: Center(
                                    child: CustomPaint(
                                      size: Size(220, illusHeight * 0.72),
                                      painter: _OnboardingPainter(type: item.type, accent: context.bc.accent, isDark: context.isDark),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: BcTokens.s24),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: context.bc.accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(BcTokens.rFull),
                                  ),
                                  child: Text(
                                    item.tag,
                                    style: context.tt.labelSmall?.copyWith(color: context.bc.accent),
                                  ),
                                ),
                                const SizedBox(height: BcTokens.s12),
                                Text(item.title, style: context.tt.headlineMedium, textAlign: TextAlign.center),
                                const SizedBox(height: BcTokens.s12),
                                Text(item.description, style: context.tt.bodyMedium, textAlign: TextAlign.center),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(BcTokens.s24, 0, BcTokens.s24, BcTokens.s24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(_pages.length, (i) {
                        final active = i == _currentPage;
                        return AnimatedContainer(
                          duration: BcTokens.medium,
                          margin: const EdgeInsets.only(right: 8),
                          width: active ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active ? context.bc.accent : context.bc.border,
                            borderRadius: BorderRadius.circular(BcTokens.rFull),
                          ),
                        );
                      }),
                    ),
                    BcPrimaryButton(
                      label: isLast ? 'Get Started' : 'Continue',
                      icon: isLast ? Icons.arrow_forward_rounded : Icons.chevron_right_rounded,
                      fullWidth: false,
                      onPressed: _nextPage,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _SlideType { privacy, devices, communities }

class _OnboardingSlide {
  final _SlideType type;
  final String tag, title, description;
  const _OnboardingSlide({
    required this.type,
    required this.tag,
    required this.title,
    required this.description,
  });
}

class _OnboardingPainter extends CustomPainter {
  final _SlideType type;
  final Color accent;
  final bool isDark;

  _OnboardingPainter({required this.type, required this.accent, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (type == _SlideType.privacy) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.12, h * 0.34, w * 0.44, h * 0.25), const Radius.circular(14)),
        Paint()..color = BcTokens.electricIndigo.withValues(alpha: 0.22),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.44, h * 0.20, w * 0.44, h * 0.25), const Radius.circular(14)),
        Paint()..color = accent.withValues(alpha: 0.30),
      );

      final c = Offset(w * 0.5, h * 0.54);
      final shield = Path()
        ..moveTo(c.dx, c.dy - 36)
        ..lineTo(c.dx + 28, c.dy - 22)
        ..lineTo(c.dx + 28, c.dy + 8)
        ..cubicTo(c.dx + 28, c.dy + 28, c.dx, c.dy + 42, c.dx, c.dy + 42)
        ..cubicTo(c.dx, c.dy + 42, c.dx - 28, c.dy + 28, c.dx - 28, c.dy + 8)
        ..lineTo(c.dx - 28, c.dy - 22)
        ..close();

      canvas.drawPath(
        shield,
        Paint()..shader = BcTokens.accentGradient(accent).createShader(Rect.fromCenter(center: c, width: 60, height: 80)),
      );
      canvas.drawArc(
        Rect.fromCircle(center: Offset(c.dx, c.dy - 4), radius: 9),
        math.pi,
        math.pi,
        false,
        Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2.8,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(c.dx, c.dy + 8), width: 22, height: 16), const Radius.circular(4)),
        Paint()..color = Colors.white,
      );
    } else if (type == _SlideType.devices) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.14, h * 0.26, w * 0.52, h * 0.36), const Radius.circular(10)),
        Paint()..color = isDark ? const Color(0xFF1E2238) : const Color(0xFFCBD5E1),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.18, h * 0.30, w * 0.44, h * 0.28), const Radius.circular(6)),
        Paint()..color = isDark ? const Color(0xFF0E1120) : Colors.white,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.56, h * 0.34, w * 0.28, h * 0.48), const Radius.circular(14)),
        Paint()..color = isDark ? const Color(0xFF282D4A) : const Color(0xFF334155),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.60, h * 0.42, w * 0.20, h * 0.12), const Radius.circular(6)),
        Paint()..color = accent,
      );
      final arc = Path()
        ..moveTo(w * 0.40, h * 0.30)
        ..quadraticBezierTo(w * 0.54, h * 0.16, w * 0.68, h * 0.32);
      canvas.drawPath(
        arc,
        Paint()..color = BcTokens.saffronAccent..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeCap = StrokeCap.round,
      );
    } else {
      final c = Offset(w * 0.5, h * 0.48);
      canvas.drawCircle(c, 58, Paint()..color = accent.withValues(alpha: 0.14)..style = PaintingStyle.stroke..strokeWidth = 2);
      canvas.drawCircle(c, 42, Paint()..color = accent.withValues(alpha: 0.24)..style = PaintingStyle.stroke..strokeWidth = 2);
      canvas.drawCircle(c, 28, Paint()..shader = BcTokens.accentGradient(accent).createShader(Rect.fromCircle(center: c, radius: 28)));
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(c.dx - 3, c.dy), width: 18, height: 14), const Radius.circular(4)),
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(Offset(w * 0.20, h * 0.30), 16, Paint()..color = BcTokens.oceanBlue);
      canvas.drawCircle(Offset(w * 0.80, h * 0.30), 16, Paint()..color = BcTokens.saffronAccent);
      canvas.drawCircle(Offset(w * 0.76, h * 0.72), 17, Paint()..color = BcTokens.success);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
