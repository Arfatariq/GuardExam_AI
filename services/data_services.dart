import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_application_2/models/student_model.dart';
import 'package:flutter_application_2/screens/dashboards/admin/incident.dart';



class DataService {
  static List<Student>? _students;
  static List<Incident>? _incidents;

  static Future<void> _load() async {
    if (_students != null) return;
    final raw = await rootBundle.loadString('assets/data/smartguard_dataset.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    _students = (data['students'] as List)
        .map((s) => Student.fromJson(s))
        .toList()
      ..sort((a, b) => b.riskScore.compareTo(a.riskScore));
    _incidents = (data['incidents'] as List)
        .map((i) => Incident.fromJson(i))
        .toList();
  }

  static Future<List<Student>> getStudents() async {
    await _load();
    return _students!;
  }

  static Future<List<Incident>> getIncidents() async {
    await _load();
    return _incidents!;
  }

  static Future<List<Student>> getHighRiskStudents() async {
    final all = await getStudents();
    return all.where((s) => s.riskLevel == 'HIGH').toList();
  }

  static Future<List<Incident>> getIncidentsForStudent(String studentId) async {
    final all = await getIncidents();
    return all.where((i) => i.studentId == studentId).toList();
  }

  static Future<Map<String, int>> getRiskSummary() async {
    final all = await getStudents();
    return {
      'HIGH': all.where((s) => s.riskLevel == 'HIGH').length,
      'MEDIUM': all.where((s) => s.riskLevel == 'MEDIUM').length,
      'LOW': all.where((s) => s.riskLevel == 'LOW').length,
      'UNPAID': all.where((s) => !s.challanSubmitted).length,
      'TOTAL': all.length,
    };
  }
}