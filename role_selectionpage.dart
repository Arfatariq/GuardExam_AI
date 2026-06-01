// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/signup_screen.dart';



class RoleSelectionPage extends StatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  State<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends State<RoleSelectionPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int? _hoveredIndex;

  final List<_RoleData> roles = [
    const _RoleData(
      title: 'Admin',
      desc: 'Full system control — manage users, exams & risk reports',
      icon: Icons.admin_panel_settings_rounded,
      accent: Color(0xFF185FA5),
      lightAccent: Color(0xFFE6F1FB),
      tag: 'Full Access',
    ),
    const _RoleData(
      title: 'Invigilator',
      desc: 'Oversee exam halls, verify students & report incidents',
      icon: Icons.shield_outlined,
      accent: Color(0xFF0F6E56),
      lightAccent: Color(0xFFE1F5EE),
      tag: 'Hall Access',
    ),
    const _RoleData(
      title: 'Student',
      desc: 'View your exam schedule, challan status & results',
      icon: Icons.school_outlined,
      accent: Color(0xFF6B46C1),
      lightAccent: Color(0xFFF3EFFE),
      tag: 'Self Access',
    ),
    const _RoleData(
      title: 'Chairperson',
      desc: 'Monitor analytics, review reports & oversee operations',
      icon: Icons.account_balance_outlined,
      accent: Color(0xFF854F0B),
      lightAccent: Color(0xFFFAEEDA),
      tag: 'Read Only',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Stack(
        children: [
          // ── Background geometric accent ──────────────────────────
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF185FA5).withOpacity(0.07),
              ),
            ),
          ),
          Positioned(
            bottom: 80,
            left: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0F6E56).withOpacity(0.07),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) {
                      final slide = Tween<Offset>(
                        begin: const Offset(0, -0.3),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                          parent: _controller, curve: Curves.easeOut));
                      final fade = Tween<double>(begin: 0, end: 1).animate(
                          CurvedAnimation(
                              parent: _controller,
                              curve: const Interval(0.0, 0.6)));
                      return FadeTransition(
                        opacity: fade,
                        child: SlideTransition(
                          position: slide,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Logo mark
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF185FA5),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.security_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'SmartGuard AI',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white54,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 28),
                              const Text(
                                'Welcome back.',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.1,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Select your role to continue',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.white.withOpacity(0.4),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // ── Role cards ────────────────────────────────────
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: roles.length,
                    itemBuilder: (context, index) {
                      final delay = index * 0.12;
                      return AnimatedBuilder(
                        animation: _controller,
                        builder: (_, __) {
                          final fade = Tween<double>(begin: 0, end: 1).animate(
                            CurvedAnimation(
                              parent: _controller,
                              curve: Interval(
                                (delay).clamp(0.0, 1.0),
                                (delay + 0.5).clamp(0.0, 1.0),
                                curve: Curves.easeOut,
                              ),
                            ),
                          );
                          final slide = Tween<Offset>(
                                  begin: const Offset(0, 0.2),
                                  end: Offset.zero)
                              .animate(CurvedAnimation(
                            parent: _controller,
                            curve: Interval(
                              (delay).clamp(0.0, 1.0),
                              (delay + 0.5).clamp(0.0, 1.0),
                              curve: Curves.easeOut,
                            ),
                          ));
                          return FadeTransition(
                            opacity: fade,
                            child: SlideTransition(
                              position: slide,
                              child: _RoleCard(
                                role: roles[index],
                                index: index,
                                isHovered: _hoveredIndex == index,
                                onHover: (v) => setState(
                                    () => _hoveredIndex = v ? index : null),
                                // ── Navigate to SignupPage with selected role ──
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SignupPage(
                                      selectedRole: roles[index].title,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // ── Footer ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF185FA5),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Secured by SmartGuard AI · Spring 2025',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.25),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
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

// ── Role card ──────────────────────────────────────────────────────
class _RoleCard extends StatelessWidget {
  final _RoleData role;
  final int index;
  final bool isHovered;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;

  const _RoleCard({
    required this.role,
    required this.index,
    required this.isHovered,
    required this.onHover,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MouseRegion(
        onEnter: (_) => onHover(true),
        onExit: (_) => onHover(false),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isHovered
                  ? const Color(0xFF1A2233)
                  : const Color(0xFF161B27),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isHovered
                    ? role.accent.withOpacity(0.5)
                    : Colors.white.withOpacity(0.06),
                width: 1,
              ),
              boxShadow: isHovered
                  ? [
                      BoxShadow(
                        color: role.accent.withOpacity(0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      )
                    ]
                  : [],
            ),
            child: Row(
              children: [
                // Icon container
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isHovered
                        ? role.accent.withOpacity(0.2)
                        : role.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    role.icon,
                    color: isHovered
                        ? role.accent
                        : role.accent.withOpacity(0.7),
                    size: 24,
                  ),
                ),

                const SizedBox(width: 16),

                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            role.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Tag badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: role.accent.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              role.tag,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: role.accent,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        role.desc,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.4),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // Arrow
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isHovered
                        ? role.accent
                        : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: isHovered ? Colors.white : Colors.white30,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Data class ─────────────────────────────────────────────────────
class _RoleData {
  final String title;
  final String desc;
  final IconData icon;
  final Color accent;
  final Color lightAccent;
  final String tag;

  const _RoleData({
    required this.title,
    required this.desc,
    required this.icon,
    required this.accent,
    required this.lightAccent,
    required this.tag,
  });
}