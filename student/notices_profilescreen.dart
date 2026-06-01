// ignore_for_file: deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// ── Notices Screen ─────────────────────────────────────────────────
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  // final List<Map<String, dynamic>> _notices = const [
  //   {
  //     'title': 'Final Term Exam Schedule Released',
  //     'body':
  //         'The final term examination schedule for Spring 2025 has been released. Students are advised to check their hall assignments and seat numbers.',
  //     'date': 'May 8, 2025',
  //     'type': 'exam',
  //     'urgent': true,
  //   },
  //   {
  //     'title': 'Challan Submission Deadline — May 15',
  //     'body':
  //         'All students must submit their exam fee challan by May 15, 2025. Students who fail to submit will not be allowed to appear in the examination.',
  //     'date': 'May 5, 2025',
  //     'type': 'fee',
  //     'urgent': true,
  //   },
  //   {
  //     'title': 'Hall A Seat Assignments Updated',
  //     'body':
  //         'Seat assignments for Hall A have been updated. Please re-check your roll number slip for your updated seat number.',
  //     'date': 'May 3, 2025',
  //     'type': 'info',
  //     'urgent': false,
  //   },
  //   {
  //     'title': 'SmartGuard AI Verification Mandatory',
  //     'body':
  //         'QR-based verification is mandatory for all students. You must present your digital roll number slip at the hall entrance.',
  //     'date': 'Apr 28, 2025',
  //     'type': 'info',
  //     'urgent': false,
  //   },
  //   {
  //     'title': 'Academic Integrity Policy Reminder',
  //     'body':
  //         'Students are reminded to adhere to the university\'s academic integrity policy. Any violation will result in paper cancellation.',
  //     'date': 'Apr 20, 2025',
  //     'type': 'warning',
  //     'urgent': false,
  //   },
  //   {
  //     'title': 'Library Books Return Deadline',
  //     'body':
  //         'All students must return library books before May 18, 2025. Failure to return will result in a fine deducted from the security deposit.',
  //     'date': 'Apr 15, 2025',
  //     'type': 'info',
  //     'urgent': false,
  //   },
  // ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        foregroundColor: Colors.white,
        title: const Text('Notices',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        centerTitle: true,
        elevation: 0,
      ),
     body: StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance
    .collection('announcements')
    .orderBy('createdAt', descending: true)
    .snapshots(),
  builder: (ctx, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF0D1117)),
      );
    }

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return const Center(
        child: Text(
          "No notices available",
          style: TextStyle(color: Colors.white54),
        ),
      );
    }
final notices = snapshot.data!.docs.where((doc) {
  final data = doc.data() as Map<String, dynamic>;
  return data['type'] == 'news' || data['type'] == 'schedule';
}).toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notices.length,
      itemBuilder: (ctx, i) {
        final data = notices[i].data() as Map<String, dynamic>;

       return _NoticeTile(
  notice: {
    'title': data['title'] ?? '',
    'body': data['body'] ?? '',
    'date': data['date'] ?? '',
    'type': data['type'] ?? 'news',
    'urgent': data['tag'] == 'Urgent',
  },
);
      },
    );
  },
),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  final Map<String, dynamic> notice;
  const _NoticeTile({required this.notice});

  Color get _color {
    switch (notice['type']) {
      case 'exam':
        return const Color(0xFF185FA5);
      case 'fee':
        return const Color(0xFFE24B4A);
      case 'warning':
        return const Color(0xFFBA7517);
      default:
        return const Color(0xFF0F6E56);
    }
  }

  IconData get _icon {
    switch (notice['type']) {
      case 'exam':
        return Icons.school_outlined;
      case 'fee':
        return Icons.receipt_long_outlined;
      case 'warning':
        return Icons.warning_amber_outlined;
      default:
        return Icons.campaign_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B27),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_icon, color: _color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(notice['title'],
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
              if (notice['urgent'] == true)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE24B4A).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('URGENT',
                      style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE24B4A),
                          letterSpacing: 0.4)),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            notice['body'],
            style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.45),
                height: 1.5),
          ),
          const SizedBox(height: 8),
          Text(notice['date'],
              style: TextStyle(
                  fontSize: 10, color: Colors.white.withOpacity(0.25))),
        ],
      ),
    );
  }
}

// ── My Profile Screen ──────────────────────────────────────────────
class MyProfileScreen extends StatelessWidget {
  final String studentName;
  final Map<String, dynamic> data;

  const MyProfileScreen(
      {super.key, required this.studentName, required this.data});

  static const Color _accent = Color(0xFF6B46C1);

  String get _initials {
    final parts = studentName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return studentName.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        foregroundColor: Colors.white,
        title: const Text('My Profile',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar + name
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF161B27),
                borderRadius: BorderRadius.circular(24),
                border:
                    Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: _accent.withOpacity(0.15),
                    child: Text(_initials,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: _accent)),
                  ),
                  const SizedBox(height: 14),
                  Text(studentName,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  const SizedBox(height: 6),
                  Text(data['rollNo'],
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.4))),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _chip(data['department'], const Color(0xFF185FA5)),
                      const SizedBox(width: 8),
                      _chip('Sem ${data['semester']}',
                          const Color(0xFF0F6E56)),
                      const SizedBox(width: 8),
                      _chip(data['program'], const Color(0xFF6B46C1)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Academic info
            _section('Academic Information', [
              _infoTile(Icons.school_outlined, 'Department',
                  data['department']),
              _infoTile(Icons.calendar_today_outlined, 'Semester',
                  'Semester ${data['semester']}'),
              _infoTile(Icons.book_outlined, 'Program', data['program']),
              _infoTile(Icons.badge_outlined, 'Roll Number',
                  data['rollNo']),
            ]),

            const SizedBox(height: 12),

            // Status info
            _section('Exam Status', [
              _infoTile(
                Icons.receipt_long_outlined,
                'Challan',
                data['challanStatus'],
                valueColor: data['challanStatus'] == 'Paid'
                    ? const Color(0xFF3B6D11)
                    : const Color(0xFFE24B4A),
              ),
              _infoTile(
                Icons.psychology_rounded,
                'AI Risk Level',
                data['riskLevel'],
                valueColor: data['riskLevel'] == 'LOW'
                    ? const Color(0xFF3B6D11)
                    : const Color(0xFFE24B4A),
              ),
              _infoTile(Icons.percent_rounded, 'Attendance',
                  '${data['attendancePercent']}%'),
            ]),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color)),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF161B27),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 15, color: _accent.withOpacity(0.7)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.4))),
          ),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? Colors.white)),
        ],
      ),
    );
  }
}