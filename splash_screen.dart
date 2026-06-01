// ignore_for_file: deprecated_member_use, duplicate_ignore

import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/role_selectionpage.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  // ── Animation controllers ──────────────────────────────────────
  late AnimationController _logoCtrl;
  late AnimationController _textCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _dotsCtrl;

  // Logo
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _logoGlow;

  // Text
  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _subtitleFade;
  late Animation<Offset> _subtitleSlide;

  // Pulse ring
  late Animation<double> _pulseScale;
  late Animation<double> _pulseOpacity;

  // Dots

  // Pills
  late Animation<double> _pillsFade;
  late Animation<Offset> _pillsSlide;

  @override
  void initState() {
    super.initState();

    // ── Logo controller (0–1200ms) ─────────────────────────────
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoScale = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOutBack),
    );

    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _logoCtrl, curve: const Interval(0.0, 0.5)),
    );

    _logoGlow = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _logoCtrl, curve: const Interval(0.4, 1.0)),
    );

    // ── Text controller (starts at 500ms, duration 800ms) ──────
    _textCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _textCtrl, curve: const Interval(0.0, 0.6)),
    );
    _titleSlide =
        Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
            .animate(CurvedAnimation(
                parent: _textCtrl,
                curve: const Interval(0.0, 0.7, curve: Curves.easeOut)));

    _subtitleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _textCtrl, curve: const Interval(0.3, 1.0)),
    );
    _subtitleSlide =
        Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
            .animate(CurvedAnimation(
                parent: _textCtrl,
                curve: const Interval(0.3, 1.0, curve: Curves.easeOut)));

    _pillsFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _textCtrl, curve: const Interval(0.6, 1.0)),
    );
    _pillsSlide =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
            .animate(CurvedAnimation(
                parent: _textCtrl,
                curve:
                    const Interval(0.6, 1.0, curve: Curves.easeOut)));

    // ── Pulse ring (looping) ───────────────────────────────────
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _pulseScale = Tween<double>(begin: 1.0, end: 1.6).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut),
    );
    _pulseOpacity = Tween<double>(begin: 0.35, end: 0.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut),
    );

    // ── Dots (looping) ─────────────────────────────────────────
    _dotsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();


    // ── Sequence ───────────────────────────────────────────────
    _logoCtrl.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _textCtrl.forward();
    });

    // ── Navigate after 3.5s ────────────────────────────────────
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, a, __) => const RoleSelectionPage(),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    });
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _pulseCtrl.dispose();
    _dotsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Stack(
        children: [
          // ── Background circles (static decorative) ────────────
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // ignore: deprecated_member_use
                color: const Color(0xFF185FA5).withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // ignore: deprecated_member_use
                color: const Color(0xFF0F6E56).withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            top: size.height * 0.35,
            left: -60,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // ignore: deprecated_member_use
                color: const Color(0xFF185FA5).withOpacity(0.04),
              ),
            ),
          ),

          // ── Main content ──────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // Top spacer
                SizedBox(height: size.height * 0.15),

                // ── Logo section ─────────────────────────────────
                AnimatedBuilder(
                  animation: Listenable.merge(
                      [_logoCtrl, _pulseCtrl]),
                  builder: (_, __) {
                    return SizedBox(
                      width: 160,
                      height: 160,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer pulse ring
                          Transform.scale(
                            scale: _pulseScale.value,
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF185FA5)
                                      // ignore: deprecated_member_use
                                      .withOpacity(
                                          _pulseOpacity.value),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          // Inner glow ring
                          Opacity(
                            opacity: _logoGlow.value,
                            child: Container(
                              width: 108,
                              height: 108,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF185FA5)
                                    .withOpacity(0.12),
                              ),
                            ),
                          ),
                          // Logo icon
                          FadeTransition(
                            opacity: _logoFade,
                            child: ScaleTransition(
                              scale: _logoScale,
                              child: Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF161B27),
                                  border: Border.all(
                                    color: const Color(0xFF185FA5)
                                        .withOpacity(0.4),
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF185FA5)
                                          .withOpacity(
                                              0.25 * _logoGlow.value),
                                      blurRadius: 30,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.security_rounded,
                                  size: 38,
                                  color: Color(0xFF185FA5),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                SizedBox(height: size.height * 0.05),

                // ── Title ─────────────────────────────────────────
                AnimatedBuilder(
                  animation: _textCtrl,
                  builder: (_, __) {
                    return Column(
                      children: [
                        FadeTransition(
                          opacity: _titleFade,
                          child: SlideTransition(
                            position: _titleSlide,
                            child: const Text(
                              'SmartGuard AI',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.5,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        FadeTransition(
                          opacity: _subtitleFade,
                          child: SlideTransition(
                            position: _subtitleSlide,
                            child: Text(
                              'AI-Powered Exam Monitoring System',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.4),
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── Feature pills ──────────────────────
                        FadeTransition(
                          opacity: _pillsFade,
                          child: SlideTransition(
                            position: _pillsSlide,
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                _pill('Secure', const Color(0xFF185FA5)),
                                const SizedBox(width: 8),
                                _pill('Intelligent',
                                    const Color(0xFF0F6E56)),
                                const SizedBox(width: 8),
                                _pill('Reliable',
                                    const Color(0xFF6B46C1)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const Spacer(),

                // ── Loading dots ─────────────────────────────────
                AnimatedBuilder(
                  animation: _dotsCtrl,
                  builder: (_, __) {
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: 52),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: List.generate(3, (i) {
                              final delay = i / 3;
                              final t = (_dotsCtrl.value - delay)
                                  .clamp(0.0, 1.0 / 3)
                                  * 3;
                              final opacity = t < 0.5
                                  ? t * 2
                                  : (1 - t) * 2;
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 3),
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF185FA5)
                                      .withOpacity(
                                          0.3 + opacity * 0.7),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Initializing system...',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withOpacity(0.2),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String label, Color color) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 0.8,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color.withOpacity(0.9),
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}