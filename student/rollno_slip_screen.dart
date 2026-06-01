// ignore_for_file: deprecated_member_use
// lib/screens/student/rollno_slip_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_application_2/services/examguard_service.dart';

class RollNumberSlipScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  final String studentName;

  const RollNumberSlipScreen({
    super.key,
    required this.data,
    required this.studentName,
  });

  @override
  State<RollNumberSlipScreen> createState() => _RollNumberSlipScreenState();
}

class _RollNumberSlipScreenState extends State<RollNumberSlipScreen> {
  static const Color _accent = Color(0xFF6B46C1);
  static const Color _bg     = Color(0xFF0D1117);
  static const Color _card   = Color(0xFF161B27);

  bool   _loading     = true;
  bool   _isError     = false;

  // Student data from Flask
  String _rollNo      = '';
  String _name        = '';
  String _department  = '';
  String _program     = '';
  int    _semester    = 0;
  String _email       = '';
  String _contact     = '';
  bool   _challanPaid = false;
  int    _riskScore   = 0;
  String _riskLevel   = 'LOW';

  // Exam info (from local data until Firestore has it)
  String _examName    = '';
  String _examDate    = '';
  String _examHall    = '';
  String _seatNo      = '';

  // QR string — same format as challan screen so invigilator scan works
  // Format: SMARTGUARD|rollNo|challanStatus|riskLevel|name|hall|seat
  String _qrData      = '';

  // Roll → Flask ID map (same as student dashboard)
  static const Map<String, String> _rollToFlaskId = {
    '2021-CS-101': 'STU001', '2021-CS-102': 'STU002',
    '2022-EE-201': 'STU003', '2020-ME-301': 'STU004',
    '2021-CS-103': 'STU005', '2022-CS-201': 'STU006',
    '2020-EE-302': 'STU007', '2021-BBA-101': 'STU008',
    '2023-CS-101': 'STU009', '2022-BBA-202': 'STU010',
    '2021-ME-101': 'STU011', '2020-CS-303': 'STU012',
    '2022-ME-201': 'STU013', '2021-BBA-102': 'STU014',
    '2023-EE-101': 'STU015', '2020-BBA-301': 'STU016',
    '2022-CS-203': 'STU017', '2021-EE-102': 'STU018',
    '2020-ME-302': 'STU019', '2023-BBA-101': 'STU020',
    '2021-CS-104': 'STU021', '2022-EE-202': 'STU022',
    '2020-CS-304': 'STU023', '2021-ME-102': 'STU024',
    '2022-BBA-203': 'STU025',
  };

  @override
  void initState() {
    super.initState();
    // Pre-fill from passed data
    _rollNo     = widget.data['rollNo']       ?? '2021-CS-102';
    _name       = widget.studentName;
    _department = widget.data['department']   ?? 'Computer Science';
    _program    = widget.data['program']      ?? 'BS';
    _semester   = widget.data['semester']     ?? 6;
    _examName   = widget.data['upcomingExam'] ?? 'Final Term Examination';
    _examDate   = widget.data['examDate']     ?? 'May 20, 2025';
    _examHall   = widget.data['examHall']     ?? 'Hall A';
    _seatNo     = widget.data['seatNo']       ?? 'A-01';
    _loadRealData();
  }

