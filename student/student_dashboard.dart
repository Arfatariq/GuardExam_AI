// ignore_for_file: deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/student/challan_status_screen.dart';
import 'package:flutter_application_2/screens/student/exam_schedule_scree.dart';
import 'package:flutter_application_2/screens/student/notices_profilescreen.dart';
import 'package:flutter_application_2/screens/student/rollno_slip_screen.dart';
import 'package:flutter_application_2/services/examguard_service.dart';

class StudentDashboardWithDrawer extends StatefulWidget {
  final String studentName;
  const StudentDashboardWithDrawer({super.key, required this.studentName});

  @override
  State<StudentDashboardWithDrawer> createState() =>
      _StudentDashboardWithDrawerState();
}

class _StudentDashboardWithDrawerState
    extends State<StudentDashboardWithDrawer>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _animCtrl;

  static const Color _accent = Color(0xFF6B46C1);
  static const Color _bg     = Color(0xFF0D1117);
  static const Color _card   = Color(0xFF161B27);

  // ── Student static data ────────────────────────────────────────
  final Map<String, dynamic> _studentData = {
    'rollNo':            '2021-CS-102',
    'department':        'Computer Science',
    'semester':          6,
    'program':           'BS',
    'challanStatus':     'Paid',
    'attendancePercent': 91,
    'upcomingExam':      'Data Structures Final',
    'examDate':          'May 20, 2025',
    'examHall':          'Hall A',
    'seatNo':            'A-14',
  };

  // ── AI Risk state (loaded from Flask) ─────────────────────────
  bool   _aiLoading    = true;
  int    _aiScore      = 0;
  String _aiLevel      = 'LOW';
  List   _aiReasons    = [];
  List   _aiRecs       = [];
  String _aiAssessment = '';
  bool   _aiError      = false;

  // ── Flask student ID (matched from roll number) ───────────────
  // This maps Firebase roll numbers to Flask student IDs
  // In production, store the Flask ID in Firestore during signup
  static const Map<String, String> _rollToFlaskId = {
    '2021-CS-101': 'STU001',
    '2021-CS-102': 'STU002',
    '2022-EE-201': 'STU003',
    '2020-ME-301': 'STU004',
    '2021-CS-103': 'STU005',
    '2022-CS-201': 'STU006',
    '2020-EE-302': 'STU007',
    '2021-BBA-101': 'STU008',
    '2023-CS-101': 'STU009',
    '2022-BBA-202': 'STU010',
    '2021-ME-101': 'STU011',
    '2020-CS-303': 'STU012',
    '2022-ME-201': 'STU013',
    '2021-BBA-102': 'STU014',
    '2023-EE-101': 'STU015',
    '2020-BBA-301': 'STU016',
    '2022-CS-203': 'STU017',
    '2021-EE-102': 'STU018',
    '2020-ME-302': 'STU019',
    '2023-BBA-101': 'STU020',
    '2021-CS-104': 'STU021',
    '2022-EE-202': 'STU022',
    '2020-CS-304': 'STU023',
    '2021-ME-102': 'STU024',
    '2022-BBA-203': 'STU025',
  };

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..forward();
    _loadStudentDataFromFirebase();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  // ── Step 1: Load roll number from Firebase, then call Flask ───
  Future<void> _loadStudentDataFromFirebase() async {
    setState(() { _aiLoading = true; _aiError = false; });

    try {
      // Get current logged-in user's UID
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        _useDefaultRisk();
        return;
      }

      // Fetch student profile from Firestore to get roll number
      String? rollNo;
      for (final col in ['students_auth', 'users']) {
        final doc = await FirebaseFirestore.instance
            .collection(col)
            .doc(uid)
            .get();
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          rollNo = data['rollNo'] ?? data['roll_no'] ?? data['rollno'];

          // Update local student data with real Firestore values
          setState(() {
            if (data['rollNo'] != null) _studentData['rollNo'] = data['rollNo'];
            if (data['department'] != null) _studentData['department'] = data['department'];
            if (data['semester'] != null) _studentData['semester'] = data['semester'];
            if (data['program'] != null) _studentData['program'] = data['program'];
          });
          break;
        }
      }

      if (rollNo == null) {
        // Roll number not in Firebase — use default
        await _loadAIRisk('STU002');
        return;
      }

      // Update roll number in local data
      setState(() => _studentData['rollNo'] = rollNo!);

      // Map roll number to Flask student ID
      final flaskId = _rollToFlaskId[rollNo];
      if (flaskId == null) {
        // Roll not in Flask data — use defaults
        _useDefaultRisk();
        return;
      }

      // Step 2: Call Flask AI
      await _loadAIRisk(flaskId);

    } catch (e) {
      // Firebase failed — try Flask with default student
      await _loadAIRisk('STU002');
    }
  }

  // ── Step 2: Call Flask AI engine ──────────────────────────────
  Future<void> _loadAIRisk(String flaskStudentId) async {
    try {
      final risk = await ExamGuardService.getStudentDetail(flaskStudentId);

      setState(() {
        _aiScore      = risk['risk_score']      ?? 0;
        _aiLevel      = risk['risk_level']      ?? 'LOW';
        _aiReasons    = risk['risk_reasons']    ?? [];
        _aiRecs       = risk['recommendations'] ?? [];
        _aiAssessment = risk['assessment']      ?? '';

        // Sync challan status from Flask
        final challan = risk['challan'];
        if (challan != null) {
          _studentData['challanStatus'] =
              challan['status'] == 'paid' ? 'Paid' : 'Unpaid';
        }

        _aiLoading = false;
        _aiError   = false;
      });
    } catch (e) {
      // Flask not running — show friendly defaults
      _useDefaultRisk();
    }
  }

  void _useDefaultRisk() {
    setState(() {
      _aiScore      = 12;
      _aiLevel      = 'LOW';
      _aiReasons    = [];
      _aiRecs       = [];
      _aiAssessment = 'Flask AI server is not running. Showing default risk status.';
      _aiLoading    = false;
      _aiError      = true;
    });
  }

  // ── Build ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      drawer: _buildDrawer(context),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ── Drawer ─────────────────────────────────────────────────────
  Widget _buildDrawer(BuildContext context) {
    final levelColor = _aiLevel == 'HIGH'
        ? const Color(0xFFE24B4A)
        : _aiLevel == 'MEDIUM'
            ? const Color(0xFFEF9F27)
            : const Color(0xFF3B6D11);
    final levelBg = _aiLevel == 'HIGH'
        ? const Color(0xFFFCEBEB)
        : _aiLevel == 'MEDIUM'
            ? const Color(0xFFFAEEDA)
            : const Color(0xFFEAF3DE);

    return Drawer(
      backgroundColor: _card,
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24,
              left: 20, right: 20, bottom: 24),
          color: _bg,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: _accent.withOpacity(0.2),
              child: Text(_initials(widget.studentName),
                  style: const TextStyle(fontSize: 16,
                      fontWeight: FontWeight.w700, color: _accent)),
            ),
            const SizedBox(height: 10),
            Text(widget.studentName,
                style: const TextStyle(fontSize: 15,
                    fontWeight: FontWeight.w600, color: Colors.white)),
            const SizedBox(height: 3),
            Text(_studentData['rollNo'],
                style: TextStyle(fontSize: 12,
                    color: Colors.white.withOpacity(0.4))),
            const SizedBox(height: 8),
            // Real AI risk badge in drawer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: levelBg, borderRadius: BorderRadius.circular(20)),
              child: Text(
                _aiLoading ? 'LOADING...' : '$_aiLevel RISK · $_aiScore/100',
                style: TextStyle(fontSize: 10,
                    fontWeight: FontWeight.w600, color: levelColor),
              ),
            ),
          ]),
        ),
        Expanded(child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            _drawerItem(Icons.home_outlined, 'Home', 0),
            _drawerItem(Icons.qr_code_rounded, 'Roll Number Slip', 1),
            _drawerItem(Icons.calendar_month_outlined, 'Exam Schedule', 2),
            _drawerItem(Icons.receipt_long_outlined, 'Challan Status', 3),
            _drawerItem(Icons.notifications_outlined, 'Notices', 4),
            _drawerItem(Icons.person_outline_rounded, 'My Profile', 5),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Divider(color: Colors.white12),
            ),
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
              leading: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                    color: const Color(0xFFE24B4A).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.logout_rounded,
                    color: Color(0xFFE24B4A), size: 18),
              ),
              title: const Text('Logout',
                  style: TextStyle(fontSize: 14,
                      color: Color(0xFFE24B4A), fontWeight: FontWeight.w500)),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                if (!mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                    context, '/', (route) => false);
              },
            ),
          ],
        )),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text('SmartGuard AI · Spring 2025',
              style: TextStyle(fontSize: 11,
                  color: Colors.white.withOpacity(0.2))),
        ),
      ]),
    );
  }

  Widget _drawerItem(IconData icon, String label, int index) {
    final selected = _selectedIndex == index;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: selected ? _accent.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon,
            color: selected ? _accent : Colors.white38, size: 18),
      ),
      title: Text(label,
          style: TextStyle(fontSize: 14,
              color: selected ? Colors.white : Colors.white54,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
      onTap: () {
        setState(() => _selectedIndex = index);
        Navigator.pop(context);
        if (index == 1) Navigator.push(context, _route(RollNumberSlipScreen(data: _studentData, studentName: widget.studentName)));
        else if (index == 2) Navigator.push(context, _route(const ExamScheduleScreen()));
        else if (index == 3) Navigator.push(context, _route(ChallanStatusScreen(data: _studentData)));
        else if (index == 4) Navigator.push(context, _route(const NoticesScreen()));
        else if (index == 5) Navigator.push(context, _route(MyProfileScreen(studentName: widget.studentName, data: _studentData)));
      },
    );
  }

  // ── Body ───────────────────────────────────────────────────────
  Widget _buildBody() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([

              _sectionLabel('Upcoming Exam'),
              const SizedBox(height: 10),
              _UpcomingExamCard(data: _studentData, accent: _accent),

              const SizedBox(height: 20),

              _sectionLabel('Quick Actions'),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _WideActionCard(
                  title: 'Roll Number Slip', subtitle: 'Download & view',
                  icon: Icons.qr_code_rounded, color: _accent,
                  onTap: () => Navigator.push(context, _route(
                      RollNumberSlipScreen(data: _studentData,
                          studentName: widget.studentName))),
                )),
                const SizedBox(width: 10),
                Expanded(child: _WideActionCard(
                  title: 'Exam Schedule', subtitle: 'View timetable',
                  icon: Icons.calendar_month_outlined,
                  color: const Color(0xFF185FA5),
                  onTap: () => Navigator.push(context,
                      _route(const ExamScheduleScreen())),
                )),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _WideActionCard(
                  title: 'Challan Status', subtitle: 'Fee payment',
                  icon: Icons.receipt_long_outlined,
                  color: const Color(0xFF0F6E56),
                  onTap: () => Navigator.push(context,
                      _route(ChallanStatusScreen(data: _studentData))),
                )),
                const SizedBox(width: 10),
                Expanded(child: _WideActionCard(
                  title: 'Notices', subtitle: 'Announcements',
                  icon: Icons.notifications_outlined,
                  color: const Color(0xFF854F0B),
                  onTap: () => Navigator.push(context,
                      _route(const NoticesScreen())),
                )),
              ]),

              const SizedBox(height: 20),

              // ── Real AI Risk Card ───────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionLabel('AI Risk Status'),
                  if (_aiError)
                    GestureDetector(
                      onTap: _loadStudentDataFromFirebase,
                      child: const Text('Retry →',
                          style: TextStyle(fontSize: 12,
                              color: Color(0xFFEF9F27),
                              fontWeight: FontWeight.w500)),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              _RiskStatusCard(
                loading:    _aiLoading,
                score:      _aiScore,
                level:      _aiLevel,
                assessment: _aiAssessment,
                reasons:    _aiReasons,
                recs:       _aiRecs,
                isError:    _aiError,
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionLabel('Recent Notices'),
                  GestureDetector(
                    onTap: () => Navigator.push(context,
                        _route(const NoticesScreen())),
                    child: const Text('View all →',
                        style: TextStyle(fontSize: 12,
                            color: _accent, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _noticeTile('Exam Schedule Released',
                  'Final term exams start May 20, 2025',
                  Icons.campaign_outlined, const Color(0xFF185FA5)),
              _noticeTile('Challan Submission Deadline',
                  'Submit challan before May 15, 2025',
                  Icons.warning_amber_outlined, const Color(0xFFBA7517)),
              _noticeTile('Hall Assignment Updated',
                  'Your seat is A-14 in Hall A',
                  Icons.location_on_outlined, const Color(0xFF0F6E56)),

              const SizedBox(height: 30),
            ]),
          ),
        ),
      ],
    );
  }

  // ── Header ─────────────────────────────────────────────────────
  Widget _buildHeader() {
    // Derive pill values from real AI data
    final riskColor = _aiLevel == 'HIGH'
        ? const Color(0xFFE24B4A)
        : _aiLevel == 'MEDIUM'
            ? const Color(0xFFEF9F27)
            : const Color(0xFF97C459);
    final riskBg = _aiLevel == 'HIGH'
        ? const Color(0xFF1a0808)
        : _aiLevel == 'MEDIUM'
            ? const Color(0xFF1a1208)
            : const Color(0xFF0a160a);

    return Container(
      color: _bg,
      padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 12,
          left: 20, right: 20, bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Builder(builder: (ctx) => GestureDetector(
            onTap: () => Scaffold.of(ctx).openDrawer(),
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                  color: _card, borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: Colors.white.withOpacity(0.06))),
              child: const Icon(Icons.menu_rounded,
                  color: Colors.white54, size: 19),
            ),
          )),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.push(context,
                _route(const NoticesScreen())),
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                  color: _card, borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: Colors.white.withOpacity(0.06))),
              child: Stack(alignment: Alignment.center, children: [
                const Icon(Icons.notifications_outlined,
                    color: Colors.white54, size: 19),
                Positioned(top: 8, right: 8,
                    child: Container(width: 7, height: 7,
                        decoration: const BoxDecoration(
                            color: Color(0xFFE24B4A),
                            shape: BoxShape.circle))),
              ]),
            ),
          ),
        ]),

        const SizedBox(height: 16),

        Text('Hello, ${widget.studentName.split(' ').first} 👋',
            style: TextStyle(fontSize: 13,
                color: Colors.white.withOpacity(0.4))),
        const SizedBox(height: 3),
        const Text('Student Dashboard',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700,
                color: Colors.white, letterSpacing: -0.3)),

        const SizedBox(height: 16),

        Row(children: [
          // Risk pill — real AI value
          Expanded(child: _pill(
            _aiLoading ? '...' : _aiLevel,
            'Risk', riskColor, riskBg,
          )),
          const SizedBox(width: 8),
          Expanded(child: _pill(
            '${_studentData['attendancePercent']}%',
            'Attend', const Color(0xFF378ADD), const Color(0xFF081626),
          )),
          const SizedBox(width: 8),
          Expanded(child: _pill(
            _studentData['challanStatus'],
            'Fee', const Color(0xFF97C459), const Color(0xFF0a160a),
          )),
          const SizedBox(width: 8),
          Expanded(child: _pill(
            'Sem ${_studentData['semester']}',
            'Semester', const Color(0xFFEF9F27), const Color(0xFF1a1208),
          )),
        ]),
      ]),
    );
  }

  // ── Bottom nav ─────────────────────────────────────────────────
  Widget _buildBottomNav() {
    final items = [
      _NavItem(Icons.home_outlined,          Icons.home_rounded,          'Home'),
      _NavItem(Icons.qr_code_outlined,       Icons.qr_code_rounded,       'Slip'),
      _NavItem(Icons.calendar_today_outlined, Icons.calendar_today_rounded, 'Schedule'),
      _NavItem(Icons.person_outline_rounded,  Icons.person_rounded,        'Profile'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: _card,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 4, top: 8),
      child: Row(
        children: List.generate(items.length, (i) {
          final sel = _selectedIndex == i;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedIndex = i);
                if (i == 1) Navigator.push(context, _route(RollNumberSlipScreen(data: _studentData, studentName: widget.studentName)));
                else if (i == 2) Navigator.push(context, _route(const ExamScheduleScreen()));
                else if (i == 3) Navigator.push(context, _route(MyProfileScreen(studentName: widget.studentName, data: _studentData)));
              },
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(sel ? items[i].activeIcon : items[i].icon,
                    color: sel ? _accent : Colors.white30, size: 21),
                const SizedBox(height: 3),
                Text(items[i].label,
                    style: TextStyle(fontSize: 10,
                        color: sel ? _accent : Colors.white30,
                        fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
              ]),
            ),
          );
        }),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────
  String _initials(String name) {
    final p = name.trim().split(' ');
    return p.length >= 2
        ? '${p[0][0]}${p[1][0]}'.toUpperCase()
        : name.substring(0, 2).toUpperCase();
  }

  Widget _pill(String value, String label, Color textColor, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        decoration: BoxDecoration(
            color: bgColor, borderRadius: BorderRadius.circular(10)),
        child: Column(children: [
          Text(value,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                  color: textColor),
              textAlign: TextAlign.center),
          const SizedBox(height: 1),
          Text(label,
              style: TextStyle(fontSize: 9, color: textColor.withOpacity(0.7)),
              textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
          color: Colors.white, letterSpacing: -0.2));

  Widget _noticeTile(String title, String subtitle,
      IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _card, borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(children: [
        Container(width: 34, height: 34,
            decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, color: color, size: 16)),
        const SizedBox(width: 10),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 13,
              fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(fontSize: 11,
              color: Colors.white.withOpacity(0.4))),
        ])),
      ]),
    );
  }

  PageRouteBuilder _route(Widget page) => PageRouteBuilder(
        pageBuilder: (_, a, __) => page,
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      );
}

