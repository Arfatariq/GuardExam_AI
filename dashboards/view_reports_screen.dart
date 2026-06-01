// ignore_for_file: deprecated_member_use
// lib/screens/dashboards/view_reports_screen.dart
// ADMIN SIDE — reads all incident reports submitted by invigilators

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ViewReportsScreen extends StatefulWidget {
  const ViewReportsScreen({super.key});

  @override
  State<ViewReportsScreen> createState() => _ViewReportsScreenState();
}

class _ViewReportsScreenState extends State<ViewReportsScreen> {
  String _filterSeverity = 'ALL';
  String _filterStatus   = 'ALL';
  String _search         = '';

  static const _bg     = Color(0xFF0D1117);
  static const _card   = Color(0xFF161B27);
  static const _border = Color(0xFF1E2533);
  static const _blue   = Color(0xFF185FA5);
  static const _red    = Color(0xFFE24B4A);
  static const _green  = Color(0xFF0F6E56);
  static const _orange = Color(0xFFEF9F27);

  // ── Severity colour ────────────────────────────────────────────
  Color _severityColor(String s) {
    switch (s) {
      case 'HIGH':   return _red;
      case 'MEDIUM': return _orange;
      default:       return _green;
    }
  }

  // ── Incident type label ────────────────────────────────────────
  String _typeLabel(String t) => t.replaceAll('_', ' ')
      .split(' ')
      .map((w) => w.isNotEmpty
          ? w[0].toUpperCase() + w.substring(1) : w)
      .join(' ');

  // ── Format timestamp ───────────────────────────────────────────
  String _fmt(Timestamp? ts) {
    if (ts == null) return '';
    final dt = ts.toDate();
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
                'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${m[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        title: const Text('Incident Reports',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(children: [
        // ── Search bar ───────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            onChanged: (v) => setState(() => _search = v.toLowerCase()),
            style: const TextStyle(fontSize: 14, color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search by name or roll number...',
              hintStyle: TextStyle(fontSize: 13,
                  color: Colors.white.withOpacity(0.25)),
              prefixIcon: Icon(Icons.search_rounded,
                  size: 18, color: Colors.white.withOpacity(0.3)),
              filled: true,
              fillColor: _card,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
        ),

        // ── Filter chips ─────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              _filterChip('ALL', 'All', Colors.white54,
                  isSeverity: false),
              const SizedBox(width: 6),
              _filterChip('open', 'Open', _orange, isSeverity: false),
              const SizedBox(width: 6),
              _filterChip('reviewed', 'Reviewed', _blue,
                  isSeverity: false),
              const SizedBox(width: 16),
              Container(width: 1, height: 20,
                  color: Colors.white12),
              const SizedBox(width: 16),
              _filterChip('ALL', 'All Severity', Colors.white54,
                  isSeverity: true),
              const SizedBox(width: 6),
              _filterChip('HIGH', 'High', _red, isSeverity: true),
              const SizedBox(width: 6),
              _filterChip('MEDIUM', 'Medium', _orange,
                  isSeverity: true),
              const SizedBox(width: 6),
              _filterChip('LOW', 'Low', _green, isSeverity: true),
            ]),
          ),
        ),

        // ── Reports stream ────────────────────────────────────────
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('incident_reports')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(
                    color: _blue, strokeWidth: 2));
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.4))));
              }

              var docs = snapshot.data?.docs ?? [];

              // Apply filters
              if (_filterStatus != 'ALL') {
                docs = docs.where((d) =>
                    (d.data() as Map)['status'] == _filterStatus)
                    .toList();
              }
              if (_filterSeverity != 'ALL') {
                docs = docs.where((d) =>
                    (d.data() as Map)['severity'] == _filterSeverity)
                    .toList();
              }
              if (_search.isNotEmpty) {
                docs = docs.where((d) {
                  final data = d.data() as Map<String, dynamic>;
                  final name = (data['studentName'] ?? '').toLowerCase();
                  final roll = (data['rollNo'] ?? '').toLowerCase();
                  return name.contains(_search) ||
                      roll.contains(_search);
                }).toList();
              }

              if (docs.isEmpty) {
                return Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.report_off_outlined,
                        size: 52,
                        color: Colors.white.withOpacity(0.1)),
                    const SizedBox(height: 16),
                    const Text('No reports found',
                        style: TextStyle(fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    const SizedBox(height: 6),
                    Text('Invigilators can submit reports\n'
                        'from the Report Activity screen.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12,
                            color: Colors.white.withOpacity(0.35),
                            height: 1.5)),
                  ],
                ));
              }

              // Summary row
              final total    = docs.length;
              final high     = docs.where((d) =>
                  (d.data() as Map)['severity'] == 'HIGH').length;
              final open     = docs.where((d) =>
                  (d.data() as Map)['status'] == 'open').length;

              return Column(children: [
                // Mini summary
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Row(children: [
                    _summaryPill('$total Reports', Colors.white54),
                    const SizedBox(width: 8),
                    _summaryPill('$high High', _red),
                    const SizedBox(width: 8),
                    _summaryPill('$open Open', _orange),
                  ]),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: docs.length,
                    itemBuilder: (context, i) {
                      final data = docs[i].data()
                          as Map<String, dynamic>;
                      final docId = docs[i].id;
                      return _ReportCard(
                        data: data,
                        docId: docId,
                        severityColor: _severityColor(
                            data['severity'] ?? 'LOW'),
                        typeLabel: _typeLabel(data['type'] ?? ''),
                        dateStr: _fmt(data['createdAt'] as Timestamp?),
                      );
                    },
                  ),
                ),
              ]);
            },
          ),
        ),
      ]),
    );
  }

  Widget _filterChip(String value, String label, Color color,
      {required bool isSeverity}) {
    final current = isSeverity ? _filterSeverity : _filterStatus;
    final sel     = current == value;
    return GestureDetector(
      onTap: () => setState(() {
        if (isSeverity) _filterSeverity = value;
        else _filterStatus = value;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: sel ? color.withOpacity(0.15) : _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: sel ? color.withOpacity(0.4) : _border),
        ),
        child: Text(label, style: TextStyle(fontSize: 11,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
            color: sel ? color : Colors.white38)),
      ),
    );
  }

  Widget _summaryPill(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2))),
    child: Text(text, style: TextStyle(fontSize: 11,
        fontWeight: FontWeight.w600, color: color)),
  );
}

