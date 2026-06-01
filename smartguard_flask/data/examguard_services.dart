// lib/services/examguard_service.dart
// 100% Free — No API keys needed. All AI runs on your Flask server.

import 'dart:convert';
import 'package:http/http.dart' as http;

class ExamGuardService {
  // ── IMPORTANT: Change this URL based on how you run the app ──
  // Android Emulator  → http://10.0.2.2:5000
  // Real device WiFi  → http://192.168.x.x:5000  (your PC's local IP)
  // Deployed online   → https://your-app.onrender.com
  static const String _baseUrl = 'http://10.0.2.2:5000';

  static final _client = http.Client();

  // ── Internal helpers ───────────────────────────────────────────
  static Future<Map<String, dynamic>> _get(String path) async {
    final response = await _client
        .get(Uri.parse('$_baseUrl$path'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Error ${response.statusCode}: ${response.body}');
  }

  static Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    final response = await _client
        .post(
          Uri.parse('$_baseUrl$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    throw Exception('Error ${response.statusCode}: ${response.body}');
  }

  // ── Dashboard ──────────────────────────────────────────────────
  /// Returns: total_students, high_risk, medium_risk, low_risk,
  ///          unpaid_challan, total_incidents, top_5_risk_students
  static Future<Map<String, dynamic>> getDashboardSummary() =>
      _get('/api/dashboard/summary');

  // ── Students ───────────────────────────────────────────────────
  /// All students with AI risk scores. Filter by department, riskLevel, search.
  static Future<List<dynamic>> getStudents({
    String? department,
    String? riskLevel,
    String? search,
  }) async {
    String path = '/api/students';
    final params = <String, String>{};
    if (department != null) params['department'] = department;
    if (riskLevel  != null) params['risk_level']  = riskLevel;
    if (search     != null) params['search']       = search;
    if (params.isNotEmpty) {
      path += '?${params.entries
              .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
              .join('&')}';
    }
    final data = await _get(path);
    return data['students'] ?? [];
  }

  /// Full student profile + AI assessment + recommendations + incidents
  static Future<Map<String, dynamic>> getStudentDetail(String studentId) =>
      _get('/api/students/$studentId');

  /// Only risk score, level, reasons, and assessment text
  static Future<Map<String, dynamic>> getStudentRisk(String studentId) =>
      _get('/api/students/$studentId/risk');

  /// All past incidents for a student
  static Future<List<dynamic>> getStudentIncidents(String studentId) async {
    final data = await _get('/api/students/$studentId/incidents');
    return data['incidents'] ?? [];
  }

  // ── Report Incident ────────────────────────────────────────────
  /// type values: 'cheating_attempt' | 'mobile_phone_found' | 'misbehavior' | 'copied_from_peer'
  /// severity: 'LOW' | 'MEDIUM' | 'HIGH'
  /// actionTaken: 'verbal_warning' | 'written_warning' | 'phone_confiscated' | 'paper_cancelled'
  static Future<Map<String, dynamic>> reportIncident({
    required String studentId,
    required String type,
    required String exam,
    required String hall,
    required String description,
    required String invigilatorId,
    required String actionTaken,
    required String severity,
  }) =>
      _post('/api/students/$studentId/incidents', {
        'type':           type,
        'exam':           exam,
        'hall':           hall,
        'description':    description,
        'invigilator_id': invigilatorId,
        'action_taken':   actionTaken,
        'severity':       severity,
      });

  // ── Risk Engine ────────────────────────────────────────────────
  /// All students sorted by risk score (highest first)
  static Future<List<dynamic>> getAllRisks() async {
    final data = await _get('/api/risk/all');
    return data['risks'] ?? [];
  }

  /// Only HIGH risk students with full recommendations
  static Future<List<dynamic>> getHighRiskStudents() async {
    final data = await _get('/api/risk/high');
    return data['high_risk_students'] ?? [];
  }

  // ── AI Chat ────────────────────────────────────────────────────
  /// Ask anything — rule-based AI answers from student data
  /// Examples:
  ///   "Who are the high risk students?"
  ///   "Tell me about Ali Hassan"
  ///   "Who hasn't paid challan?"
  ///   "CS department summary"
  ///   "Students with cheating history"
  static Future<String> chat(String message) async {
    final data = await _post('/api/chat', {'message': message});
    return data['response'] ?? 'No response.';
  }

  // ── Challan ────────────────────────────────────────────────────
  /// Returns unpaid_students list + count + total_pending_pkr
  static Future<Map<String, dynamic>> getUnpaidChallan() =>
      _get('/api/challan/unpaid');

  // ── Exam Halls ─────────────────────────────────────────────────
  /// All halls with student count + risk breakdown (HIGH/MEDIUM/LOW counts)
  static Future<List<dynamic>> getHalls() async {
    final data = await _get('/api/halls');
    return data['halls'] ?? [];
  }

  /// Students in a specific hall: 'HALL-A' | 'HALL-B' | 'HALL-C' | 'HALL-D'
  static Future<Map<String, dynamic>> getHallStudents(String hallId) =>
      _get('/api/halls/$hallId/students');

  // ── QR Verification ────────────────────────────────────────────
  /// Called when invigilator scans a student QR code
  /// Returns: verified, eligible, student info, risk_level, alert_message
  static Future<Map<String, dynamic>> verifyStudent(String rollNo) =>
      _get('/api/verify/$rollNo');

  // ── Invigilators ───────────────────────────────────────────────
  static Future<List<dynamic>> getInvigilators() async {
    final data = await _get('/api/invigilators');
    return data['invigilators'] ?? [];
  }
}