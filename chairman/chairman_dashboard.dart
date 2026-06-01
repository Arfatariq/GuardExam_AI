// ignore_for_file: deprecated_member_use
// lib/screens/dashboards/chairperson/chairperson_dashboard.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/services/examguard_service.dart';

class ChairpersonDashboard extends StatefulWidget {
  final String chairpersonName;
  const ChairpersonDashboard({super.key, required this.chairpersonName});

  @override
  State<ChairpersonDashboard> createState() => _ChairpersonDashboardState();
}

class _ChairpersonDashboardState extends State<ChairpersonDashboard> {
  // ── AI stats (Flask) ───────────────────────────────────────────
  bool _aiLoading    = true;
  bool _flaskOnline  = false;
  int  _totalStudents = 0;
  int  _highRisk      = 0;
  int  _mediumRisk    = 0;
  int  _unpaid        = 0;
  int  _totalIncidents = 0;

  // ── Constants ──────────────────────────────────────────────────
  static const _bg     = Color(0xFF0D1117);
  static const _card   = Color(0xFF161B27);
  static const _border = Color(0xFF1E2533);
  static const _amber  = Color(0xFF854F0B);
  static const _blue   = Color(0xFF185FA5);
  static const _green  = Color(0xFF0F6E56);
  static const _red    = Color(0xFFE24B4A);
  static const _orange = Color(0xFFEF9F27);

  @override
  void initState() {
    super.initState();
    _loadAI();
  }

