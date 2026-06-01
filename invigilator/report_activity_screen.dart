// ignore_for_file: deprecated_member_use
// lib/screens/invigilator/report_activity_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_2/services/report_screen_services.dart';


class ReportActivityScreen extends StatefulWidget {
  const ReportActivityScreen({super.key});

  @override
  State<ReportActivityScreen> createState() => _ReportActivityScreenState();
}

class _ReportActivityScreenState extends State<ReportActivityScreen> {
  // ── Form ───────────────────────────────────────────────────────
  final _formKey     = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _rollCtrl    = TextEditingController();
  final _examCtrl    = TextEditingController();
  final _hallCtrl    = TextEditingController();
  final _descCtrl    = TextEditingController();

  String _type       = 'cheating_attempt';
  String _severity   = 'HIGH';
  String _action     = 'verbal_warning';
  bool   _submitting = false;

  // ── Constants ──────────────────────────────────────────────────
  static const _bg     = Color(0xFF0D1117);
  static const _card   = Color(0xFF161B27);
  static const _border = Color(0xFF1E2533);
  static const _orange = Color(0xFFEF9F27);
  static const _red    = Color(0xFFE24B4A);
  static const _green  = Color(0xFF0F6E56);

  static const _types = {
    'cheating_attempt':   'Cheating Attempt',
    'mobile_phone_found': 'Phone Found',
    'misbehavior':        'Misbehavior',
    'copied_from_peer':   'Copied from Peer',
  };

  static const _actions = {
    'verbal_warning':    'Verbal Warning',
    'written_warning':   'Written Warning',
    'phone_confiscated': 'Phone Confiscated',
    'paper_cancelled':   'Paper Cancelled',
    'dm_notified':       'DM Notified',
  };

  @override
  void dispose() {
    _nameCtrl.dispose();
    _rollCtrl.dispose();
    _examCtrl.dispose();
    _hallCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ── Submit ─────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'unknown';
      await ReportService.submit(
        invigilatorId: uid,
        studentName:   _nameCtrl.text.trim(),
        rollNo:        _rollCtrl.text.trim(),
        exam:          _examCtrl.text.trim(),
        hall:          _hallCtrl.text.trim(),
        type:          _type,
        severity:      _severity,
        actionTaken:   _action,
        description:   _descCtrl.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Report submitted successfully'),
        backgroundColor: _green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed: $e'),
        backgroundColor: _red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    } finally {
      if (mounted) setState(() => _submitting = false);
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
        title: const Text('Report Activity',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Info banner ──────────────────────────────────
              _Banner(
                color: _orange,
                icon: Icons.info_outline_rounded,
                text: 'This report will be saved to Firebase and '
                    'shared with the admin dashboard.',
              ),
              const SizedBox(height: 20),

              // ── Student info ─────────────────────────────────
              _label('Student Information'),
              const SizedBox(height: 10),
              _field(_nameCtrl, 'Student Name', Icons.person_outline_rounded,
                  validator: (v) => v!.trim().isEmpty ? 'Required' : null),
              const SizedBox(height: 10),
              _field(_rollCtrl, 'Roll Number', Icons.badge_outlined,
                  hint: 'e.g. 2021-CS-102',
                  validator: (v) => v!.trim().isEmpty ? 'Required' : null),

              const SizedBox(height: 20),

              // ── Exam info ────────────────────────────────────
              _label('Exam Information'),
              const SizedBox(height: 10),
              _field(_examCtrl, 'Exam Name', Icons.school_outlined,
                  hint: 'e.g. Data Structures Final',
                  validator: (v) => v!.trim().isEmpty ? 'Required' : null),
              const SizedBox(height: 10),
              _field(_hallCtrl, 'Hall / Room', Icons.meeting_room_outlined,
                  hint: 'e.g. Hall A',
                  validator: (v) => v!.trim().isEmpty ? 'Required' : null),

              const SizedBox(height: 20),

              // ── Incident type ────────────────────────────────
              _label('Incident Type'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _types.entries.map((e) {
                  final sel = _type == e.key;
                  return GestureDetector(
                    onTap: () => setState(() => _type = e.key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: sel ? _red.withOpacity(0.12) : _card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: sel
                                ? _red.withOpacity(0.4)
                                : Colors.white.withOpacity(0.06)),
                      ),
                      child: Text(e.value,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: sel
                                  ? FontWeight.w700 : FontWeight.w400,
                              color: sel ? _red : Colors.white54)),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // ── Severity ─────────────────────────────────────
              _label('Severity'),
              const SizedBox(height: 10),
              Row(children: [
                _severityChip('LOW',    _green),
                const SizedBox(width: 8),
                _severityChip('MEDIUM', _orange),
                const SizedBox(width: 8),
                _severityChip('HIGH',   _red),
              ]),

              const SizedBox(height: 20),

              // ── Action taken ─────────────────────────────────
              _label('Action Taken'),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _action,
                    isExpanded: true,
                    dropdownColor: _card,
                    icon: Icon(Icons.expand_more_rounded,
                        color: Colors.white.withOpacity(0.4), size: 20),
                    items: _actions.entries.map((e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value,
                          style: const TextStyle(
                              fontSize: 13, color: Colors.white)),
                    )).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _action = v);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Description ──────────────────────────────────
              _label('Description'),
              const SizedBox(height: 10),
              _field(_descCtrl, 'Describe what happened...',
                  Icons.notes_rounded,
                  maxLines: 5,
                  validator: (v) => v!.trim().length < 10
                      ? 'Please add more detail' : null),

              const SizedBox(height: 28),

              // ── Submit ───────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orange,
                    disabledBackgroundColor: _orange.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _submitting
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('Submit Report',
                          style: TextStyle(fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── Small helpers ──────────────────────────────────────────────
  Widget _label(String text) => Text(text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
          color: Colors.white));

  Widget _severityChip(String level, Color color) => Expanded(
    child: GestureDetector(
      onTap: () => setState(() => _severity = level),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: _severity == level
              ? color.withOpacity(0.12) : _card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: _severity == level
                  ? color.withOpacity(0.4)
                  : Colors.white.withOpacity(0.06)),
        ),
        child: Center(child: Text(level,
            style: TextStyle(
                fontSize: 12,
                fontWeight: _severity == level
                    ? FontWeight.w700 : FontWeight.w400,
                color: _severity == level ? color : Colors.white38))),
      ),
    ),
  );

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller:  ctrl,
      maxLines:    maxLines,
      validator:   validator,
      style: const TextStyle(fontSize: 14, color: Colors.white),
      decoration: InputDecoration(
        labelText:  label,
        hintText:   hint,
        labelStyle: TextStyle(fontSize: 12,
            color: Colors.white.withOpacity(0.4)),
        hintStyle: TextStyle(fontSize: 13,
            color: Colors.white.withOpacity(0.2)),
        prefixIcon: Icon(icon, size: 18,
            color: _orange.withOpacity(0.7)),
        filled:     true,
        fillColor:  _card,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.06))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.06))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _orange, width: 1.2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _red, width: 1)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _red, width: 1.2)),
        errorStyle: const TextStyle(fontSize: 11, color: _red),
      ),
    );
  }
}

// ── Banner widget ──────────────────────────────────────────────────
class _Banner extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String text;

  const _Banner({
    required this.color,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 15),
        const SizedBox(width: 8),
        Expanded(child: Text(text,
            style: TextStyle(fontSize: 12,
                color: Colors.white.withOpacity(0.55), height: 1.5))),
      ]),
    );
  }
}