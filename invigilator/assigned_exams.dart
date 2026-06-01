// ignore_for_file: deprecated_member_use
// lib/screens/invigilator/assigned_exams.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AssignedExamsScreen extends StatelessWidget {
  const AssignedExamsScreen({super.key});

  static const _bg   = Color(0xFF0D1117);
  static const _card = Color(0xFF161B27);
  static const _blue = Color(0xFF185FA5);

  static Color _statusColor(String status) {
    switch (status) {
      case 'Active':    return const Color(0xFF0F6E56);
      case 'Completed': return const Color(0xFF185FA5);
      default:          return const Color(0xFFEF9F27);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(
        backgroundColor: _bg,
        body: Center(child: Text('Not logged in',
            style: TextStyle(color: Colors.white54))),
      );
    }

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('My Assigned Exams',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // ── KEY FIX: NO orderBy with where — causes index error ──
        // Sorting is done in Dart below instead
        stream: FirebaseFirestore.instance
            .collection('assignments')
            .where('invigilatorId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(
                color: _blue, strokeWidth: 2));
          }
          if (snapshot.hasError) {
            return _ErrorView(error: snapshot.error.toString());
          }

          final docs = snapshot.data?.docs ?? [];

          // Sort in Dart — oldest first
          docs.sort((a, b) {
            final at = (a.data() as Map)['createdAt'] as Timestamp?;
            final bt = (b.data() as Map)['createdAt'] as Timestamp?;
            if (at == null || bt == null) return 0;
            return at.compareTo(bt);
          });

          if (docs.isEmpty) return const _EmptyView();

          final total     = docs.length;
          final active    = docs.where((d) =>
              (d.data() as Map)['status'] == 'Active').length;
          final upcoming  = docs.where((d) {
            final s = (d.data() as Map)['status'] as String? ?? '';
            return s == 'Assigned' || s == 'Upcoming';
          }).length;
          final completed = docs.where((d) =>
              (d.data() as Map)['status'] == 'Completed').length;

          return Column(children: [
            // Summary bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(children: [
                _SummaryChip('$total',     'Total',    Colors.white54),
                const SizedBox(width: 8),
                _SummaryChip('$upcoming',  'Upcoming', const Color(0xFFEF9F27)),
                const SizedBox(width: 8),
                _SummaryChip('$active',    'Active',   const Color(0xFF0F6E56)),
                const SizedBox(width: 8),
                _SummaryChip('$completed', 'Done',     _blue),
              ]),
            ),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final d      = docs[i].data() as Map<String, dynamic>;
                  final status = d['status'] as String? ?? 'Assigned';
                  final color  = _statusColor(status);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.2)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 4,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: const BorderRadius.only(
                              topLeft:    Radius.circular(16),
                              bottomLeft: Radius.circular(16),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Expanded(child: Text(
                                    d['examName'] ?? '',
                                    style: const TextStyle(fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white),
                                  )),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                        color: color.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(8)),
                                    child: Text(status,
                                        style: TextStyle(fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: color)),
                                  ),
                                ]),
                                const SizedBox(height: 10),
                                Wrap(spacing: 14, runSpacing: 6, children: [
                                  _InfoChip(Icons.domain_outlined,
                                      d['hall'] ?? ''),
                                  _InfoChip(Icons.calendar_today_outlined,
                                      d['date'] ?? ''),
                                  _InfoChip(Icons.access_time_rounded,
                                      d['time'] ?? ''),
                                ]),
                                const SizedBox(height: 10),
                                Row(children: [
                                  Icon(Icons.admin_panel_settings_outlined,
                                      size: 12,
                                      color: Colors.white.withOpacity(0.3)),
                                  const SizedBox(width: 4),
                                  Text('Assigned by Admin',
                                      style: TextStyle(fontSize: 10,
                                          color: Colors.white.withOpacity(0.3))),
                                  const Spacer(),
                                  Container(width: 6, height: 6,
                                      decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle)),
                                  const SizedBox(width: 5),
                                  Text(status,
                                      style: TextStyle(fontSize: 10,
                                          color: color.withOpacity(0.8),
                                          fontWeight: FontWeight.w500)),
                                ]),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ]);
        },
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String count, label;
  final Color  color;
  const _SummaryChip(this.count, this.label, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(children: [
        Text(count, style: TextStyle(fontSize: 16,
            fontWeight: FontWeight.w700, color: color)),
        Text(label, style: TextStyle(fontSize: 9,
            color: color.withOpacity(0.7))),
      ]),
    ),
  );
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String   text;
  const _InfoChip(this.icon, this.text);

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: Colors.white38),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 11,
            color: Colors.white.withOpacity(0.55))),
      ]);
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.assignment_outlined,
            size: 52, color: Colors.white.withOpacity(0.1)),
        const SizedBox(height: 16),
        const Text('No exams assigned to you yet',
            style: TextStyle(fontSize: 15,
                fontWeight: FontWeight.w600, color: Colors.white)),
        const SizedBox(height: 6),
        Text('Admin will assign exams from\nthe Assign Invigilator screen.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12,
                color: Colors.white.withOpacity(0.35), height: 1.5)),
      ]),
    ),
  );
}

class _ErrorView extends StatelessWidget {
  final String error;
  const _ErrorView({required this.error});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.cloud_off_rounded,
            size: 48, color: Color(0xFFE24B4A)),
        const SizedBox(height: 12),
        const Text('Could not load assignments',
            style: TextStyle(fontSize: 14,
                fontWeight: FontWeight.w600, color: Colors.white)),
        const SizedBox(height: 6),
        Text(error, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11,
                color: Colors.white.withOpacity(0.35))),
      ]),
    ),
  );
}