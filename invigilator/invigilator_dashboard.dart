// ignore_for_file: deprecated_member_use
// lib/screens/dashboards/invigilator/invigilator_dashboard.dart

import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/dashboards/admin/announcement_screen.dart';
import 'package:flutter_application_2/screens/invigilator/assigned_exams.dart';
import 'package:flutter_application_2/screens/invigilator/hall_status_screen.dart';
import 'package:flutter_application_2/screens/invigilator/report_activity_screen.dart';
import 'package:flutter_application_2/screens/invigilator/scan_qr_screen.dart';

import 'package:flutter_application_2/services/examguard_service.dart';

class InvigilatorDashboard extends StatefulWidget {
  final String invigilatorName;
  final String invigilatorId;

  const InvigilatorDashboard({
    super.key,
    required this.invigilatorName,
    required this.invigilatorId,
  });

  @override
  State<InvigilatorDashboard> createState() => _InvigilatorDashboardState();
}

class _InvigilatorDashboardState extends State<InvigilatorDashboard> {
  // ── AI state (optional — Flask may be offline) ─────────────────
  bool   _aiLoading       = true;
  bool   _flaskOnline     = false;
  int    _highRiskCount   = 0;
  int    _unpaidCount     = 0;
  int    _totalStudents   = 0;
  List<dynamic> _highRiskStudents = [];

  static const Color _blue   = Color(0xFF185FA5);
  static const Color _red    = Color(0xFFE24B4A);
  static const Color _green  = Color(0xFF0F6E56);
  static const Color _orange = Color(0xFFEF9F27);
  static const Color _purple = Color(0xFF6B46C1);
  static const Color _teal   = Color(0xFF0D9488);
  static const Color _bg     = Color(0xFF0D1117);
  static const Color _card   = Color(0xFF161B27);

  @override
  void initState() {
    super.initState();
    _loadAI();
  }