  Future<void> _loadAI() async {
    setState(() => _aiLoading = true);
    try {
      final summary = await ExamGuardService.getDashboardSummary()
          .timeout(const Duration(seconds: 5));
      setState(() {
        _totalStudents  = summary['total_students']  ?? 0;
        _highRisk       = summary['high_risk']        ?? 0;
        _mediumRisk     = summary['medium_risk']      ?? 0;
        _unpaid         = summary['unpaid_challan']   ?? 0;
        _totalIncidents = summary['total_incidents']  ?? 0;
        _flaskOnline    = true;
      });
    } catch (_) {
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
          color: _amber,
          backgroundColor: _card,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildStatCards()),
              SliverToBoxAdapter(child: _buildAIRiskSection()),
              SliverToBoxAdapter(child: _buildRecentReports()),
              SliverToBoxAdapter(child: _buildRecentAnnouncements()),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────
  Widget _buildHeader() {
    final initials = widget.chairpersonName
        .split(' ').map((w) => w.isNotEmpty ? w[0] : '')
        .take(2).join().toUpperCase();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_amber, _amber.withOpacity(0.6)],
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
          Text(widget.chairpersonName,
              style: const TextStyle(fontSize: 16,
                  fontWeight: FontWeight.w700, color: Colors.white)),
          Row(children: [
            Container(width: 6, height: 6,
                decoration: BoxDecoration(
                    color: _flaskOnline
                        ? const Color(0xFF22C55E) : Colors.white30,
                    shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Text(_flaskOnline
                ? 'Chairperson · AI Active'
                : 'Chairperson · AI Offline',
                style: TextStyle(fontSize: 11,
                    color: Colors.white.withOpacity(0.4))),
          ]),
        ])),
        // Logout button
        IconButton(
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (!mounted) return;
            Navigator.pushNamedAndRemoveUntil(
                context, '/', (route) => false);
          },
          icon: Icon(Icons.logout_rounded,
              color: Colors.white.withOpacity(0.3), size: 20),
        ),
      ]),
    );
  }

  // ── Stat cards ─────────────────────────────────────────────────
  Widget _buildStatCards() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(children: [
        // Row 1
        Row(children: [
          Expanded(child: _StatCard(
              label: 'Total Students',
              value: _aiLoading ? '—' : '$_totalStudents',
              icon: Icons.people_outline_rounded,
              color: _blue)),
          const SizedBox(width: 10),
          Expanded(child: _StatCard(
              label: 'High Risk',
              value: _aiLoading ? '—' : '$_highRisk',
              icon: Icons.warning_amber_rounded,
              color: _red)),
        ]),
        const SizedBox(height: 10),
        // Row 2
        Row(children: [
          Expanded(child: _StatCard(
              label: 'Unpaid Challan',
              value: _aiLoading ? '—' : '$_unpaid',
              icon: Icons.receipt_long_outlined,
              color: _orange)),
          const SizedBox(width: 10),
          Expanded(child: _StatCard(
              label: 'Total Incidents',
              value: _aiLoading ? '—' : '$_totalIncidents',
              icon: Icons.report_outlined,
              color: _amber)),
        ]),
      ]),
    );
  }

  // ── AI Risk overview ───────────────────────────────────────────
  Widget _buildAIRiskSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionLabel('AI Risk Overview'),
        const SizedBox(height: 12),

        if (!_flaskOnline && !_aiLoading)
          _OfflineBanner(onRetry: _loadAI)
        else if (_aiLoading)
          _loadingCard()
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border)),
            child: Column(children: [
              // Risk distribution bar
              Row(children: [
                Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Risk Distribution',
                      style: TextStyle(fontSize: 12,
                          color: Colors.white.withOpacity(0.5))),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Row(children: [
                      if (_highRisk > 0)
                        Flexible(flex: _highRisk,
                            child: Container(height: 8, color: _red)),
                      if (_mediumRisk > 0)
                        Flexible(flex: _mediumRisk,
                            child: Container(height: 8, color: _orange)),
                      Flexible(
                          flex: (_totalStudents - _highRisk - _mediumRisk)
                              .clamp(1, 999),
                          child: Container(height: 8, color: _green)),
                    ]),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    _legendDot(_red,    'High $_highRisk'),
                    const SizedBox(width: 12),
                    _legendDot(_orange, 'Medium $_mediumRisk'),
                    const SizedBox(width: 12),
                    _legendDot(_green,
                        'Low ${_totalStudents - _highRisk - _mediumRisk}'),
                  ]),
                ])),
              ]),
              const SizedBox(height: 14),
              // AI alert banner
              if (_highRisk > 0)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: _red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: _red.withOpacity(0.2))),
                  child: Row(children: [
                    const Icon(Icons.psychology_rounded,
                        color: Color(0xFFE24B4A), size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(
                      '$_highRisk students flagged HIGH risk · '
                      '$_unpaid challan payments pending.',
                      style: TextStyle(fontSize: 12,
                          color: Colors.white.withOpacity(0.6),
                          height: 1.4),
                    )),
                  ]),
                ),
            ]),
          ),
      ]),
    );
  }

  // ── Recent reports from Firebase ───────────────────────────────
  Widget _buildRecentReports() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionLabel('Recent Incident Reports'),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('incident_reports')
              .limit(5)
              .snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return _loadingCard();
            }
            final docs = snap.data?.docs ?? [];
            // Sort in Dart to avoid index requirement
            docs.sort((a, b) {
              final at = (a.data() as Map)['createdAt'] as Timestamp?;
              final bt = (b.data() as Map)['createdAt'] as Timestamp?;
              if (at == null || bt == null) return 0;
              return bt.compareTo(at);
            });
            if (docs.isEmpty) {
              return _emptyCard('No incident reports yet');
            }
            return Column(
              children: docs.map((d) {
                final data     = d.data() as Map<String, dynamic>;
                final severity = data['severity'] ?? 'LOW';
                final color    = severity == 'HIGH'
                    ? _red : severity == 'MEDIUM' ? _orange : _green;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: color.withOpacity(0.2))),
                  child: Row(children: [
                    Container(width: 3, height: 40,
                        decoration: BoxDecoration(color: color,
                            borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 10),
                    Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(data['studentName'] ?? '',
                          style: const TextStyle(fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                      Text('${data['rollNo'] ?? ''} · '
                          '${(data['type'] ?? '').toString().replaceAll('_', ' ')}',
                          style: TextStyle(fontSize: 11,
                              color: Colors.white.withOpacity(0.4))),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(severity,
                          style: TextStyle(fontSize: 9,
                              fontWeight: FontWeight.w700, color: color)),
                    ),
                  ]),
                );
              }).toList(),
            );
          },
        ),
      ]),
    );
  }

  // ── Recent announcements ───────────────────────────────────────
  Widget _buildRecentAnnouncements() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionLabel('Recent Announcements'),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('announcements')
              .limit(4)
              .snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return _loadingCard();
            }
            final docs = snap.data?.docs ?? [];
            // Sort in Dart
            docs.sort((a, b) {
              final at = (a.data() as Map)['createdAt'] as Timestamp?;
              final bt = (b.data() as Map)['createdAt'] as Timestamp?;
              if (at == null || bt == null) return 0;
              return bt.compareTo(at);
            });
            if (docs.isEmpty) {
              return _emptyCard('No announcements yet');
            }
            return Column(
              children: docs.map((d) {
                final data  = d.data() as Map<String, dynamic>;
                final tag   = data['tag'] ?? 'General';
                final color = tag == 'Urgent' ? _red
                    : tag == 'Schedule' ? _blue
                    : tag == 'Exam' ? _orange : _green;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.06))),
                  child: Row(children: [
                    Container(
                      width: 34, height: 34,
                      decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(9)),
                      child: Icon(
                        data['type'] == 'schedule'
                            ? Icons.calendar_today_outlined
                            : data['type'] == 'gallery'
                                ? Icons.photo_outlined
                                : Icons.campaign_outlined,
                        size: 16, color: color,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(data['title'] ?? '',
                          style: const TextStyle(fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text('By ${data['postedBy'] ?? ''}',
                          style: TextStyle(fontSize: 11,
                              color: Colors.white.withOpacity(0.35))),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(tag, style: TextStyle(fontSize: 9,
                          fontWeight: FontWeight.w600, color: color)),
                    ),
                  ]),
                );
              }).toList(),
            );
          },
        ),
      ]),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────
  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
          color: Colors.white));

  Widget _legendDot(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min, children: [
    CircleAvatar(radius: 4, backgroundColor: color),
    const SizedBox(width: 4),
    Text(label, style: TextStyle(fontSize: 10,
        color: Colors.white.withOpacity(0.5))),
  ]);

  Widget _loadingCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border)),
    child: const Row(children: [
      SizedBox(width: 18, height: 18,
          child: CircularProgressIndicator(
              color: Color(0xFF854F0B), strokeWidth: 2)),
      SizedBox(width: 12),
      Text('Loading...', style: TextStyle(
          fontSize: 13, color: Colors.white38)),
    ]),
  );

  Widget _emptyCard(String msg) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border)),
    child: Center(child: Text(msg,
        style: TextStyle(fontSize: 13,
            color: Colors.white.withOpacity(0.35)))),
  );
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161B27),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E2533)),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(fontSize: 22,
              fontWeight: FontWeight.w800, color: color)),
          Text(label, style: TextStyle(fontSize: 10,
              color: Colors.white.withOpacity(0.4),
              fontWeight: FontWeight.w500)),
        ]),
      ]),
    );
  }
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
        Expanded(child: Text(
          'Flask AI offline. Run python app.py on your PC.',
          style: TextStyle(fontSize: 12,
              color: Colors.white.withOpacity(0.5)),
        )),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onRetry,
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 6),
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