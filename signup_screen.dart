// ignore_for_file: unused_element, deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/login_screen.dart';

class SignupPage extends StatefulWidget {
  final String selectedRole;
  const SignupPage({super.key, required this.selectedRole});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage>
    with SingleTickerProviderStateMixin {
  // ── Controllers ────────────────────────────────────────────────
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscure = true;
  bool _loading = false;
  String? _errorMsg;

  late AnimationController _animCtrl;

  // ── Role config ────────────────────────────────────────────────
  String get _collection {
    switch (widget.selectedRole.toLowerCase()) {
      case 'admin':
        return 'admins';
      case 'invigilator':
        return 'invigilators';
      case 'student':
        return 'students_auth';
      case 'chairperson':
        return 'chairpersons';
      default:
        return 'users';
    }
  }

  Color get _roleAccent {
    switch (widget.selectedRole.toLowerCase()) {
      case 'admin':
        return const Color(0xFF185FA5);
      case 'invigilator':
        return const Color(0xFF0F6E56);
      case 'student':
        return const Color(0xFF6B46C1);
      case 'chairperson':
        return const Color(0xFF854F0B);
      default:
        return const Color(0xFF185FA5);
    }
  }

  IconData get _roleIcon {
    switch (widget.selectedRole.toLowerCase()) {
      case 'admin':
        return Icons.admin_panel_settings_rounded;
      case 'invigilator':
        return Icons.shield_outlined;
      case 'student':
        return Icons.school_outlined;
      case 'chairperson':
        return Icons.account_balance_outlined;
      default:
        return Icons.person_outlined;
    }
  }

  // ── Firebase signup ────────────────────────────────────────────
  Future<void> _signup() async {
    // 1. Validate form first
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _errorMsg = null;
      _loading = true;
    });

    try {
      // 2. Create Firebase Auth user
      final UserCredential userCred =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
      );

      final String uid = userCred.user!.uid;