  // ── Try Flask — never block the UI if it fails ─────────────────
  Future<void> _loadAI() async {
    setState(() => _aiLoading = true);
    try {
      final summary      = await ExamGuardService.getDashboardSummary()
          .timeout(const Duration(seconds: 5));
      final highRiskList = await ExamGuardService.getHighRiskStudents()
          .timeout(const Duration(seconds: 5));
      setState(() {
        _highRiskCount    = summary['high_risk']      ?? 0;
        _unpaidCount      = summary['unpaid_challan'] ?? 0;
        _totalStudents    = summary['total_students'] ?? 0;
        _highRiskStudents = highRiskList;
        _flaskOnline      = true;
      });
    } catch (_) {
      // Flask offline — just show zeros, don't block anything
      setState(() => _flaskOnline = false);
    } finally {
      if (mounted) setState(() => _aiLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadAI,
          color: _blue,
          backgroundColor: _card,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildStatCards()),
              SliverToBoxAdapter(child: _buildActionsSection()),
              SliverToBoxAdapter(child: _buildAISection()),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────
  Widget _buildHeader() {
    final initials = widget.invigilatorName
        .split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_green, _green.withOpacity(0.6)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(child: Text(initials,
              style: const TextStyle(fontSize: 15,
                  fontWeight: FontWeight.w700, color: Colors.white))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.invigilatorName,
              style: const TextStyle(fontSize: 16,
                  fontWeight: FontWeight.w700, color: Colors.white)),
          Row(children: [
            Container(width: 6, height: 6,
                decoration: BoxDecoration(
                    color: _flaskOnline
                        ? const Color(0xFF22C55E)
                        : Colors.white30,
                    shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Text(_flaskOnline ? 'ExamGuard AI · Active' : 'AI Offline · Basic Mode',
                style: TextStyle(fontSize: 11,
                    color: Colors.white.withOpacity(0.4))),
          ]),
        ])),
        IconButton(
          onPressed: _loadAI,
          icon: Icon(Icons.refresh_rounded,
              color: Colors.white.withOpacity(0.3), size: 20),
        ),
      ]),
    );
  }

  // ── Stat cards — show zeros when Flask offline ─────────────────
  Widget _buildStatCards() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(children: [
        Expanded(child: _StatCard(
            label: 'Students',
            value: _aiLoading ? '—' : '$_totalStudents',
            icon: Icons.people_outline_rounded,
            color: _blue)),
        const SizedBox(width: 10),
        Expanded(child: _StatCard(
            label: 'High Risk',
            value: _aiLoading ? '—' : '$_highRiskCount',
            icon: Icons.warning_amber_rounded,
            color: _red)),
        const SizedBox(width: 10),
        Expanded(child: _StatCard(
            label: 'Unpaid Fee',
            value: _aiLoading ? '—' : '$_unpaidCount',
            icon: Icons.receipt_long_outlined,
            color: _orange)),
      ]),
    );
  }

  // ── Action tiles ───────────────────────────────────────────────
  Widget _buildActionsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Quick Actions',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                color: Colors.white)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _HorizontalActionCard(
            title: 'Assigned Exams', subtitle: 'View schedule',
            icon: Icons.assignment_outlined, color: _blue,
            onTap: () => _push(const AssignedExamsScreen()),
          )),
          const SizedBox(width: 12),
          Expanded(child: _HorizontalActionCard(
            title: 'Scan Student QR', subtitle: 'Verify entry',
            icon: Icons.qr_code_scanner_rounded, color: _green,
            onTap: () => _push(const ScanQRScreen()),
          )),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _SmallActionCard(
            title: 'Report', icon: Icons.edit_note_rounded, color: _orange,
            onTap: () => _push(const ReportActivityScreen()),
          )),
          const SizedBox(width: 10),
          Expanded(child: _SmallActionCard(
            title: 'Hall', icon: Icons.meeting_room_outlined, color: _purple,
            onTap: () => _push(const HallStatusScreen()),
          )),
          const SizedBox(width: 10),
          Expanded(child: _SmallActionCard(
            title: 'Announce', icon: Icons.campaign_outlined, color: _teal,
            onTap: () => _push(AnnouncementsScreen(
              invigilatorName: widget.invigilatorName,
              invigilatorId:   widget.invigilatorId,
            )),
          )),
        ]),
      ]),
    );
  }

  // ── AI section — graceful offline state ───────────────────────
  Widget _buildAISection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('High Risk Students',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const Spacer(),
          if (_flaskOnline)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: _red.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20)),
              child: Text('$_highRiskCount flagged',
                  style: const TextStyle(fontSize: 11,
                      color: _red, fontWeight: FontWeight.w600)),
            ),
        ]),
        const SizedBox(height: 4),
        Text('Monitor these students closely during exams',
            style: TextStyle(fontSize: 12,
                color: Colors.white.withOpacity(0.35))),
        const SizedBox(height: 14),

        // ── Flask offline banner ───────────────────────────────
        if (!_flaskOnline && !_aiLoading)
          _OfflineBanner(onRetry: _loadAI)

        // ── Loading ────────────────────────────────────────────
        else if (_aiLoading)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: _card, borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF1E2533))),
            child: const Row(children: [
              SizedBox(width: 18, height: 18,
                  child: CircularProgressIndicator(
                      color: Color(0xFF185FA5), strokeWidth: 2)),
              SizedBox(width: 12),
              Text('Loading AI risk data...',
                  style: TextStyle(fontSize: 13, color: Colors.white38)),
            ]),
          )

        // ── No high risk ───────────────────────────────────────
        else if (_highRiskStudents.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: _card, borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF1E2533))),
            child: Column(children: [
              Icon(Icons.check_circle_outline_rounded, size: 36,
                  color: _green.withOpacity(0.6)),
              const SizedBox(height: 8),
              const Text('No high risk students',
                  style: TextStyle(fontSize: 14,
                      fontWeight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 4),
              Text('All students are within acceptable risk levels',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12,
                      color: Colors.white.withOpacity(0.35))),
            ]),
          )

        // ── Student cards ──────────────────────────────────────
        else
          ..._highRiskStudents.map((s) => _HighRiskCard(student: s)),
      ]),
    );
  }

  void _push(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

// ── Offline banner ─────────────────────────────────────────────────
class _OfflineBanner extends StatelessWidget {
  final VoidCallback onRetry;
  const _OfflineBanner({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEF9F27).withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: const Color(0xFFEF9F27).withOpacity(0.2)),
      ),
      child: Row(children: [
        const Icon(Icons.wifi_off_rounded,
            color: Color(0xFFEF9F27), size: 18),
        const SizedBox(width: 10),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Flask AI server is offline',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                  color: Color(0xFFEF9F27))),
          const SizedBox(height: 2),
          Text('Run python app.py on your PC.\n'
              'All other features still work normally.',
              style: TextStyle(fontSize: 11,
                  color: Colors.white.withOpacity(0.45), height: 1.4)),
        ])),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: onRetry,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
                color: const Color(0xFFEF9F27).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8)),
            child: const Text('Retry',
                style: TextStyle(fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFEF9F27))),
          ),
        ),
      ]),
    );
  }
}

