// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_application_2/models/student_model.dart';
import 'package:flutter_application_2/screens/dashboards/admin/announcement_screen.dart';
import 'package:flutter_application_2/screens/dashboards/admin/risk_monitoring_screen.dart';
import 'package:flutter_application_2/screens/dashboards/admin/student_detail_screen.dart';
import 'package:flutter_application_2/screens/dashboards/assign_invigilator_screen.dart';
import 'package:flutter_application_2/screens/dashboards/monitor_exams.dart';
import 'package:flutter_application_2/screens/dashboards/view_reports_screen.dart';

import 'package:flutter_application_2/services/data_services.dart';
import 'package:flutter_application_2/utils/risk_utilis.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Map<String, int> _summary = {};
  List<Student> _topRisk    = [];
  bool _loading             = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final summary = await DataService.getRiskSummary();
    final high    = await DataService.getHighRiskStudents();
    setState(() {
      _summary = summary;
      _topRisk = high.take(3).toList();
      _loading = false;
    });
  }

  // ── colours ────────────────────────────────────────────────────
  static const Color _dark   = Color(0xFF0D1117);
  static const Color _blue   = Color(0xFF185FA5);
  static const Color _green  = Color(0xFF0F6E56);
  static const Color _amber  = Color(0xFF854F0B);
  static const Color _red    = Color(0xFFA32D2D);
  static const Color _teal   = Color(0xFF0D9488);
  static const Color _orange = Color(0xFFEF9F27);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _blue))
          : CustomScrollView(
              slivers: [
                // ── Dark header ───────────────────────────────────
                SliverToBoxAdapter(child: _buildHeader()),

                // ── Body ─────────────────────────────────────────
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([

                      // ── Quick Actions ─────────────────────────
                      _sectionLabel('Quick Actions'),
                      const SizedBox(height: 14),

                      // Row 1 — two wide horizontal cards
                      Row(children: [
                        Expanded(child: _WideCard(
                          title: 'Assign Invigilator',
                          subtitle: 'Manage hall staff',
                          icon: Icons.person_add_outlined,
                          color: _blue,
                          onTap: () => _push(const AssignInvigilatorScreen()),
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _WideCard(
                          title: 'Monitor Exams',
                          subtitle: 'Live hall status',
                          icon: Icons.visibility_outlined,
                          color: _green,
                          onTap: () => _push(const MonitorExamsScreen()),
                        )),
                      ]),

                      const SizedBox(height: 12),

                      // Row 2 — three small cards
                      Row(children: [
                        Expanded(child: _SmallCard(
                          title: 'Reports',
                          icon: Icons.article_outlined,
                          color: _amber,
                          onTap: () => _push(const ViewReportsScreen()),
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _SmallCard(
                          title: 'Risk AI',
                          icon: Icons.psychology_rounded,
                          color: _red,
                          onTap: () => _push(const RiskMonitoringScreen()),
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _SmallCard(
                          title: 'Announce',
                          icon: Icons.campaign_outlined,
                          color: _teal,
                          onTap: () => _push(const AnnouncementsScreen(
                            invigilatorName: 'Admin',
                            invigilatorId:   'admin',
                          )),
                        )),
                      ]),

                      const SizedBox(height: 24),

                      // ── AI Risk Banner ────────────────────────
                      GestureDetector(
                        onTap: () => _push(const RiskMonitoringScreen()),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _dark,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(children: [
                            Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE24B4A).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.psychology_rounded,
                                  color: Color(0xFFE24B4A), size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('AI Risk Alert',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white, fontSize: 14)),
                                const SizedBox(height: 3),
                                Text(
                                  '${_summary['HIGH'] ?? 0} high-risk students · '
                                  '${_summary['UNPAID'] ?? 0} challans pending',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withOpacity(0.55)),
                                ),
                              ],
                            )),
                            const Icon(Icons.arrow_forward_ios_rounded,
                                color: Colors.white38, size: 14),
                          ]),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Top Risk Students ─────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _sectionLabel('Top Risk Students'),
                          GestureDetector(
                            onTap: () => _push(const RiskMonitoringScreen()),
                            child: const Text('View all →',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: _blue,
                                    fontWeight: FontWeight.w500)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._topRisk.map((s) => _RiskStudentTile(student: s)),

                      const SizedBox(height: 24),

                      // ── Recent Activity ───────────────────────
                      _sectionLabel('Recent Activity'),
                      const SizedBox(height: 12),
                      _activityTile('Student Verified',
                          'Room 3 · Hall A · 10:30 AM',
                          Icons.verified_outlined,
                          const Color(0xFF3B6D11), const Color(0xFFEAF3DE)),
                      _activityTile('Cheating Report Submitted',
                          'Room 5 · Hall B · 10:20 AM',
                          Icons.report_outlined,
                          const Color(0xFFA32D2D), const Color(0xFFFCEBEB)),
                      _activityTile('Invigilator Assigned',
                          'Room 2 · Hall C · 09:50 AM',
                          Icons.person_outlined,
                          _blue, const Color(0xFFE6F1FB)),

                      const SizedBox(height: 36),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }

  // ── Dark header ────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      color: _dark,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 20, right: 20, bottom: 24,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Exam Controller',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.5),
                      letterSpacing: 0.8)),
              const SizedBox(height: 4),
              const Text('Admin Dashboard',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ]),
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                  color: _blue, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.admin_panel_settings_rounded,
                  color: Colors.white, size: 22),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(children: [
          _darkStatCard('${_summary['TOTAL'] ?? 25}', 'Students',
              Icons.people_outline_rounded, const Color(0xFF378ADD)),
          const SizedBox(width: 10),
          _darkStatCard('5', 'Active Exams',
              Icons.school_outlined, const Color(0xFF97C459)),
          const SizedBox(width: 10),
          _darkStatCard('${_summary['HIGH'] ?? 0}', 'Risk Alerts',
              Icons.warning_amber_rounded, const Color(0xFFE24B4A)),
          const SizedBox(width: 10),
          _darkStatCard('${_summary['UNPAID'] ?? 0}', 'Unpaid',
              Icons.receipt_long_outlined, _orange),
        ]),
      ]),
    );
  }

  Widget _darkStatCard(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w700, color: color)),
          Text(label, style: TextStyle(fontSize: 9, color: color.withOpacity(0.7)),
              textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A)));

  Widget _activityTile(String title, String subtitle,
      IconData icon, Color fg, Color bg) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E8E8), width: 0.5),
      ),
      child: Row(children: [
        Container(width: 38, height: 38,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: fg, size: 18)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1A1A1A))),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
        ]),
      ]),
    );
  }

  void _push(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

// ══════════════════════════════════════════════════════════════════
// Wide horizontal action card (2-col row)
// ══════════════════════════════════════════════════════════════════
class _WideCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _WideCard({
    required this.title,    required this.subtitle,
    required this.icon,     required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 88,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.15)),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.06),
                blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A))),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(
                  fontSize: 10, color: Color(0xFF888888))),
            ],
          )),
          Icon(Icons.arrow_forward_ios_rounded,
              size: 11, color: color.withOpacity(0.4)),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// Small square action card (3-col row)
