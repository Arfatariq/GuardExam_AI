// ignore_for_file: deprecated_member_use
// lib/screens/invigilator/hall_status_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HallStatusScreen extends StatelessWidget {
  const HallStatusScreen({super.key});

  static const _bg     = Color(0xFF0D1117);
  static const _card   = Color(0xFF161B27);
  static const _border = Color(0xFF1E2533);
  static const _blue   = Color(0xFF185FA5);
  static const _green  = Color(0xFF0F6E56);
  static const _red    = Color(0xFFE24B4A);
  static const _orange = Color(0xFFEF9F27);

  Color _statusColor(String status) {
    switch (status) {
      case 'Active':    return _green;
      case 'Completed': return _blue;
      case 'Upcoming':  return _orange;
      default:          return _orange;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Active':    return Icons.play_circle_outline_rounded;
      case 'Completed': return Icons.check_circle_outline_rounded;
      default:          return Icons.schedule_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Hall Status',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Reads from exams collection posted by admin
        stream: FirebaseFirestore.instance
            .collection('exams')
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

          // Sort in Dart — avoids Firestore index issue
          docs.sort((a, b) {
            final aStatus = (a.data() as Map)['status'] as String? ?? '';
            final bStatus = (b.data() as Map)['status'] as String? ?? '';
            // Active first, then Upcoming, then Completed
            const order = {'Active': 0, 'Upcoming': 1,
                'Assigned': 1, 'Completed': 2};
            return (order[aStatus] ?? 1)
                .compareTo(order[bStatus] ?? 1);
          });

          if (docs.isEmpty) {
            return const _EmptyView();
          }

          // Count by status for summary
          final active    = docs.where((d) =>
              (d.data() as Map)['status'] == 'Active').length;
          final upcoming  = docs.where((d) =>
              (d.data() as Map)['status'] == 'Upcoming' ||
              (d.data() as Map)['status'] == 'Assigned').length;
          final completed = docs.where((d) =>
              (d.data() as Map)['status'] == 'Completed').length;

          return Column(children: [
            // ── Summary bar ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(children: [
                _SummaryChip('${docs.length}', 'Total',   Colors.white54),
                const SizedBox(width: 8),
                _SummaryChip('$active',    'Active',   _green),
                const SizedBox(width: 8),
                _SummaryChip('$upcoming',  'Upcoming', _orange),
                const SizedBox(width: 8),
                _SummaryChip('$completed', 'Done',     _blue),
              ]),
            ),

            // ── Hall cards ───────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final data   = docs[i].data() as Map<String, dynamic>;
                  final status = data['status'] as String? ?? 'Upcoming';
                  final color  = _statusColor(status);
                  final hall   = data['hall']    as String? ?? 'Hall —';
                  final room   = data['room']    as String? ?? '';
                  final subject= data['subject'] as String? ?? '';
                  final date   = data['date']    as String? ?? '';
                  final time   = data['time']    as String? ?? '';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.2)),
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      // ── Top colour bar ─────────────────────
                      Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: const BorderRadius.only(
                            topLeft:  Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          // Hall name + status badge
                          Row(children: [
                            Container(
                              width: 42, height: 42,
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.meeting_room_outlined,
                                  color: color, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                              Text(hall, style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                              if (room.isNotEmpty)
                                Text('Room $room',
                                    style: TextStyle(fontSize: 11,
                                        color: Colors.white
                                            .withOpacity(0.4))),
                            ])),
                            // Status badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                Icon(_statusIcon(status),
                                    size: 12, color: color),
                                const SizedBox(width: 4),
                                Text(status, style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: color)),
                              ]),
                            ),
                          ]),

                          const SizedBox(height: 12),

                          // Exam subject
                          if (subject.isNotEmpty) ...[
                            Text(subject,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white)),
                            const SizedBox(height: 8),
                          ],

                          // Date + time info row
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.03),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(children: [
                              _infoChip(
                                  Icons.calendar_today_outlined,
                                  date.isNotEmpty ? date : 'TBA'),
                              const SizedBox(width: 20),
                              _infoChip(
                                  Icons.access_time_rounded,
                                  time.isNotEmpty ? time : 'TBA'),
                            ]),
                          ),

                          const SizedBox(height: 10),

                          // Active indicator
                          if (status == 'Active')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: _green.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: _green.withOpacity(0.2)),
                              ),
                              child: Row(children: [
                                Container(
                                  width: 6, height: 6,
                                  decoration: const BoxDecoration(
                                      color: Color(0xFF22C55E),
                                      shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 6),
                                Text('Exam in progress',
                                    style: TextStyle(fontSize: 11,
                                        color: _green.withOpacity(0.8),
                                        fontWeight: FontWeight.w500)),
                              ]),
                            ),
                        ]),
                      ),
                    ]),
                  );
                },
              ),
            ),
          ]);
        },
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: Colors.white38),
        const SizedBox(width: 5),
        Text(text, style: TextStyle(fontSize: 12,
            color: Colors.white.withOpacity(0.55))),
      ]);
}

// ── Summary chip ───────────────────────────────────────────────────
class _SummaryChip extends StatelessWidget {
  final String count, label;
  final Color  color;

  const _SummaryChip(this.count, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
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
}

// ── Empty state ────────────────────────────────────────────────────
class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.meeting_room_outlined,
              size: 52,
              color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text('No halls active',
              style: TextStyle(fontSize: 15,
                  fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 6),
          Text('Admin will post exam schedules\nwith hall assignments.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12,
                  color: Colors.white.withOpacity(0.35), height: 1.5)),
        ],
      ),
    );
  }
}

// ── Error state ────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String error;
  const _ErrorView({required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 48, color: Color(0xFFE24B4A)),
            const SizedBox(height: 12),
            const Text('Could not load hall data',
                style: TextStyle(fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
            const SizedBox(height: 6),
            Text(error,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11,
                    color: Colors.white.withOpacity(0.35))),
          ],
        ),
      ),
    );
  }
}