// ── Stat card ──────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value,
      required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF161B27),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E2533)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 20,
            fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 10,
            color: Colors.white.withOpacity(0.4),
            fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

// ── Horizontal action card ─────────────────────────────────────────
class _HorizontalActionCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _HorizontalActionCard({required this.title, required this.subtitle,
      required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 86,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(width: 40, height: 40,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 20, color: color)),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(fontSize: 13,
                  fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 10,
                  color: Colors.white.withOpacity(0.4))),
            ],
          )),
          Icon(Icons.arrow_forward_ios_rounded, size: 11,
              color: color.withOpacity(0.5)),
        ]),
      ),
    );
  }
}

// ── Small action card ──────────────────────────────────────────────
class _SmallActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SmallActionCard({required this.title, required this.icon,
      required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 78,
        decoration: BoxDecoration(
          color: const Color(0xFF161B27),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 11,
              fontWeight: FontWeight.w600, color: Colors.white)),
        ]),
      ),
    );
  }
}

// ── High risk student card ─────────────────────────────────────────
class _HighRiskCard extends StatelessWidget {
  final dynamic student;
  const _HighRiskCard({required this.student});

  @override
  Widget build(BuildContext context) {
    final String name    = student['name']            ?? 'Unknown';
    final String rollNo  = student['roll_no']         ?? '';
    final String dept    = student['department']      ?? '';
    final int    score   = student['risk_score']      ?? 0;
    final List   reasons = student['risk_reasons']    ?? [];
    final List   recs    = student['recommendations'] ?? [];
    final String initials = name.split(' ')
        .map((w) => w.isNotEmpty ? w[0] : '').take(2).join();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF161B27),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFFE24B4A).withOpacity(0.2)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          leading: CircleAvatar(radius: 20,
              backgroundColor: const Color(0xFFE24B4A).withOpacity(0.15),
              child: Text(initials, style: const TextStyle(fontSize: 12,
                  fontWeight: FontWeight.w700, color: Color(0xFFE24B4A)))),
          title: Text(name, style: const TextStyle(fontSize: 14,
              fontWeight: FontWeight.w600, color: Colors.white)),
          subtitle: Text('$rollNo · $dept', style: TextStyle(
              fontSize: 11, color: Colors.white.withOpacity(0.4))),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  color: const Color(0xFFE24B4A).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8)),
              child: Text('$score', style: const TextStyle(fontSize: 13,
                  fontWeight: FontWeight.w700, color: Color(0xFFE24B4A))),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more_rounded,
                color: Colors.white.withOpacity(0.3), size: 20),
          ]),
          children: [
            if (reasons.isNotEmpty) ...[
              _label('⚠️  Why flagged'), const SizedBox(height: 6),
              ...reasons.map((r) => _bullet(r.toString(),
                  color: const Color(0xFFE24B4A))),
              const SizedBox(height: 10),
            ],
            if (recs.isNotEmpty) ...[
              _label('📋  Actions'), const SizedBox(height: 6),
              ...recs.map((r) => _bullet(r.toString(),
                  color: const Color(0xFFEF9F27))),
            ],
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Text(t, style: TextStyle(fontSize: 11,
      fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.5)));

  Widget _bullet(String text, {required Color color}) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 5),
          child: CircleAvatar(radius: 3, backgroundColor: color)),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: TextStyle(fontSize: 12,
          color: Colors.white.withOpacity(0.7), height: 1.5))),
    ]),
  );
}