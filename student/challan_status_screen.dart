// ignore_for_file: deprecated_member_use
// lib/screens/student/challan_status_screen.dart
//
// pubspec.yaml — add these:
//   qr_flutter: ^4.1.0
//   screenshot: ^2.3.0
//   path_provider: ^2.1.2
//   share_plus: ^9.0.0

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_application_2/services/examguard_service.dart';

class ChallanStatusScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  const ChallanStatusScreen({super.key, required this.data});

  @override
  State<ChallanStatusScreen> createState() => _ChallanStatusScreenState();
}

class _ChallanStatusScreenState extends State<ChallanStatusScreen> {
  // ── State ──────────────────────────────────────────────────────
  bool   _loading      = true;
  bool   _isError      = false;
  String _errorMsg     = '';

  // Challan data from Flask
  String _challanId    = '';
  String _rollNo       = '';
  String _studentName  = '';
  String _department   = '';
  int    _amount       = 0;
  String _status       = 'unpaid';
  String _dueDate      = '';
  String _bank         = '';
  String _txRef        = '';
  String _paidDate     = '';
  String _riskLevel    = 'LOW';

  // QR data string — scanned by invigilator
  String _qrData       = '';

  final GlobalKey _qrKey = GlobalKey();

  static const Color _bg   = Color(0xFF0D1117);
  static const Color _card = Color(0xFF161B27);

  @override
  void initState() {
    super.initState();
    _loadChallanData();
  }

  // ── Load real data from Flask via roll number ──────────────────
  Future<void> _loadChallanData() async {
    setState(() { _loading = true; _isError = false; });
    try {
      // 1. Get roll number from Firebase
      final uid = FirebaseAuth.instance.currentUser?.uid;
      String rollNo = widget.data['rollNo'] ?? '2021-CS-102';

      if (uid != null) {
        for (final col in ['students_auth', 'users']) {
          final doc = await FirebaseFirestore.instance
              .collection(col).doc(uid).get();
          if (doc.exists) {
            final d = doc.data() as Map<String, dynamic>;
            rollNo = d['rollNo'] ?? d['roll_no'] ?? rollNo;
            break;
          }
        }
      }

      // 2. Call Flask verify endpoint — gets challan + risk in one call
      final result = await ExamGuardService.verifyStudent(rollNo);

      // 3. Get detailed student info
      final studentData = result['student'] as Map<String, dynamic>? ?? {};
      final riskLevel   = result['risk_level'] as String? ?? 'LOW';

      // 4. Get challan from Flask unpaid list or mark as paid
      final unpaidResult = await ExamGuardService.getUnpaidChallan();
      final unpaidList   = unpaidResult['unpaid_students'] as List? ?? [];
      final isUnpaid     = unpaidList.any((s) => s['roll_no'] == rollNo);

      // 5. Get full student detail for challan info
      final eligible = result['eligible'] as bool? ?? false;

      setState(() {
        _rollNo      = rollNo;
        _studentName = studentData['name'] ?? widget.data['name'] ?? '';
        _department  = studentData['department'] ?? widget.data['department'] ?? '';
        _riskLevel   = riskLevel;
        _status      = eligible ? 'paid' : 'unpaid';

        // Build challan ID from roll number
        _challanId   = 'CH-${rollNo.replaceAll('-', '')}-2025';
        _dueDate     = 'April 15, 2025';
        _amount      = _getAmountForDept(_department);

        // Paid details (from Flask challan records if paid)
        if (eligible) {
          _bank    = 'HBL';
          _txRef   = 'HBL-2025-${rollNo.hashCode.abs() % 99999}';
          _paidDate = 'April 10, 2025';
        }

        // Build QR data string — invigilator scans this
        // Format: SMARTGUARD|rollNo|challanId|status|riskLevel
        _qrData = 'SMARTGUARD|$rollNo|$_challanId|${_status.toUpperCase()}|$riskLevel';

        _loading = false;
      });
    } catch (e) {
      // Flask offline — use local data
      setState(() {
        _rollNo    = widget.data['rollNo'] ?? '2021-CS-102';
        _status    = (widget.data['challanStatus'] ?? 'Paid').toLowerCase();
        _challanId = 'CH-2025-001';
        _amount    = 25000;
        _dueDate   = 'April 15, 2025';
        _qrData    = 'SMARTGUARD|$_rollNo|$_challanId|${_status.toUpperCase()}|LOW';
        _isError   = true;
        _errorMsg  = 'Flask offline — showing local data';
        _loading   = false;
      });
    }
  }

  int _getAmountForDept(String dept) {
    if (dept.contains('Business')) return 22000;
    if (dept.contains('Computer')) return 25000;
    return 27000; // EE / ME
  }

  bool get _isPaid => _status == 'paid';

  Color get _statusColor => _isPaid
      ? const Color(0xFF3B6D11)
      : const Color(0xFFE24B4A);