// ── Report card ────────────────────────────────────────────────────
class _ReportCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;
  final Color  severityColor;
  final String typeLabel;
  final String dateStr;

  const _ReportCard({
    required this.data,
    required this.docId,
    required this.severityColor,
    required this.typeLabel,
    required this.dateStr,
  });

  static const _card   = Color(0xFF161B27);
  static const _blue   = Color(0xFF185FA5);
  static const _orange = Color(0xFFEF9F27);

  @override
  Widget build(BuildContext context) {
    final name     = data['studentName'] ?? '';
    final rollNo   = data['rollNo']      ?? '';
    final exam     = data['exam']        ?? '';
    final hall     = data['hall']        ?? '';
    final desc     = data['description'] ?? '';
    final action   = (data['actionTaken'] ?? '')
        .toString().replaceAll('_', ' ');
    final severity = data['severity']    ?? 'LOW';
    final status   = data['status']      ?? 'open';
    final invName  = data['invigilatorName'] ?? 'Invigilator';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: severityColor.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        // Top colour bar
        Container(height: 3,
            decoration: BoxDecoration(
                color: severityColor,
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16)))),

        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            // Name + severity badge
            Row(children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: severityColor.withOpacity(0.12),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: severityColor),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(name, style: const TextStyle(fontSize: 14,
                    fontWeight: FontWeight.w700, color: Colors.white)),
                Text(rollNo, style: TextStyle(fontSize: 11,
                    color: Colors.white.withOpacity(0.4))),
              ])),
              // Severity badge
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: severityColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8)),
                child: Text(severity, style: TextStyle(fontSize: 10,
                    fontWeight: FontWeight.w700, color: severityColor)),
              ),
            ]),

            const SizedBox(height: 12),

            // Incident type + exam info
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(10)),
              child: Column(children: [
                _infoRow(Icons.warning_amber_rounded,
                    'Incident', typeLabel, severityColor),
                const SizedBox(height: 6),
                _infoRow(Icons.school_outlined, 'Exam', exam,
                    Colors.white54),
                const SizedBox(height: 6),
                _infoRow(Icons.domain_outlined, 'Hall', hall,
                    Colors.white54),
                const SizedBox(height: 6),
                _infoRow(Icons.gavel_rounded, 'Action',
                    action.isNotEmpty
                        ? action[0].toUpperCase() + action.substring(1)
                        : '',
                    _orange),
              ]),
            ),

            // Description
            if (desc.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(desc, style: TextStyle(fontSize: 12,
                  color: Colors.white.withOpacity(0.55), height: 1.5),
                  maxLines: 3, overflow: TextOverflow.ellipsis),
            ],

            const SizedBox(height: 10),

            // Footer — invigilator, date, status + mark reviewed
            Row(children: [
              Icon(Icons.person_outline_rounded,
                  size: 12, color: Colors.white.withOpacity(0.3)),
              const SizedBox(width: 4),
              Expanded(child: Text('$invName · $dateStr',
                  style: TextStyle(fontSize: 10,
                      color: Colors.white.withOpacity(0.3)))),
              // Mark as reviewed button
              if (status == 'open')
                GestureDetector(
                  onTap: () => FirebaseFirestore.instance
                      .collection('incident_reports')
                      .doc(docId)
                      .update({'status': 'reviewed'}),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        color: _blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Text('Mark Reviewed',
                        style: TextStyle(fontSize: 10,
                            fontWeight: FontWeight.w600, color: _blue)),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text('✓ Reviewed',
                      style: TextStyle(fontSize: 10,
                          color: Colors.white.withOpacity(0.3))),
                ),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _infoRow(IconData icon, String label, String value,
      Color iconColor) {
    return Row(children: [
      Icon(icon, size: 13, color: iconColor),
      const SizedBox(width: 6),
      Text('$label: ', style: TextStyle(fontSize: 11,
          color: Colors.white.withOpacity(0.35))),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 11,
          fontWeight: FontWeight.w600, color: Colors.white),
          overflow: TextOverflow.ellipsis)),
    ]);
  }
}