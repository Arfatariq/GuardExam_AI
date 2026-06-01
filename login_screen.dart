// ignore_for_file: deprecated_member_use, duplicate_ignore

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/chairman/chairman_dashboard.dart';
import 'package:flutter_application_2/screens/dashboards/admin/admin_dashboard.dart';

import 'package:flutter_application_2/screens/forgorpassword_screen.dart';
import 'package:flutter_application_2/screens/invigilator/invigilator_dashboard.dart';
import 'package:flutter_application_2/screens/signup_screen.dart';
import 'package:flutter_application_2/screens/student/student_dashboard.dart';

class LoginPage extends StatefulWidget {
  final String selectedRole;
  const LoginPage({super.key, required this.selectedRole});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {

  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey      = GlobalKey<FormState>();

  bool    _obscure  = true;
  bool    _loading  = false;
  String? _errorMsg;

  late AnimationController _animCtrl;

  Color get _accent {
    switch (widget.selectedRole.toLowerCase()) {
      case 'admin':       return const Color(0xFF185FA5);
      case 'invigilator': return const Color(0xFF0F6E56);
      case 'student':     return const Color(0xFF6B46C1);
      case 'chairperson': return const Color(0xFF854F0B);
      default:            return const Color(0xFF185FA5);
    }
  }

  IconData get _roleIcon {
    switch (widget.selectedRole.toLowerCase()) {
      case 'admin':       return Icons.admin_panel_settings_rounded;
      case 'invigilator': return Icons.shield_outlined;
      case 'student':     return Icons.school_outlined;
      case 'chairperson': return Icons.account_balance_outlined;
      default:            return Icons.person_outlined;
    }
  }

  void _pushAndClear(Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => page,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (route) => false,
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _errorMsg = null; });

    try {
      // 1. Firebase Auth
      final UserCredential cred =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email:    _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
      );
      final String uid = cred.user!.uid;

      // 2. Fetch user doc from Firestore
      Map<String, dynamic>? userData = await _fetchUser(uid);

      if (userData == null) {
        setState(() {
          _loading  = false;
          _errorMsg = 'Account not found in database. Please sign up first.';
        });
        return;
      }

      // 3. Role check
      final String dbRole       = (userData['role'] ?? '').toString().toLowerCase();
      final String selectedRole = widget.selectedRole.toLowerCase();

      if (dbRole != selectedRole) {
        await FirebaseAuth.instance.signOut();
        setState(() {
          _loading  = false;
          _errorMsg = 'Wrong portal! You are registered as "${_cap(dbRole)}". '
              'Go back and select the correct role.';
        });
        return;
      }

      // 4. Get name from Firestore (not from email)
      final String name =
          (userData['name'] ?? '').toString().trim().isNotEmpty
              ? userData['name'].toString().trim()
              : _nameFromEmail(_emailCtrl.text);

      setState(() => _loading = false);
      if (!mounted) return;

