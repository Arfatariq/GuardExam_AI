// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_application_2/models/student_model.dart';
import 'package:flutter_application_2/screens/dashboards/admin/incident.dart';
import 'package:flutter_application_2/services/data_services.dart';
import 'package:flutter_application_2/utils/risk_utilis.dart';



class StudentDetailScreen extends StatefulWidget {
  final Student student;
  const StudentDetailScreen({super.key, required this.student});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  List<Incident> _incidents = [];

  @override
  void initState() {
    super.initState();
    DataService.getIncidentsForStudent(widget.student.id).then((list) {
      setState(() => _incidents = list);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.student;
    final rColor = RiskUtils.color(s.riskLevel);
    final rBg = RiskUtils.bgColor(s.riskLevel);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        foregroundColor: Colors.white,
        title: const Text('Student Profile',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE8E8E8), width: 0.5),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor:
                            RiskUtils.avatarBg(s.department),
                        child: Text(
                          s.initials,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: RiskUtils.avatarFg(s.department),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name,
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A1A1A))),
                            const SizedBox(height: 2),
                            Text('${s.rollNo} · ${RiskUtils.deptShort(s.department)} Sem ${s.semester}',
                                style: const TextStyle(
                                    fontSize: 12, color: Color(0xFF888888))),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: rBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${s.riskLevel} RISK',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: rColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // AI Risk summary box
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: rBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: rColor.withOpacity(0.3), width: 0.5),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.psychology_rounded,
                            color: rColor, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('AI Risk Summary',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: rColor)),
                              const SizedBox(height: 4),
                              Text(
                                _buildRiskSummary(s),
                                style: TextStyle(
                                    fontSize: 11,
                                    color: rColor.withOpacity(0.8),
                                    height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Stats grid
                  Row(
                    children: [
                      _statBox('Risk Score', '${s.riskScore}', rColor),
                      const SizedBox(width: 10),
                      _statBox('Attendance', '${s.attendancePercent}%',
                          s.attendancePercent < 70
                              ? const Color(0xFFBA7517)
                              : const Color(0xFF3B6D11)),
                      const SizedBox(width: 10),
                      _statBox(
                          'Challan',
                          s.challanSubmitted ? 'Paid' : 'Unpaid',
                          s.challanSubmitted
                              ? const Color(0xFF3B6D11)
                              : const Color(0xFFE24B4A)),
                      const SizedBox(width: 10),
                      _statBox('Incidents', '${s.pastIncidents.length}',
                          s.pastIncidents.isEmpty
                              ? const Color(0xFF3B6D11)
                              : const Color(0xFFE24B4A)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Incidents
            if (_incidents.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: const Color(0xFFE8E8E8), width: 0.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Incident History',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1A1A))),
                    const SizedBox(height: 12),
                    ..._incidents.map((inc) => _incidentTile(inc)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Contact info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE8E8E8), width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Contact',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A))),
                  const SizedBox(height: 12),
                  _infoRow(Icons.email_outlined, s.email),
                  const SizedBox(height: 8),
                  _infoRow(Icons.phone_outlined, s.contact),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Action button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showBlockDialog(context, s),
                icon: const Icon(Icons.block_rounded, size: 18),
                label: const Text('Block from Exam',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D1117),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildRiskSummary(Student s) {
    final parts = <String>[];
    if (!s.challanSubmitted) parts.add('Challan unpaid (+40 pts)');
    if (s.pastIncidents.contains('cheating_attempt')) {
      parts.add('Cheating incident (+30 pts)');
    }
    if (s.pastIncidents.contains('copied_from_peer')) {
      parts.add('Copied from peer (+30 pts)');
    }
    if (s.pastIncidents.contains('mobile_phone_found')) {
      parts.add('Phone found in exam (+10 pts)');
    }
    if (s.pastIncidents.contains('misbehavior')) {
      parts.add('Misbehavior on record (+15 pts)');
    }
    if (s.attendancePercent < 70) {
      parts.add('Low attendance ${s.attendancePercent}% (+15 pts)');
    }
    if (parts.isEmpty) return 'No risk factors detected.';
    return parts.join(' · ');
  }

  Widget _statBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 9, color: Color(0xFF888888)),
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _incidentTile(Incident inc) {
    final c = RiskUtils.incidentColor(inc.type);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: c, width: 3)),
        color: const Color(0xFFF8F9FA),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(inc.typeLabel,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c)),
              Text(inc.date,
                  style: const TextStyle(
                      fontSize: 10, color: Color(0xFF888888))),
            ],
          ),
          const SizedBox(height: 3),
          Text('${inc.exam} · ${inc.hall}',
              style: const TextStyle(
                  fontSize: 10, color: Color(0xFF888888))),
          const SizedBox(height: 4),
          Text(inc.description,
              style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF5F5E5A),
                  height: 1.4)),
          const SizedBox(height: 4),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: c.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(inc.actionLabel,
                style: TextStyle(
                    fontSize: 9,
                    color: c,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF888888)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 13, color: Color(0xFF5F5E5A))),
        ),
      ],
    );
  }

  void _showBlockDialog(BuildContext context, Student s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Block from Exam',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        content: Text(
            'Are you sure you want to block ${s.name} from the upcoming exam?',
            style: const TextStyle(fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('${s.name} has been flagged for review'),
                backgroundColor: const Color(0xFF0D1117),
              ));
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE24B4A)),
            child: const Text('Block',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}