// ── Nav item ───────────────────────────────────────────────────────
class _NavItem {
  final IconData icon, activeIcon;
  final String label;
  _NavItem(this.icon, this.activeIcon, this.label);
}

// ══════════════════════════════════════════════════════════════════
// Wide action card
// ══════════════════════════════════════════════════════════════════
class _WideActionCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _WideActionCard({
    required this.title,  required this.subtitle,
    required this.icon,   required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFF161B27),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.18)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(children: [
          Container(width: 38, height: 38,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, size: 18, color: color)),
          const SizedBox(width: 10),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(fontSize: 13,
                  fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 10,
                  color: Colors.white.withOpacity(0.4))),
            ],
          )),
          Icon(Icons.chevron_right_rounded, size: 16,
              color: color.withOpacity(0.4)),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// Upcoming exam card
// ══════════════════════════════════════════════════════════════════
class _UpcomingExamCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final Color accent;
  const _UpcomingExamCard({required this.data, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
                color: accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20)),
            child: Text('UPCOMING', style: TextStyle(fontSize: 9,
                fontWeight: FontWeight.w700, color: accent, letterSpacing: 0.5)),
          ),
          const Spacer(),
          Icon(Icons.school_outlined, color: accent, size: 16),
        ]),
        const SizedBox(height: 8),
        Text(data['upcomingExam'],
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                color: Colors.white)),
        const SizedBox(height: 10),
        Row(children: [
          _info(Icons.calendar_today_outlined, data['examDate']),
          const SizedBox(width: 14),
          _info(Icons.location_on_outlined, data['examHall']),
          const SizedBox(width: 14),
          _info(Icons.chair_outlined, 'Seat ${data['seatNo']}'),
        ]),
      ]),
    );
  }

  Widget _info(IconData icon, String text) => Row(children: [
    Icon(icon, size: 11, color: Colors.white38),
    const SizedBox(width: 3),
    Text(text, style: TextStyle(fontSize: 11,
        color: Colors.white.withOpacity(0.5))),
  ]);
}