  // ── Load from Firebase + Flask ─────────────────────────────────
  Future<void> _loadRealData() async {
    setState(() { _loading = true; _isError = false; });
    try {
      // 1. Firebase — get real roll number and profile
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        for (final col in ['students_auth', 'users']) {
          final doc = await FirebaseFirestore.instance
              .collection(col).doc(uid).get();
          if (doc.exists) {
            final d = doc.data() as Map<String, dynamic>;
            setState(() {
              _rollNo     = d['rollNo']     ?? d['roll_no'] ?? _rollNo;
              _name       = d['name']       ?? _name;
              _department = d['department'] ?? _department;
              _program    = d['program']    ?? _program;
              _email      = d['email']      ?? '';
              _contact    = d['phone']      ?? d['contact'] ?? '';
            });
            break;
          }
        }
      }

      // 2. Flask — get risk score + challan status
      final flaskId = _rollToFlaskId[_rollNo];
      if (flaskId != null) {
        final detail = await ExamGuardService.getStudentDetail(flaskId);
        setState(() {
          _riskScore  = detail['risk_score']     ?? 0;
          _riskLevel  = detail['risk_level']     ?? 'LOW';
          _challanPaid = detail['challan_submitted'] ??
              (detail['challan']?['status'] == 'paid') ?? false;
          _department = detail['department'] ?? _department;
          _program    = detail['program']    ?? _program;
          _semester   = detail['semester']   ?? _semester;
          _email      = detail['email']      ?? _email;
          _contact    = detail['contact']    ?? _contact;
        });
      }

      // 3. Build secure QR string
      // Invigilator app calls Flask /api/verify/{rollNo} when scanned
      _qrData = 'SMARTGUARD'
          '|$_rollNo'
          '|${_challanPaid ? "PAID" : "UNPAID"}'
          '|$_riskLevel'
          '|$_name'
          '|$_examHall'
          '|$_seatNo'
          '|${DateTime.now().year}';

      setState(() => _loading = false);
    } catch (e) {
      // Flask offline — use local data and build QR from it
      _qrData = 'SMARTGUARD'
          '|$_rollNo'
          '|${widget.data['challanStatus'] == 'Paid' ? "PAID" : "UNPAID"}'
          '|LOW'
          '|$_name'
          '|$_examHall'
          '|$_seatNo'
          '|${DateTime.now().year}';
      _challanPaid = widget.data['challanStatus'] == 'Paid';
      setState(() { _loading = false; _isError = true; });
    }
  }

  Color get _riskColor => _riskLevel == 'HIGH'
      ? const Color(0xFFE24B4A)
      : _riskLevel == 'MEDIUM'
          ? const Color(0xFFEF9F27)
          : const Color(0xFF3B6D11);

  // ── Build ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        title: const Text('Roll Number Slip',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadRealData,
            icon: Icon(Icons.refresh_rounded,
                color: Colors.white.withOpacity(0.4), size: 20),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(
              color: _accent, strokeWidth: 2))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                if (_isError) _offlineBanner(),
                _buildSlipCard(),
                const SizedBox(height: 20),
                _buildSaveButton(),
                const SizedBox(height: 8),
                if (!_challanPaid) _buildChallanWarning(),
                const SizedBox(height: 20),
              ]),
            ),
    );
  }

  // ── Offline banner ─────────────────────────────────────────────
  Widget _offlineBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEF9F27).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEF9F27).withOpacity(0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.wifi_off_rounded, color: Color(0xFFEF9F27), size: 14),
        const SizedBox(width: 8),
        const Expanded(child: Text('Flask offline — showing local data',
            style: TextStyle(fontSize: 11, color: Color(0xFFEF9F27)))),
      ]),
    );
  }

  // ── Main slip card ─────────────────────────────────────────────
  Widget _buildSlipCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _accent.withOpacity(0.2)),
      ),
      child: Column(children: [
        _buildSlipHeader(),
        _buildStudentInfo(),
        _buildQRSection(),
        _buildSlipFooter(),
      ]),
    );
  }

  // ── Slip header ────────────────────────────────────────────────
  Widget _buildSlipHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _accent.withOpacity(0.12),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(children: [
        Row(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
                color: _accent, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.security_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('SmartGuard AI',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                    color: Colors.white)),
            Text('Islamia University of Bahawalpur',
                style: TextStyle(fontSize: 10,
                    color: Colors.white.withOpacity(0.5))),
          ]),
          const Spacer(),
          // Live AI badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: _isError
                  ? Colors.white.withOpacity(0.05)
                  : const Color(0xFF22C55E).withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 5, height: 5,
                  decoration: BoxDecoration(
                      color: _isError
                          ? Colors.white30
                          : const Color(0xFF22C55E),
                      shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Text(_isError ? 'Offline' : 'Live AI',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600,
                      color: _isError
                          ? Colors.white30
                          : const Color(0xFF22C55E))),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        const Text('EXAMINATION ROLL NUMBER SLIP',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                color: Colors.white, letterSpacing: 1.2)),
        const SizedBox(height: 4),
        Text('Spring 2025 — Final Term',
            style: TextStyle(fontSize: 11,
                color: Colors.white.withOpacity(0.5))),
      ]),
    );
  }

  // ── Student info rows ──────────────────────────────────────────
  Widget _buildStudentInfo() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        _infoRow('Student Name',  _name),
        _div(),
        _infoRow('Roll Number',   _rollNo,
            valueColor: _accent),
        _div(),
        _infoRow('Department',    _department),
        _div(),
        _infoRow('Program',
            '$_program — Semester $_semester'),
        _div(),
        if (_email.isNotEmpty) ...[
          _infoRow('Email', _email),
          _div(),
        ],
        if (_contact.isNotEmpty) ...[
          _infoRow('Contact', _contact),
          _div(),
        ],
        _infoRow('Exam',          _examName),
        _div(),
        _infoRow('Date',          _examDate),
        _div(),
        _infoRow('Hall',          _examHall),
        _div(),
        _infoRow('Seat No.',      _seatNo),
        _div(),
        // Challan status — real from Flask
        _infoRow('Challan',
            _challanPaid ? 'Paid ✓' : 'Unpaid ✗',
            valueColor: _challanPaid
                ? const Color(0xFF3B6D11)
                : const Color(0xFFE24B4A)),
        _div(),
        // Risk level — real from Flask AI
        _infoRow('AI Risk',
            '$_riskLevel  ($_riskScore/100)',
            valueColor: _riskColor),
      ]),
    );
  }

  // ── QR section ─────────────────────────────────────────────────
  Widget _buildQRSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(children: [
        const Divider(color: Color(0xFF1E2533), height: 1),
        const SizedBox(height: 16),
        Text('Scan for Verification',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.6))),
        const SizedBox(height: 12),

        // QR code
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Stack(alignment: Alignment.center, children: [
            QrImageView(
              data: _qrData,
              version: QrVersions.auto,
              size: 160,
              backgroundColor: Colors.white,
              // Grey if challan not paid
              foregroundColor: _challanPaid
                  ? Colors.black
                  : Colors.grey.shade400,
            ),
            // Lock if unpaid
            if (!_challanPaid)
              Container(
                width: 160, height: 160,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.88),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.lock_rounded,
                      size: 36, color: Colors.red.shade400),
                  const SizedBox(height: 6),
                  Text('Pay Challan\nto Unlock',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.red.shade400)),
                ]),
              ),
          ]),
        ),

        const SizedBox(height: 10),
        Text(_rollNo, style: const TextStyle(fontSize: 13,
            fontWeight: FontWeight.w700, color: _accent, letterSpacing: 0.5)),
        const SizedBox(height: 4),

        // What the QR contains
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(children: [
            Text('QR contains: Roll No · Challan Status · AI Risk Level',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10,
                    color: Colors.white.withOpacity(0.35))),
            const SizedBox(height: 3),
            Text('Invigilator scans → Flask verifies eligibility instantly',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10,
                    color: Colors.white.withOpacity(0.25))),
          ]),
        ),
      ]),
    );
  }

  // ── Slip footer ────────────────────────────────────────────────
  Widget _buildSlipFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1117),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(children: [
        Icon(Icons.info_outline_rounded, size: 13,
            color: Colors.white.withOpacity(0.25)),
        const SizedBox(width: 8),
        Expanded(child: Text(
          'System-generated slip. Present QR at exam hall entrance. '
          'Challan must be paid for entry.',
          style: TextStyle(fontSize: 10,
              color: Colors.white.withOpacity(0.25), height: 1.4),
        )),
      ]),
    );
  }

  // ── Save button ────────────────────────────────────────────────
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity, height: 52,
      child: ElevatedButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Take a screenshot to save your slip'),
              backgroundColor: _accent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          );
        },
        icon: const Icon(Icons.download_rounded, size: 18),
        label: const Text('Save Slip',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        style: ElevatedButton.styleFrom(
          backgroundColor: _accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
      ),
    );
  }

  // ── Challan warning banner ─────────────────────────────────────
  Widget _buildChallanWarning() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE24B4A).withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: const Color(0xFFE24B4A).withOpacity(0.25)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.warning_amber_rounded,
            color: Color(0xFFE24B4A), size: 18),
        const SizedBox(width: 10),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Challan Not Paid',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                  color: Color(0xFFE24B4A))),
          const SizedBox(height: 3),
          Text('Your QR code is locked. Pay your challan and '
              'the QR will unlock automatically after admin verification.',
              style: TextStyle(fontSize: 11,
                  color: Colors.white.withOpacity(0.5), height: 1.4)),
        ])),
      ]),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────
  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12,
              color: Colors.white.withOpacity(0.4))),
          Flexible(child: Text(value,
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                  color: valueColor ?? Colors.white))),
        ],
      ),
    );
  }

  Widget _div() => Divider(
      color: Colors.white.withOpacity(0.06), height: 1, thickness: 0.5);
}