      // 3. Store user data in Firestore
      //    Using .set() with merge:true so partial re-runs don't wipe data
      await FirebaseFirestore.instance
          .collection(_collection)
          .doc(uid)
          .set({
        'uid': uid,
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'role': widget.selectedRole,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // 4. Also store a unified 'users' doc for easy role-based lookup
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
        'uid': uid,
        'name': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'role': widget.selectedRole,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // 5. Update display name in Auth profile
      await userCred.user!.updateDisplayName(_nameCtrl.text.trim());

      if (!mounted) return;

      // 6. Show success snackbar before navigating
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Account created successfully!'),
          backgroundColor: const Color(0xFF0F6E56),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

      // 7. Navigate to login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LoginPage(selectedRole: widget.selectedRole),
        ),
      );
    } on FirebaseAuthException catch (e) {
      // ── Translate Firebase error codes to human-readable messages ──
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered. Please log in instead.';
          break;
        case 'invalid-email':
          message = 'The email address is not valid.';
          break;
        case 'weak-password':
          message = 'Password is too weak. Use at least 6 characters.';
          break;
        case 'network-request-failed':
          message = 'No internet connection. Please check your network.';
          break;
        case 'operation-not-allowed':
          message =
              'Email/password sign-up is not enabled. Enable it in Firebase Console → Authentication → Sign-in Methods.';
          break;
        default:
          message = e.message ?? 'An error occurred. Please try again.';
      }
      setState(() {
        _loading = false;
        _errorMsg = message;
      });
    } catch (e) {
      // ── Catch Firestore write errors separately ──
      setState(() {
        _loading = false;
        _errorMsg =
            'Account created but profile save failed. Error: ${e.toString()}';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..forward();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Stack(
        children: [
          // Background circles
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _roleAccent.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: -60,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _roleAccent.withOpacity(0.04),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // ── Top bar ──────────────────────────────────────
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white54, size: 18),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Header ──────────────────────────
                          _AnimatedSection(
                            controller: _animCtrl,
                            delay: 0.0,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _roleAccent.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(_roleIcon,
                                          size: 13, color: _roleAccent),
                                      const SizedBox(width: 6),
                                      Text(
                                        widget.selectedRole,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: _roleAccent,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Create account',
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Fill in your details to get started',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withOpacity(0.4),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),

                          // ── Form fields ─────────────────────
                          _AnimatedSection(
                            controller: _animCtrl,
                            delay: 0.15,
                            child: Column(
                              children: [
                                _DarkField(
                                  controller: _nameCtrl,
                                  hint: 'Full Name',
                                  icon: Icons.person_outline_rounded,
                                  accent: _roleAccent,
                                  validator: (v) =>
                                      v == null || v.trim().isEmpty
                                          ? 'Enter your full name'
                                          : null,
                                ),
                                const SizedBox(height: 14),
                                _DarkField(
                                  controller: _emailCtrl,
                                  hint: 'Email address',
                                  icon: Icons.email_outlined,
                                  accent: _roleAccent,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Enter your email';
                                    }
                                    if (!v.contains('@') || !v.contains('.')) {
                                      return 'Enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                _DarkField(
                                  controller: _phoneCtrl,
                                  hint: 'Phone Number',
                                  icon: Icons.phone_outlined,
                                  accent: _roleAccent,
                                  keyboardType: TextInputType.phone,
                                  validator: (v) =>
                                      v == null || v.trim().length < 10
                                          ? 'Enter a valid phone number'
                                          : null,
                                ),
                                const SizedBox(height: 14),
                                _DarkField(
                                  controller: _passwordCtrl,
                                  hint: 'Password',
                                  icon: Icons.lock_outline_rounded,
                                  accent: _roleAccent,
                                  obscure: _obscure,
                                  suffix: IconButton(
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 18,
                                      color: Colors.white30,
                                    ),
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                  ),
                                  validator: (v) => v == null || v.length < 6
                                      ? 'Password must be at least 6 characters'
                                      : null,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // ── Error message ────────────────────
                          if (_errorMsg != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFFE24B4A).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: const Color(0xFFE24B4A)
                                        .withOpacity(0.3)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      color: Color(0xFFE24B4A), size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMsg!,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFFE24B4A)),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // ── Signup Button ────────────────────
                          _AnimatedSection(
                            controller: _animCtrl,
                            delay: 0.3,
                            child: SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _loading ? null : _signup,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _roleAccent,
                                  disabledBackgroundColor:
                                      _roleAccent.withOpacity(0.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Create Account',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // ── Login redirect ───────────────────
                          _AnimatedSection(
                            controller: _animCtrl,
                            delay: 0.4,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Already have an account? ',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white.withOpacity(0.35),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => LoginPage(
                                          selectedRole: widget.selectedRole),
                                    ),
                                  ),
                                  child: Text(
                                    'Log in',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _roleAccent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),
                        ],
                      ),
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

// ── Dark text field ────────────────────────────────────────────────
class _DarkField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final Color accent;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _DarkField({
    required this.controller,
    required this.hint,
    required this.icon,
    required this.accent,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(
          fontSize: 14, color: Colors.white, fontWeight: FontWeight.w400),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 14),
        prefixIcon: Icon(icon, size: 18, color: accent.withOpacity(0.7)),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFF161B27),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.06)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.06)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accent, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE24B4A), width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: Color(0xFFE24B4A), width: 1.2),
        ),
        errorStyle:
            const TextStyle(fontSize: 11, color: Color(0xFFE24B4A)),
      ),
    );
  }
}

// ── Animated section helper ────────────────────────────────────────
class _AnimatedSection extends StatelessWidget {
  final AnimationController controller;
  final double delay;
  final Widget child;

  const _AnimatedSection({
    required this.controller,
    required this.delay,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final end = (delay + 0.5).clamp(0.0, 1.0);
    final fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
          parent: controller,
          curve: Interval(delay.clamp(0.0, 1.0), end,
              curve: Curves.easeOut)),
    );
    final slide =
        Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero)
            .animate(
      CurvedAnimation(
          parent: controller,
          curve: Interval(delay.clamp(0.0, 1.0), end,
              curve: Curves.easeOut)),
    );
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(position: slide, child: child),
    );
  }
}