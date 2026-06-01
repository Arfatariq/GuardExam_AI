// ignore_for_file: deprecated_member_use
// lib/screens/dashboards/assign_invigilator_screen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AssignInvigilatorScreen extends StatefulWidget {
  const AssignInvigilatorScreen({super.key});

  @override
  State<AssignInvigilatorScreen> createState() =>
      _AssignInvigilatorScreenState();
}

class _AssignInvigilatorScreenState extends State<AssignInvigilatorScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _examCtrl = TextEditingController();
  final _hallCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();

  String? _selectedInvigilatorId;
  String? _selectedInvigilatorName;
  bool    _submitting = false;

  // Cached invigilator list loaded once on init
  List<Map<String, dynamic>> _invigilators = [];
  bool _loadingInvigilators = true;

  static const _bg     = Color(0xFF0D1117);
  static const _card   = Color(0xFF161B27);
  static const _border = Color(0xFF1E2533);
  static const _blue   = Color(0xFF185FA5);
  static const _green  = Color(0xFF0F6E56);
  static const _red    = Color(0xFFE24B4A);

  @override
  void initState() {
    super.initState();
    _loadInvigilators();
  }

  @override
  void dispose() {
    _examCtrl.dispose();
    _hallCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  // ── Load invigilators from ALL possible collections ────────────
  Future<void> _loadInvigilators() async {
    setState(() => _loadingInvigilators = true);
    try {
      final List<Map<String, dynamic>> result = [];
      final Set<String> seen = {};

      // 1. users collection — role == 'invigilator' (lowercase)
      final snap1 = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'Invigilator')
          .get();
      for (final doc in snap1.docs) {
        if (seen.add(doc.id)) {
          result.add({'uid': doc.id, ...doc.data()});
        }
      }

      // 2. users collection — role == 'Invigilator' (capitalised)
      final snap2 = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'Invigilator')
          .get();
      for (final doc in snap2.docs) {
        if (seen.add(doc.id)) {
          result.add({'uid': doc.id, ...doc.data()});
        }
      }

      // 3. dedicated invigilators collection
      final snap3 = await FirebaseFirestore.instance
          .collection('invigilators')
          .get();
      for (final doc in snap3.docs) {
        if (seen.add(doc.id)) {
          result.add({'uid': doc.id, ...doc.data()});
        }
      }

      if (mounted) {
        setState(() {
          _invigilators          = result;
          _loadingInvigilators   = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingInvigilators = false);
    }
  }

  // ── Submit assignment ──────────────────────────────────────────
  Future<void> _assign() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedInvigilatorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Please select an invigilator'),
        backgroundColor: _red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }
    setState(() => _submitting = true);
    try {
      final adminId = FirebaseAuth.instance.currentUser?.uid ?? '';
      await FirebaseFirestore.instance.collection('assignments').add({
        'examName':          _examCtrl.text.trim(),
        'hall':              _hallCtrl.text.trim(),
        'date':              _dateCtrl.text.trim(),
        'time':              _timeCtrl.text.trim(),
        'invigilatorId':     _selectedInvigilatorId,
        'invigilatorName':   _selectedInvigilatorName,
        'assignedByAdminId': adminId,
        'status':            'Assigned',
        'createdAt':         FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('$_selectedInvigilatorName assigned successfully'),
        backgroundColor: _green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      _examCtrl.clear();
      _hallCtrl.clear();
      _dateCtrl.clear();
      _timeCtrl.clear();
      setState(() {
        _selectedInvigilatorId   = null;
        _selectedInvigilatorName = null;
      });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Assign Invigilator',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
        actions: [
          // Refresh invigilator list
          IconButton(
            icon: Icon(Icons.refresh_rounded,
                color: Colors.white.withOpacity(0.4), size: 20),
            onPressed: _loadInvigilators,
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel('Exam Details'),
                    const SizedBox(height: 12),
                    _field(_examCtrl, 'Exam / Subject',
                        Icons.school_outlined,
                        hint: 'e.g. Data Structures Final',
                        validator: (v) =>
                            v!.trim().isEmpty ? 'Required' : null),
                    const SizedBox(height: 10),
                    _field(_hallCtrl, 'Hall / Room',
                        Icons.domain_outlined,
                        hint: 'e.g. Hall A',
                        validator: (v) =>
                            v!.trim().isEmpty ? 'Required' : null),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: _field(_dateCtrl, 'Date',
                          Icons.calendar_today_outlined,
                          hint: 'May 20, 2025',
                          validator: (v) =>
                              v!.trim().isEmpty ? 'Required' : null)),
                      const SizedBox(width: 10),
                      Expanded(child: _field(_timeCtrl, 'Time',
                          Icons.access_time_rounded,
                          hint: '10:00 AM',
                          validator: (v) =>
                              v!.trim().isEmpty ? 'Required' : null)),
                    ]),

                    const SizedBox(height: 24),

                    Row(children: [
                      _sectionLabel('Select Invigilator'),
                      const Spacer(),
                      Text('${_invigilators.length} found',
                          style: TextStyle(fontSize: 11,
                              color: Colors.white.withOpacity(0.35))),
                    ]),
                    const SizedBox(height: 12),

                    // ── Invigilator list ───────────────────────
                    _loadingInvigilators
                        ? const Center(child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(
                                color: _blue, strokeWidth: 2)))
                        : _invigilators.isEmpty
                            ? _noInvigilatorsCard()
                            : _invigilatorList(),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity, height: 52,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _assign,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _blue,
                          disabledBackgroundColor: _blue.withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        child: _submitting
                            ? const SizedBox(width: 20, height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Text('Assign Invigilator',
                                style: TextStyle(fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                      ),
                    ),

                    const SizedBox(height: 32),
                    _sectionLabel('Assignment Records'),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),

          // ── Assignment records ─────────────────────────────
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('assignments')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(child: Center(
                  child: Padding(padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(
                          color: _blue, strokeWidth: 2)),
                ));
              }
              final docs = snapshot.data?.docs ?? [];

              // Sort in Dart — newest first
              docs.sort((a, b) {
                final at = (a.data() as Map)['createdAt'] as Timestamp?;
                final bt = (b.data() as Map)['createdAt'] as Timestamp?;
                if (at == null || bt == null) return 0;
                return bt.compareTo(at);
              });

              if (docs.isEmpty) {
                return SliverToBoxAdapter(child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _border)),
                    child: Column(children: [
                      Icon(Icons.person_add_disabled_outlined,
                          size: 36,
                          color: Colors.white.withOpacity(0.1)),
                      const SizedBox(height: 8),
                      Text('No assignments yet',
                          style: TextStyle(fontSize: 13,
                              color: Colors.white.withOpacity(0.35))),
                    ]),
                  ),
                ));
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _AssignmentCard(
                        data: docs[i].data() as Map<String, dynamic>,
                        docId: docs[i].id),
                    childCount: docs.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Invigilator list widget ────────────────────────────────────
  Widget _invigilatorList() {
    return Column(
      children: _invigilators.map((d) {
        final id       = d['uid']  as String? ?? '';
        final name     = d['name'] as String? ?? 'Unknown';
        final dept     = d['department'] as String?
            ?? d['dept']  as String? ?? '';
        final email    = d['email'] as String? ?? '';
        final sel      = _selectedInvigilatorId == id;
        final initials = name.split(' ')
            .map((w) => w.isNotEmpty ? w[0] : '')
            .take(2).join().toUpperCase();

        return GestureDetector(
          onTap: () => setState(() {
            _selectedInvigilatorId   = id;
            _selectedInvigilatorName = name;
          }),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: sel ? _blue.withOpacity(0.08) : _card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: sel
                      ? _blue.withOpacity(0.4)
                      : Colors.white.withOpacity(0.06)),
            ),
            child: Row(children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: _blue.withOpacity(0.15),
                child: Text(initials,
                    style: TextStyle(fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: sel ? _blue : Colors.white54)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(name, style: TextStyle(fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: sel ? Colors.white : Colors.white70)),
                Text(dept.isNotEmpty ? dept : email,
                    style: TextStyle(fontSize: 11,
                        color: Colors.white.withOpacity(0.35))),
              ])),
              if (sel)
                const Icon(Icons.check_circle_rounded, color: _blue, size: 20)
              else
                Icon(Icons.radio_button_unchecked_rounded,
                    color: Colors.white.withOpacity(0.2), size: 20),
            ]),
          ),
        );
      }).toList(),
    );
  }

  Widget _noInvigilatorsCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
        color: _card, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.06))),
    child: Column(children: [
      Icon(Icons.person_search_outlined,
          size: 36, color: Colors.white.withOpacity(0.15)),
      const SizedBox(height: 8),
      Text(
        'No invigilators found.\n'
        'Make sure invigilators have signed up\n'
        'with the Invigilator role.\n'
        'Tap the refresh icon to try again.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12,
            color: Colors.white.withOpacity(0.35), height: 1.6),
      ),
    ]),
  );

  Widget _sectionLabel(String text) => Text(text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
          color: Colors.white));

  Widget _field(TextEditingController ctrl, String label, IconData icon,
      {String? hint, String? Function(String?)? validator}) {
    return TextFormField(
      controller: ctrl,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(fontSize: 12,
            color: Colors.white.withOpacity(0.4)),
        hintStyle: TextStyle(fontSize: 13,
            color: Colors.white.withOpacity(0.2)),
        prefixIcon: Icon(icon, size: 18, color: _blue.withOpacity(0.7)),
        filled: true,
        fillColor: _card,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.06))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.06))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _blue, width: 1.2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _red, width: 1)),
        errorStyle: const TextStyle(fontSize: 11, color: _red),
      ),
    );
  }
}

