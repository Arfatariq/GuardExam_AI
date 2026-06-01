

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MonitorExamsScreen extends StatelessWidget {
  const MonitorExamsScreen({super.key});

  static const _bg     = Color(0xFF0D1117);
  static const _card   = Color(0xFF161B27);
  static const _blue   = Color(0xFF185FA5);
  static const _green  = Color(0xFF0F6E56);
  static const _red    = Color(0xFFE24B4A);
  static const _orange = Color(0xFFEF9F27);

  // ── Add / Edit exam ────────────────────────────────────────────
  static Future<void> _showExamSheet(
    BuildContext context, {
    String? docId,
    Map<String, dynamic>? existing,
  }) async {
    final subjectCtrl  = TextEditingController(text: existing?['subject']  ?? '');
    final roomCtrl     = TextEditingController(text: existing?['room']     ?? '');
    final hallCtrl     = TextEditingController(text: existing?['hall']     ?? '');
    final dateCtrl     = TextEditingController(text: existing?['date']     ?? '');
    final timeCtrl     = TextEditingController(text: existing?['time']     ?? '');
    final formKey      = GlobalKey<FormState>();
    String status      = existing?['status'] ?? 'Upcoming';
    bool saving        = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161B27),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                // Handle
                Center(child: Container(width: 40, height: 4,
                    decoration: BoxDecoration(color: Colors.white24,
                        borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),

                Text(docId == null ? 'Add Exam' : 'Edit Exam',
                    style: const TextStyle(fontSize: 17,
                        fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 20),

                _SheetField(ctrl: subjectCtrl, label: 'Subject / Exam Name',
                    icon: Icons.school_outlined,
                    validator: (v) => v!.trim().isEmpty ? 'Required' : null),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _SheetField(ctrl: roomCtrl,
                      label: 'Room No.', icon: Icons.meeting_room_outlined,
                      validator: (v) => v!.trim().isEmpty ? 'Required' : null)),
                  const SizedBox(width: 10),
                  Expanded(child: _SheetField(ctrl: hallCtrl,
                      label: 'Hall', icon: Icons.domain_outlined,
                      validator: (v) => v!.trim().isEmpty ? 'Required' : null)),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _SheetField(ctrl: dateCtrl,
                      label: 'Date', icon: Icons.calendar_today_outlined,
                      hint: 'May 20, 2025',
                      validator: (v) => v!.trim().isEmpty ? 'Required' : null)),
                  const SizedBox(width: 10),
                  Expanded(child: _SheetField(ctrl: timeCtrl,
                      label: 'Time', icon: Icons.access_time_rounded,
                      hint: '10:00 AM',
                      validator: (v) => v!.trim().isEmpty ? 'Required' : null)),
                ]),
                const SizedBox(height: 14),

                // Status selector
                Text('Status', style: TextStyle(fontSize: 12,
                    color: Colors.white.withOpacity(0.45),
                    fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Row(children: [
                  for (final s in ['Upcoming', 'Active', 'Completed'])
                    Expanded(child: Padding(
                      padding: EdgeInsets.only(right: s != 'Completed' ? 8 : 0),
                      child: GestureDetector(
                        onTap: () => setModal(() => status = s),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: status == s
                                ? _statusColor(s).withOpacity(0.12)
                                : const Color(0xFF0D1117),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: status == s
                                    ? _statusColor(s).withOpacity(0.4)
                                    : Colors.white.withOpacity(0.06)),
                          ),
                          child: Center(child: Text(s,
                              style: TextStyle(fontSize: 11,
                                  fontWeight: status == s
                                      ? FontWeight.w700 : FontWeight.w400,
                                  color: status == s
                                      ? _statusColor(s) : Colors.white38))),
                        ),
                      ),
                    )),
                ]),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    onPressed: saving ? null : () async {
                      if (!formKey.currentState!.validate()) return;
                      setModal(() => saving = true);
                      try {
                        final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
                        final payload = {
                          'subject':   subjectCtrl.text.trim(),
                          'room':      roomCtrl.text.trim(),
                          'hall':      hallCtrl.text.trim(),
                          'date':      dateCtrl.text.trim(),
                          'time':      timeCtrl.text.trim(),
                          'status':    status,
                          'postedBy':  'Admin',
                          'adminId':   uid,
                          'updatedAt': FieldValue.serverTimestamp(),
                        };
                        if (docId == null) {
                          payload['createdAt'] = FieldValue.serverTimestamp();
                          await FirebaseFirestore.instance
                              .collection('exams').add(payload);
                        } else {
                          await FirebaseFirestore.instance
                              .collection('exams').doc(docId).update(payload);
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        setModal(() => saving = false);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _blue,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: saving
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : Text(docId == null ? 'Add Exam' : 'Save Changes',
                            style: const TextStyle(fontSize: 15,
                                fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  static Color _statusColor(String status) {
    switch (status) {
      case 'Active':    return const Color(0xFF0F6E56);
      case 'Completed': return const Color(0xFF185FA5);
      default:          return const Color(0xFFEF9F27);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        title: const Text('Monitor Exams',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showExamSheet(context),
        backgroundColor: _blue,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Exam',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('exams')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(
                color: _blue, strokeWidth: 2));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}',
                style: TextStyle(color: Colors.white.withOpacity(0.5))));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.assignment_outlined,
                    size: 52, color: Colors.white.withOpacity(0.1)),
                const SizedBox(height: 16),
                const Text('No exams added yet',
                    style: TextStyle(fontSize: 15,
                        fontWeight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 6),
                Text('Tap + Add Exam to post one',
                    style: TextStyle(fontSize: 12,
                        color: Colors.white.withOpacity(0.35))),
              ],
            ));
          }

          // Summary counts
          final active    = docs.where((d) =>
              (d.data() as Map)['status'] == 'Active').length;
          final upcoming  = docs.where((d) =>
              (d.data() as Map)['status'] == 'Upcoming').length;
          final completed = docs.where((d) =>
              (d.data() as Map)['status'] == 'Completed').length;

          return Column(children: [
            // Summary bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(children: [
                _SummaryChip('${docs.length}', 'Total', Colors.white54),
                const SizedBox(width: 8),
                _SummaryChip('$upcoming', 'Upcoming', _orange),
                const SizedBox(width: 8),
                _SummaryChip('$active', 'Active', _green),
                const SizedBox(width: 8),
                _SummaryChip('$completed', 'Done', _blue),
              ]),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final data  = docs[i].data() as Map<String, dynamic>;
                  final docId = docs[i].id;
                  final status = data['status'] as String? ?? 'Upcoming';
                  final color  = _statusColor(status);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.2)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left colour strip
                        Container(width: 4,
                            decoration: BoxDecoration(color: color,
                                borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    bottomLeft: Radius.circular(16)))),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              // Subject + status badge
                              Row(children: [
                                Expanded(child: Text(
                                    data['subject'] ?? '',
                                    style: const TextStyle(fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white))),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                      color: color.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(8)),
                                  child: Text(status,
                                      style: TextStyle(fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: color)),
                                ),
                              ]),
                              const SizedBox(height: 10),
                              // Info row
                              Wrap(spacing: 16, runSpacing: 6, children: [
                                _InfoChip(Icons.meeting_room_outlined,
                                    data['room'] ?? ''),
                                _InfoChip(Icons.domain_outlined,
                                    data['hall'] ?? ''),
                                _InfoChip(Icons.calendar_today_outlined,
                                    data['date'] ?? ''),
                                _InfoChip(Icons.access_time_rounded,
                                    data['time'] ?? ''),
                              ]),
                              const SizedBox(height: 12),
                              // Actions row
                              Row(children: [
                                Text('Posted by ${data['postedBy'] ?? 'Admin'}',
                                    style: TextStyle(fontSize: 10,
                                        color: Colors.white.withOpacity(0.3))),
                                const Spacer(),
                                // Change status
                                GestureDetector(
                                  onTap: () => _showExamSheet(context,
                                      docId: docId, existing: data),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                        color: _blue.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8)),
                                    child: const Text('Edit',
                                        style: TextStyle(fontSize: 11,
                                            color: _blue,
                                            fontWeight: FontWeight.w600)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Delete
                                GestureDetector(
                                  onTap: () => _confirmDelete(context, docId),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                        color: _red.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8)),
                                    child: const Text('Delete',
                                        style: TextStyle(fontSize: 11,
                                            color: _red,
                                            fontWeight: FontWeight.w600)),
                                  ),
                                ),
                              ]),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ]);
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF161B27),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Exam',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        content: Text('This exam will be removed from invigilator view.',
            style: TextStyle(color: Colors.white.withOpacity(0.5),
                fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: Colors.white.withOpacity(0.4))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseFirestore.instance
                  .collection('exams').doc(docId).delete();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE24B4A),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ── Small reusable widgets ─────────────────────────────────────────
class _SummaryChip extends StatelessWidget {
  final String count, label;
  final Color color;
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoChip(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 12, color: Colors.white38),
      const SizedBox(width: 4),
      Text(text, style: TextStyle(fontSize: 11,
          color: Colors.white.withOpacity(0.55))),
    ]);
  }
}

class _SheetField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final String? hint;
  final String? Function(String?)? validator;

  const _SheetField({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.hint,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      validator: validator,
      style: const TextStyle(fontSize: 13, color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(fontSize: 12,
            color: Colors.white.withOpacity(0.4)),
        hintStyle: TextStyle(fontSize: 12,
            color: Colors.white.withOpacity(0.2)),
        prefixIcon: Icon(icon, size: 16,
            color: const Color(0xFF185FA5).withOpacity(0.7)),
        filled: true,
        fillColor: const Color(0xFF0D1117),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.06))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.06))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
                color: Color(0xFF185FA5), width: 1.2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
                color: Color(0xFFE24B4A), width: 1)),
        errorStyle: const TextStyle(fontSize: 10,
            color: Color(0xFFE24B4A)),
      ),
    );
  }
}