// ══════════════════════════════════════════════════════════════════
// Real AI Risk Status Card — shows Flask data
// ══════════════════════════════════════════════════════════════════
class _RiskStatusCard extends StatelessWidget {
  final bool   loading;
  final int    score;
  final String level;
  final String assessment;
  final List   reasons;
  final List   recs;
  final bool   isError;

  const _RiskStatusCard({
    required this.loading,
    required this.score,
    required this.level,
    required this.assessment,
    required this.reasons,
    required this.recs,
    required this.isError,
  });

  Color get _color => level == 'HIGH'
      ? const Color(0xFFE24B4A)
      : level == 'MEDIUM'
          ? const Color(0xFFEF9F27)
          : const Color(0xFF3B6D11);

  Color get _bg => level == 'HIGH'
      ? const Color(0xFF1a0808)
      : level == 'MEDIUM'
          ? const Color(0xFF1a1208)
          : const Color(0xFF0a160a);

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: const Color(0xFF161B27),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.06))),
        child: const Row(children: [
          SizedBox(width: 20, height: 20,
              child: CircularProgressIndicator(
                  color: Color(0xFF6B46C1), strokeWidth: 2)),
          SizedBox(width: 12),
          Text('Loading AI risk score from Flask...',
              style: TextStyle(fontSize: 13, color: Colors.white38)),
        ]),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _color.withOpacity(0.2)),
      ),
      child: Column(children: [
        // ── Main row ────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(width: 44, height: 44,
                decoration: BoxDecoration(
                    color: _color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.psychology_rounded, color: _color, size: 22)),
            const SizedBox(width: 12),
            Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('AI Risk Score', style: TextStyle(fontSize: 12,
                    fontWeight: FontWeight.w600, color: _color)),
                const Spacer(),
                // Live badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: isError
                          ? Colors.white.withOpacity(0.05)
                          : const Color(0xFF22C55E).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 5, height: 5,
                        decoration: BoxDecoration(
                            color: isError
                                ? Colors.white30
                                : const Color(0xFF22C55E),
                            shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    Text(isError ? 'Offline' : 'Live AI',
                        style: TextStyle(fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: isError
                                ? Colors.white30
                                : const Color(0xFF22C55E))),
                  ]),
                ),
                const SizedBox(width: 8),
                Text('$score/100', style: TextStyle(fontSize: 13,
                    fontWeight: FontWeight.w700, color: _color)),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: score / 100,
                  backgroundColor: _color.withOpacity(0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(_color),
                  minHeight: 5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                assessment.isNotEmpty
                    ? assessment
                    : level == 'LOW'
                        ? 'You are cleared for the exam. No risk factors detected.'
                        : 'Risk factors detected. Contact admin.',
                style: TextStyle(fontSize: 11,
                    color: _color.withOpacity(0.7), height: 1.4),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ])),
          ]),
        ),

        // ── Risk reasons (if any) ────────────────────────────────
        if (reasons.isNotEmpty) ...[
          Divider(color: _color.withOpacity(0.1), height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Row(children: [
              Icon(Icons.warning_amber_rounded, size: 13, color: _color),
              const SizedBox(width: 6),
              Text('Risk Factors', style: TextStyle(fontSize: 11,
                  fontWeight: FontWeight.w600, color: _color)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
            child: Column(
              children: reasons.map<Widget>((r) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(padding: const EdgeInsets.only(top: 5),
                      child: CircleAvatar(radius: 3,
                          backgroundColor: _color.withOpacity(0.5))),
                  const SizedBox(width: 8),
                  Expanded(child: Text(r.toString(),
                      style: TextStyle(fontSize: 12,
                          color: Colors.white.withOpacity(0.6), height: 1.4))),
                ]),
              )).toList(),
            ),
          ),
        ],
      ]),
    );
  }
}