// ══════════════════════════════════════════════════════════════════
class _SmallCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SmallCard({
    required this.title, required this.icon,
    required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.15)),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.06),
                blurRadius: 10, offset: const Offset(0, 3)),
          ],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 7),
          Text(title, style: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A1A))),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// Risk student tile (unchanged logic, same as before)
// ══════════════════════════════════════════════════════════════════
class _RiskStudentTile extends StatelessWidget {
  final Student student;
  const _RiskStudentTile({required this.student});

  @override
  Widget build(BuildContext context) {
    final s      = student;
    final rColor = RiskUtils.color(s.riskLevel);
    final rBg    = RiskUtils.bgColor(s.riskLevel);

    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => StudentDetailScreen(student: s))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8E8E8), width: 0.5),
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: RiskUtils.avatarBg(s.department),
            child: Text(s.initials,
                style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600,
                    color: RiskUtils.avatarFg(s.department))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.name, style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A))),
              const SizedBox(height: 2),
              Text('${s.rollNo} · ${RiskUtils.deptShort(s.department)}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: s.riskScore / 100,
                    backgroundColor: const Color(0xFFEBEBEB),
                    valueColor: AlwaysStoppedAnimation<Color>(rColor),
                    minHeight: 4,
                  ),
                )),
                const SizedBox(width: 8),
                Text('${s.riskScore}', style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700, color: rColor)),
              ]),
            ],
          )),
          const SizedBox(width: 10),
          Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: rBg, borderRadius: BorderRadius.circular(20)),
              child: Text(s.riskLevel, style: TextStyle(
                  fontSize: 9, fontWeight: FontWeight.w600, color: rColor)),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: s.challanSubmitted
                    ? const Color(0xFFEAF3DE)
                    : const Color(0xFFFCEBEB),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                s.challanSubmitted ? 'Paid' : 'Unpaid',
                style: TextStyle(
                  fontSize: 9, fontWeight: FontWeight.w500,
                  color: s.challanSubmitted
                      ? const Color(0xFF3B6D11)
                      : const Color(0xFFA32D2D),
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}