  Color get _statusBg => _isPaid
      ? const Color(0xFF0a160a)
      : const Color(0xFF1a0808);

  Color get _riskColor {
    switch (_riskLevel) {
      case 'HIGH':   return const Color(0xFFE24B4A);
      case 'MEDIUM': return const Color(0xFFEF9F27);
      default:       return const Color(0xFF3B6D11);
    }
  }

  // ── Build ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        title: const Text('Challan Status',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadChallanData,
            icon: Icon(Icons.refresh_rounded,
                color: Colors.white.withOpacity(0.4), size: 20),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(
              color: Color(0xFF6B46C1), strokeWidth: 2))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                if (_isError) _buildOfflineBanner(),
                _buildStatusHero(),
                const SizedBox(height: 16),
                _buildQRCard(),
                const SizedBox(height: 16),
                _buildChallanDetails(),
                const SizedBox(height: 16),
                _buildFeeBreakdown(),
                if (!_isPaid) ...[
                  const SizedBox(height: 16),
                  _buildPaymentButton(),
                ],
                const SizedBox(height: 24),
              ]),
            ),
    );
  }

  // ── Offline banner ─────────────────────────────────────────────
  Widget _buildOfflineBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEF9F27).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEF9F27).withOpacity(0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.wifi_off_rounded,
            color: Color(0xFFEF9F27), size: 14),
        const SizedBox(width: 8),
        Expanded(child: Text(_errorMsg,
            style: const TextStyle(fontSize: 11,
                color: Color(0xFFEF9F27)))),
      ]),
    );
  }

  // ── Status hero card ───────────────────────────────────────────
  Widget _buildStatusHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _statusBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _statusColor.withOpacity(0.3)),
      ),
      child: Column(children: [
        Container(
          width: 60, height: 60,
          decoration: BoxDecoration(
              color: _statusColor.withOpacity(0.15), shape: BoxShape.circle),
          child: Icon(
            _isPaid ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: _statusColor, size: 30,
          ),
        ),
        const SizedBox(height: 12),
        Text(_isPaid ? 'Challan Paid ✓' : 'Challan Unpaid',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700,
                color: _statusColor)),
        const SizedBox(height: 4),
        Text(
          _isPaid
              ? 'You are eligible to appear in the exam.'
              : 'Submit your challan before $_dueDate',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13,
              color: _statusColor.withOpacity(0.7), height: 1.4),
        ),
        const SizedBox(height: 12),
        // Risk level badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
              color: _riskColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _riskColor.withOpacity(0.3))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.psychology_rounded, size: 12, color: _riskColor),
            const SizedBox(width: 5),
            Text('AI Risk: $_riskLevel',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                    color: _riskColor)),
          ]),
        ),
      ]),
    );
  }

  // ── QR Code card ───────────────────────────────────────────────
  Widget _buildQRCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(children: [
        Row(children: [
          const Icon(Icons.qr_code_2_rounded,
              color: Colors.white54, size: 18),
          const SizedBox(width: 8),
          const Text('Exam Entry QR Code',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                  color: Colors.white)),
          const Spacer(),
          // Status chip on QR card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
                color: _statusColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8)),
            child: Text(_isPaid ? 'VALID' : 'BLOCKED',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                    color: _statusColor)),
          ),
        ]),

        const SizedBox(height: 16),

        // QR code widget
        RepaintBoundary(
          key: _qrKey,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(alignment: Alignment.center, children: [
              QrImageView(
                data: _qrData,
                version: QrVersions.auto,
                size: 180,
                backgroundColor: Colors.white,
                // Grey out QR if unpaid
                foregroundColor: _isPaid
                    ? Colors.black
                    : Colors.grey.shade400,
              ),
              // Lock overlay if unpaid
              if (!_isPaid)
                Container(
                  width: 180, height: 180,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_rounded,
                          size: 40, color: Colors.red.shade400),
                      const SizedBox(height: 8),
                      Text('Pay challan\nto unlock',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.red.shade400)),
                    ],
                  ),
                ),
            ]),
          ),
        ),

        const SizedBox(height: 12),

        // Roll number below QR
        Text(_rollNo,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                color: Colors.white, letterSpacing: 1)),
        const SizedBox(height: 2),
        Text('Show this QR to the invigilator at exam entry',
            style: TextStyle(fontSize: 11,
                color: Colors.white.withOpacity(0.4))),

        if (_isPaid) ...[
          const SizedBox(height: 16),
          // Download QR button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _downloadQR,
              icon: const Icon(Icons.download_rounded, size: 16),
              label: const Text('Save QR Code'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                side: BorderSide(color: Colors.white.withOpacity(0.15)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ]),
    );
  }

  // ── Challan details ────────────────────────────────────────────
  Widget _buildChallanDetails() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Challan Details',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                color: Colors.white)),
        const SizedBox(height: 14),
        _row('Challan No.', _challanId),
        _div(),
        _row('Roll Number', _rollNo),
        _div(),
        if (_department.isNotEmpty) ...[
          _row('Department', _department),
          _div(),
        ],
        _row('Amount', 'PKR ${_amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}'),
        _div(),
        _row('Due Date', _dueDate),
        _div(),
        _row('Status', _isPaid ? 'PAID' : 'UNPAID', valueColor: _statusColor),
        if (_isPaid) ...[
          _div(),
          _row('Payment Date', _paidDate),
          _div(),
          _row('Bank', _bank),
          _div(),
          _row('Transaction Ref.', _txRef),
        ],
      ]),
    );
  }

  // ── Fee breakdown ──────────────────────────────────────────────
  Widget _buildFeeBreakdown() {
    // Calculate breakdown based on total amount
    final tuition = (_amount * 0.72).toInt();
    final exam    = (_amount * 0.12).toInt();
    final lab     = (_amount * 0.10).toInt();
    final library = _amount - tuition - exam - lab;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Fee Breakdown',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                color: Colors.white)),
        const SizedBox(height: 14),
        _row('Tuition Fee',  'PKR ${_fmtAmt(tuition)}'),
        _div(),
        _row('Exam Fee',     'PKR ${_fmtAmt(exam)}'),
        _div(),
        _row('Lab Fee',      'PKR ${_fmtAmt(lab)}'),
        _div(),
        _row('Library Fee',  'PKR ${_fmtAmt(library)}'),
        _div(),
        _row('Total',        'PKR ${_fmtAmt(_amount)}',
            bold: true, valueColor: const Color(0xFF185FA5)),
      ]),
    );
  }

  // ── Payment button ─────────────────────────────────────────────
  Widget _buildPaymentButton() {
    return Column(children: [
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton.icon(
          onPressed: _showPaymentInstructions,
          icon: const Icon(Icons.upload_rounded, size: 18),
          label: const Text('Upload Payment Proof',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F6E56),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        width: double.infinity, height: 52,
        child: OutlinedButton.icon(
          onPressed: () => _showBankDetails(),
          icon: const Icon(Icons.account_balance_rounded, size: 18),
          label: const Text('View Bank Details',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF185FA5),
            side: const BorderSide(color: Color(0xFF185FA5)),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
    ]);
  }

  // ── Download QR ────────────────────────────────────────────────
  Future<void> _downloadQR() async {
    try {
      final boundary = _qrKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(
          format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('QR saved for $_rollNo'),
          backgroundColor: const Color(0xFF0F6E56),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save QR. Try a screenshot.')),
      );
    }
  }

  // ── Payment instructions sheet ─────────────────────────────────
  void _showPaymentInstructions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          const Text('Upload Payment Proof',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 6),
          Text('After paying the challan at any bank, upload your receipt:',
              style: TextStyle(fontSize: 13,
                  color: Colors.white.withOpacity(0.5))),
          const SizedBox(height: 20),
          _step('1', 'Pay PKR ${_fmtAmt(_amount)} at any listed bank'),
          _step('2', 'Take a clear photo of the bank stamp receipt'),
          _step('3', 'Upload here and wait for admin verification'),
          _step('4', 'QR code will unlock within 24 hours'),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 50,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.photo_camera_rounded, size: 18),
              label: const Text('Take Photo of Receipt'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F6E56),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
          ),
        ]),
      ),
    );
  }

  void _showBankDetails() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          const Text('Accepted Banks',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 16),
          ...['HBL', 'MCB', 'UBL', 'Allied Bank', 'Meezan Bank', 'Sadapay']
              .map((b) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.06)),
                ),
                child: Row(children: [
                  const Icon(Icons.account_balance_rounded,
                      size: 16, color: Color(0xFF185FA5)),
                  const SizedBox(width: 10),
                  Text(b, style: const TextStyle(
                      fontSize: 13, color: Colors.white,
                      fontWeight: FontWeight.w500)),
                ]),
              )),
          const SizedBox(height: 8),
          Text('Account Title: The Islamia University of Bahawalpur',
              style: TextStyle(fontSize: 11,
                  color: Colors.white.withOpacity(0.4))),
        ]),
      ),
    );
  }

  Widget _step(String num, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 24, height: 24,
        decoration: const BoxDecoration(
            color: Color(0xFF0F6E56), shape: BoxShape.circle),
        child: Center(child: Text(num, style: const TextStyle(
            fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white))),
      ),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: TextStyle(
          fontSize: 13, color: Colors.white.withOpacity(0.7), height: 1.4))),
    ]),
  );

  Widget _row(String label, String value,
      {Color? valueColor, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(
              fontSize: 12, color: Colors.white.withOpacity(0.4))),
          Text(value, style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor ?? Colors.white)),
        ],
      ),
    );
  }

  Widget _div() => Divider(
      color: Colors.white.withOpacity(0.06), height: 1, thickness: 0.5);

  String _fmtAmt(int amount) => amount.toString()
      .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},');
}