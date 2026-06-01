class Incident {
  final String incidentId;
  final String studentId;
  final String type;
  final String date;
  final String exam;
  final String hall;
  final String description;
  final String invigilator;
  final String actionTaken;
  final String severity;

  Incident({
    required this.incidentId,
    required this.studentId,
    required this.type,
    required this.date,
    required this.exam,
    required this.hall,
    required this.description,
    required this.invigilator,
    required this.actionTaken,
    required this.severity,
  });

  factory Incident.fromJson(Map<String, dynamic> j) => Incident(
        incidentId: j['incident_id'],
        studentId: j['student_id'],
        type: j['type'],
        date: j['date'],
        exam: j['exam'],
        hall: j['hall'],
        description: j['description'],
        invigilator: j['invigilator'],
        actionTaken: j['action_taken'],
        severity: j['severity'],
      );

  String get typeLabel => type.replaceAll('_', ' ');
  String get actionLabel => actionTaken.replaceAll('_', ' ');
}