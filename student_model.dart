class Student {
  final String id;
  final String name;
  final String rollNo;
  final String department;
  final int semester;
  final String program;
  final String contact;
  final String email;
  final bool challanSubmitted;
  final String? challanDueDate;
  final int challanAmount;
  final List<String> pastIncidents;
  final int attendancePercent;
  final int riskScore;
  final String riskLevel;

  Student({
    required this.id,
    required this.name,
    required this.rollNo,
    required this.department,
    required this.semester,
    required this.program,
    required this.contact,
    required this.email,
    required this.challanSubmitted,
    this.challanDueDate,
    required this.challanAmount,
    required this.pastIncidents,
    required this.attendancePercent,
    required this.riskScore,
    required this.riskLevel,
  });

  factory Student.fromJson(Map<String, dynamic> j) => Student(
        id: j['id'],
        name: j['name'],
        rollNo: j['roll_no'],
        department: j['department'],
        semester: j['semester'],
        program: j['program'],
        contact: j['contact'],
        email: j['email'],
        challanSubmitted: j['challan_submitted'],
        challanDueDate: j['challan_due_date'],
        challanAmount: j['challan_amount'],
        pastIncidents: List<String>.from(j['past_incidents']),
        attendancePercent: j['attendance_percent'],
        riskScore: j['risk_score'],
        riskLevel: j['risk_level'],
      );

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, 2).toUpperCase();
  }
}