// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_application_2/models/student_model.dart';
import 'package:flutter_application_2/screens/dashboards/admin/student_detail_screen.dart';
import 'package:flutter_application_2/services/data_services.dart';
import 'package:flutter_application_2/utils/risk_utilis.dart';



class RiskMonitoringScreen extends StatefulWidget {
  const RiskMonitoringScreen({super.key});

  @override
  State<RiskMonitoringScreen> createState() => _RiskMonitoringScreenState();
}

class _RiskMonitoringScreenState extends State<RiskMonitoringScreen> {
  List<Student> _all = [];
  List<Student> _filtered = [];
  String _activeFilter = 'All';
  bool _loading = true;

  final _filters = ['All', 'High Risk', 'Medium', 'Low Risk', 'Unpaid'];

  @override
  void initState() {
    super.initState();
    DataService.getStudents().then((list) {
      setState(() {
        _all = list;
        _filtered = list;
        _loading = false;
      });
    });
  }

  void _applyFilter(String f) {
    setState(() {
      _activeFilter = f;
      switch (f) {
        case 'High Risk':
          _filtered = _all.where((s) => s.riskLevel == 'HIGH').toList();
          break;
        case 'Medium':
          _filtered = _all.where((s) => s.riskLevel == 'MEDIUM').toList();
          break;
        case 'Low Risk':
          _filtered = _all.where((s) => s.riskLevel == 'LOW').toList();
          break;
        case 'Unpaid':
          _filtered = _all.where((s) => !s.challanSubmitted).toList();
          break;
        default:
          _filtered = _all;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1117),
        foregroundColor: Colors.white,
        title: const Text('AI Risk Monitoring',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        centerTitle: true,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Icon(Icons.psychology_rounded,
                color: Colors.white.withOpacity(0.7), size: 22),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Summary row
                Container(
                  color: const Color(0xFF0D1117),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      _summaryChip(
                          _all
                              .where((s) => s.riskLevel == 'HIGH')
                              .length
                              .toString(),
                          'High',
                          const Color(0xFFE24B4A),
                          const Color(0xFF1a0808)),
                      const SizedBox(width: 8),
                      _summaryChip(
                          _all
                              .where((s) => s.riskLevel == 'MEDIUM')
                              .length
                              .toString(),
                          'Medium',
                          const Color(0xFFEF9F27),
                          const Color(0xFF1a1208)),
                      const SizedBox(width: 8),
                      _summaryChip(
                          _all
                              .where((s) => s.riskLevel == 'LOW')
                              .length
                              .toString(),
                          'Low',
                          const Color(0xFF97C459),
                          const Color(0xFF0a160a)),
                      const SizedBox(width: 8),
                      _summaryChip(
                          _all
                              .where((s) => !s.challanSubmitted)
                              .length
                              .toString(),
                          'Unpaid',
                          const Color(0xFFF09595),
                          const Color(0xFF1a0808)),
                    ],
                  ),
                ),

                // Filter chips
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filters
                          .map((f) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: GestureDetector(
                                  onTap: () => _applyFilter(f),
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: _activeFilter == f
                                          ? const Color(0xFF0D1117)
                                          : Colors.white,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                      border: Border.all(
                                        color: _activeFilter == f
                                            ? const Color(0xFF0D1117)
                                            : const Color(0xFFD3D1C7),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      f,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: _activeFilter == f
                                            ? Colors.white
                                            : const Color(0xFF5F5E5A),
                                      ),
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 1),

                // Student list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _filtered.length,
                    itemBuilder: (ctx, i) =>
                        _StudentCard(student: _filtered[i]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _summaryChip(
      String count, String label, Color textColor, Color bgColor) {
    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(count,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: textColor)),
            Text(label,
                style: TextStyle(
                    fontSize: 9,
                    color: textColor.withOpacity(0.7))),
          ],
        ),
      ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  final Student student;
  const _StudentCard({required this.student});

  @override
  Widget build(BuildContext context) {
    final s = student;
    final rColor = RiskUtils.color(s.riskLevel);
    final rBg = RiskUtils.bgColor(s.riskLevel);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StudentDetailScreen(student: s),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: const Color(0xFFE8E8E8), width: 0.5),
        ),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: RiskUtils.avatarBg(s.department),
                  child: Text(
                    s.name,
                   
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: RiskUtils.avatarFg(s.department),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(s.name,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1A1A))),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: rBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(s.riskLevel,
                                style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: rColor)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${s.rollNo} · ${RiskUtils.deptShort(s.department)}',
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF888888)),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Risk score bar
            Row(
              children: [
                const SizedBox(width: 52),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Risk score',
                              style: TextStyle(
                                  fontSize: 9,
                                  color: Color(0xFF888888))),
                          Text('${s.riskScore}/100',
                              style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: rColor)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: s.riskScore / 100,
                          backgroundColor: const Color(0xFFEBEBEB),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(rColor),
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: s.challanSubmitted
                        ? const Color(0xFFEAF3DE)
                        : const Color(0xFFFCEBEB),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    s.challanSubmitted ? 'Paid' : 'Unpaid',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                      color: s.challanSubmitted
                          ? const Color(0xFF3B6D11)
                          : const Color(0xFFA32D2D),
                    ),
                  ),
                ),
              ],
            ),

            // Incident tags
            if (s.pastIncidents.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const SizedBox(width: 52),
                  Wrap(
                    spacing: 5,
                    children: s.pastIncidents
                        .map((inc) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: RiskUtils.incidentColor(inc)
                                    .withOpacity(0.1),
                                borderRadius:
                                    BorderRadius.circular(10),
                              ),
                              child: Text(
                                RiskUtils.incidentLabel(inc),
                                style: TextStyle(
                                    fontSize: 9,
                                    color: RiskUtils.incidentColor(
                                        inc)),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}