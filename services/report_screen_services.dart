// lib/services/report_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class ReportService {
  static final _db = FirebaseFirestore.instance;

  static Future<void> submit({
    required String invigilatorId,
    required String studentName,
    required String rollNo,
    required String exam,
    required String hall,
    required String type,
    required String severity,
    required String actionTaken,
    required String description,
  }) async {
    final ref = _db.collection('incident_reports').doc();

    // Save full incident report
    await ref.set({
      'reportId':      ref.id,
      'invigilatorId': invigilatorId,
      'studentName':   studentName,
      'rollNo':        rollNo,
      'exam':          exam,
      'hall':          hall,
      'type':          type,
      'severity':      severity,
      'actionTaken':   actionTaken,
      'description':   description,
      'status':        'open',
      'createdAt':     FieldValue.serverTimestamp(),
    });

    // Also push to announcements so admin sees it immediately
    await _db.collection('announcements').add({
      'type':       'news',
      'tag':        'Urgent',
      'title':      'Incident — $rollNo',
      'body':       '${type.replaceAll('_', ' ')} during $exam in $hall. '
                    'Action: ${actionTaken.replaceAll('_', ' ')}.',
      'postedBy':   'Invigilator System',
      'postedById': invigilatorId,
      'imageUrl':   null,
      'createdAt':  FieldValue.serverTimestamp(),
    });
  }

  /// Stream of all reports for admin view
  static Stream<List<Map<String, dynamic>>> watchAll() {
    return _db
        .collection('incident_reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList());
  }
}