      // 5. Navigate
      switch (dbRole) {
        case 'student':
          _pushAndClear(StudentDashboardWithDrawer(studentName: name));
          break;
        case 'admin':
          _pushAndClear(const AdminDashboard());
          break;
        case 'invigilator':
          _pushAndClear(InvigilatorDashboard(
            invigilatorName: name,
            invigilatorId:   uid,
          ));
          break;
        case 'chairperson':
          _pushAndClear(ChairpersonDashboard(chairpersonName: name));
          break;
        default:
          setState(() => _errorMsg = 'Unknown role: $dbRole');
      }

    } on FirebaseAuthException catch (e) {
      setState(() { _loading = false; _errorMsg = _authMsg(e.code); });
    } catch (e) {
      setState(() { _loading = false; _errorMsg = 'Error: ${e.toString()}'; });
    }
  }

  Future<Map<String, dynamic>?> _fetchUser(String uid) async {
    for (final col in [
      'users', 'admins', 'students_auth', 'invigilators', 'chairpersons'
    ]) {
      final doc = await FirebaseFirestore.instance.collection(col).doc(uid).get();
      if (doc.exists) return doc.data();
    }
    return null;
  }

  String _authMsg(String code) {
    switch (code) {
      case 'user-not-found':         return 'No account found with this email.';
      case 'wrong-password':         return 'Incorrect password. Please try again.';
      case 'invalid-credential':     return 'Invalid email or password.';
      case 'user-disabled':          return 'Account disabled. Contact administrator.';
      case 'too-many-requests':      return 'Too many attempts. Wait a few minutes.';
      case 'network-request-failed': return 'No internet connection.';
      case 'invalid-email':          return 'Invalid email format.';
      default:                       return 'Login failed. Please try again.';
    }
  }

  String _nameFromEmail(String email) {
    return email.split('@').first
        .replaceAll('.', ' ').replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() + w.substring(1) : w)
        .join(' ');
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: Stack(
        children: [
          Positioned(top: -90,  right: -90, child: _glow(280, 0.06)),
          Positioned(bottom: 50, left: -70, child: _glow(200, 0.04)),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4, top: 4),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white38, size: 18),
                      onPressed: () => Navigator.pop(context),
                    ),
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
                          const SizedBox(height: 8),

                          _Reveal(ctrl: _animCtrl, delay: 0.0,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _accent.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(_roleIcon, size: 13, color: _accent),
                                      const SizedBox(width: 6),
                                      Text(widget.selectedRole,
                                          style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: _accent,
                                              letterSpacing: 0.3)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const Text('Welcome back.',
                                    style: TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: -0.5,
                                        height: 1.1)),
                                const SizedBox(height: 6),
                                Text(
                                  'Sign in to your ${widget.selectedRole} portal',
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.4)),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 40),

                          _Reveal(ctrl: _animCtrl, delay: 0.12,
                            child: _Field(
                              controller: _emailCtrl,
                              hint: 'Email address',
                              icon: Icons.email_outlined,
                              accent: _accent,
                              inputType: TextInputType.emailAddress,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Enter your email';
                                if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
                                return null;
                              },
                            ),
                          ),

                          const SizedBox(height: 14),

                          _Reveal(ctrl: _animCtrl, delay: 0.20,
                            child: _Field(
                              controller: _passwordCtrl,
                              hint: 'Password',
                              icon: Icons.lock_outline_rounded,
                              accent: _accent,
                              obscure: _obscure,
                              suffix: IconButton(
                                icon: Icon(
                                  _obscure ? Icons.visibility_off_outlined
                                           : Icons.visibility_outlined,
                                  size: 18, color: Colors.white30,
                                ),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Enter your password' : null,
                            ),
                          ),

                          const SizedBox(height: 12),

                          _Reveal(ctrl: _animCtrl, delay: 0.26,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onTap: () => Navigator.push(context,
                                    MaterialPageRoute(
                                        builder: (_) => const ForgotPasswordPage())),
                                child: Text('Forgot password?',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: _accent,
                                        fontWeight: FontWeight.w500)),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // ── Error box ─────────────────────────
                          if (_errorMsg != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE24B4A).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: const Color(0xFFE24B4A).withOpacity(0.3)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      color: Color(0xFFE24B4A), size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(_errorMsg!,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFFE24B4A),
                                            height: 1.5)),
                                  ),
                                ],
                              ),
                            ),

                          _Reveal(ctrl: _animCtrl, delay: 0.32,
                            child: SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _loading ? null : _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _accent,
                                  disabledBackgroundColor: _accent.withOpacity(0.45),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        width: 20, height: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2, color: Colors.white))
                                    : const Text('Sign In',
                                        style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white)),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          _Reveal(ctrl: _animCtrl, delay: 0.38,
                            child: Row(children: [
                              Expanded(child: Divider(
                                  color: Colors.white.withOpacity(0.08), thickness: 1)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: Text('or',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white.withOpacity(0.22))),
                              ),
                              Expanded(child: Divider(
                                  color: Colors.white.withOpacity(0.08), thickness: 1)),
                            ]),
                          ),

                          const SizedBox(height: 20),

                          _Reveal(ctrl: _animCtrl, delay: 0.44,
                            child: SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: OutlinedButton(
                                onPressed: () => Navigator.push(context,
                                    MaterialPageRoute(builder: (_) =>
                                        SignupPage(selectedRole: widget.selectedRole))),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                      color: Colors.white.withOpacity(0.1)),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                ),
                                child: Text("Don't have an account? Sign Up",
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withOpacity(0.5))),
                              ),
                            ),
                          ),

                          const SizedBox(height: 36),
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

  Widget _glow(double size, double opacity) => Container(
        width: size, height: size,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _accent.withOpacity(opacity)));
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final Color accent;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? inputType;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller, required this.hint,
    required this.icon,       required this.accent,
    this.obscure = false,     this.suffix,
    this.inputType,           this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller, obscureText: obscure,
      keyboardType: inputType, validator: validator,
      style: const TextStyle(fontSize: 14, color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 14),
        prefixIcon: Icon(icon, size: 18, color: accent.withOpacity(0.7)),
        suffixIcon: suffix,
        filled: true, fillColor: const Color(0xFF161B27),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.06))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.06))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: accent, width: 1.2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE24B4A), width: 1)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE24B4A), width: 1.2)),
        errorStyle: const TextStyle(fontSize: 11, color: Color(0xFFE24B4A)),
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  final AnimationController ctrl;
  final double delay;
  final Widget child;
  const _Reveal({required this.ctrl, required this.delay, required this.child});

  @override
  Widget build(BuildContext context) {
    final end      = (delay + 0.5).clamp(0.0, 1.0);
    final interval = Interval(delay.clamp(0.0, 1.0), end, curve: Curves.easeOut);
    final fade     = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: ctrl, curve: interval));
    final slide    = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: ctrl, curve: interval));
    return FadeTransition(opacity: fade,
        child: SlideTransition(position: slide, child: child));
  }
}