// ignore_for_file: deprecated_member_use, unused_field

import 'package:flutter/material.dart';

class ExamScheduleScreen extends StatelessWidget {
  const ExamScheduleScreen({super.key});

  static const Color _accent = Color(0xFF185FA5);

  final List<Map<String, dynamic>> _exams = const [
    {
      'subject': 'Data Structures',
      'type': 'Final',
      'date': 'May 20, 2025',
      'time': '9:00 AM – 12:00 PM',
      'hall': 'Hall A',
      'seat': 'A-14',
      'status': 'upcoming',
    },
    {
      'subject': 'Object Oriented Programming',
      'type': 'Final',
      'date': 'May 22, 2025',
      'time': '2:00 PM – 5:00 PM',
      'hall': 'Hall B',
      'seat': 'B-07',
      'status': 'upcoming',
    },
    {
      'subject': 'Database Management Systems',
      'type': 'Final',
      'date': 'May 24, 2025',
      'time': '9:00 AM – 12:00 PM',
      'hall': 'Hall A',
      'seat': 'A-14',
      'status': 'upcoming',
    },
    {
      'subject': 'Software Engineering',
      'type': 'Final',
      'date': 'May 27, 2025',
      'time': '2:00 PM – 5:00 PM',
      'hall': 'Hall C',
      'seat': 'C-21',
      'status': 'upcoming',
    },
    {
      'subject': 'Computer Networks',
      'type': 'Final',
      'date': 'May 29, 2025',
      'time': '9:00 AM – 12:00 PM',
      'hall': 'Hall B',
      'seat': 'B-07',
      'status': 'upcoming',
    },
    {
      'subject': 'Calculus & Analytical Geometry',
      'type': 'Mid',
      'date': 'March 10, 2025',
      'time': '9:00 AM – 11:00 AM',
      'hall': 'Hall A',
      'seat': 'A-14',
      'status': 'completed',
    },
    {
      'subject': 'Data Structures',
      'type': 'Mid',
      'date': 'March 12, 2025',
      'time': '2:00 PM – 4:00 PM',
      'hall': 'Hall B',
      'seat': 'B-07',
      'status': 'completed',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final upcoming = _exams.where((e) => e['status'] == 'upcoming').toList();
    final completed = _exams.where((e) => e['status'] == 'completed').toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        foregroundColor: Colors.white,
        title: const Text('Exam Schedule',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary row
            Row(
              children: [
                _summaryBox('${upcoming.length}', 'Upcoming',
                    const Color(0xFF185FA5), const Color(0xFF081626)),
                const SizedBox(width: 10),
                _summaryBox('${completed.length}', 'Completed',
                    const Color(0xFF3B6D11), const Color(0xFF0a160a)),
                const SizedBox(width: 10),
                _summaryBox('${_exams.length}', 'Total',
                    const Color(0xFFEF9F27), const Color(0xFF1a1208)),
              ],
            ),

            const SizedBox(height: 24),

            _sectionLabel('Upcoming Exams'),
            const SizedBox(height: 12),
            ...upcoming.map((e) => _examCard(e, false)),

            const SizedBox(height: 24),

            _sectionLabel('Completed Exams'),
            const SizedBox(height: 12),
            ...completed.map((e) => _examCard(e, true)),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _examCard(Map<String, dynamic> exam, bool done) {
    final color = done ? const Color(0xFF3B6D11) : const Color(0xFF185FA5);
    final bg = done ? const Color(0xFF0a160a) : const Color(0xFF081626);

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
              Expanded(
                child: Text(exam['subject'],
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(exam['type'],
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: color)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _tag(Icons.calendar_today_outlined, exam['date']),
              const SizedBox(width: 10),
              _tag(Icons.access_time_outlined, exam['time']),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _tag(Icons.location_on_outlined, exam['hall']),
              const SizedBox(width: 10),
              _tag(Icons.chair_outlined, 'Seat ${exam['seat']}'),
              if (done) ...[
                const Spacer(),
                const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF3B6D11), size: 16),
              ]
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: Colors.white30),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(
                fontSize: 11, color: Colors.white.withOpacity(0.45))),
      ],
    );
  }

  Widget _summaryBox(String value, String label, Color color, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700, color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 10, color: color.withOpacity(0.7))),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.2));
}