// ── Assignment record card ─────────────────────────────────────────
class _AssignmentCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  const _AssignmentCard({required this.data, required this.docId});

  static const _blue  = Color(0xFF185FA5);
  static const _green = Color(0xFF0F6E56);
  static const _red   = Color(0xFFE24B4A);
  static const _card  = Color(0xFF161B27);

  @override
  Widget build(BuildContext context) {
    final exam   = data['examName']        as String? ?? '';
    final hall   = data['hall']            as String? ?? '';
    final date   = data['date']            as String? ?? '';
    final time   = data['time']            as String? ?? '';
    final inv    = data['invigilatorName'] as String? ?? '';
    final status = data['status']          as String? ?? 'Assigned';
    final ts     = data['createdAt']       as Timestamp?;
    final posted = ts != null ? _fmt(ts.toDate()) : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _blue.withOpacity(0.15)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(exam,
              style: const TextStyle(fontSize: 14,
                  fontWeight: FontWeight.w700, color: Colors.white))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
                color: _green.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8)),
            child: Text(status, style: const TextStyle(fontSize: 10,
                fontWeight: FontWeight.w700, color: _green)),
          ),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 14, runSpacing: 4, children: [
          _chip(Icons.person_outlined,          inv),
          _chip(Icons.domain_outlined,           hall),
          _chip(Icons.calendar_today_outlined,   date),
          _chip(Icons.access_time_rounded,       time),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Text('Assigned $posted',
              style: TextStyle(fontSize: 10,
                  color: Colors.white.withOpacity(0.3))),
          const Spacer(),
          GestureDetector(
            onTap: () => _confirmDelete(context),
            child: Text('Remove',
                style: TextStyle(fontSize: 11,
                    color: _red.withOpacity(0.7),
                    fontWeight: FontWeight.w600)),
          ),
        ]),
      ]),
    );
  }

  Widget _chip(IconData icon, String text) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: Colors.white38),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 11,
            color: Colors.white.withOpacity(0.55))),
      ]);

  String _fmt(DateTime dt) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
                'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${m[dt.month - 1]} ${dt.day}';
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF161B27),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove Assignment',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        content: Text('Remove this assignment?',
            style: TextStyle(
                color: Colors.white.withOpacity(0.5), fontSize: 13)),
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
                  .collection('assignments').doc(docId).delete();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: _red,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: const Text('Remove',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}