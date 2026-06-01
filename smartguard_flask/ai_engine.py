"""
ExamGuard AI Engine
-------------------
100% rule-based AI — no external APIs, no cost, no internet required.
This file implements:
  1. Risk score computation
  2. Natural language assessment generation
  3. Monitoring recommendations
  4. Rule-based chat/query answering (keyword + intent matching)
  5. QR verification alert messages
"""

from typing import List, Dict, Any


class ExamGuardAI:

    # ─── Risk Scoring ────────────────────────────────────────────────────────

    def compute_risk_score(self, student: Dict, incidents: List[Dict]) -> Dict:
        score = 0
        reasons = []
        student_incidents = [i for i in incidents if i["student_id"] == student["id"]]

        # Rule 1 — Challan not paid (biggest red flag for eligibility)
        if not student.get("challan_submitted", True):
            score += 40
            reasons.append("Exam fee (challan) not submitted")

        # Rule 2 — Cheating attempt in past
        cheating = [i for i in student_incidents if i["type"] == "cheating_attempt"]
        if cheating:
            score += 30
            reasons.append(f"Past cheating attempt ({len(cheating)} record(s))")

        # Rule 3 — Misbehavior with invigilator
        misbehavior = [i for i in student_incidents if i["type"] == "misbehavior"]
        if misbehavior:
            score += 15
            reasons.append(f"Past misbehavior incident ({len(misbehavior)} record(s))")

        # Rule 4 — Phone/device found during exam
        phone = [i for i in student_incidents if i["type"] in ("mobile_phone_found", "device_found")]
        if phone:
            score += 10
            reasons.append("Phone/device found during previous exam")

        # Rule 5 — Copied from peer
        copying = [i for i in student_incidents if i["type"] == "copied_from_peer"]
        if copying:
            score += 25
            reasons.append(f"Caught copying from peer ({len(copying)} record(s))")

        # Rule 6 — Low attendance (below 70%)
        att = student.get("attendance_percent", 100)
        if att < 50:
            score += 20
            reasons.append(f"Very low attendance: {att}%")
        elif att < 70:
            score += 15
            reasons.append(f"Low attendance: {att}%")

        # Rule 7 — Multiple incidents bonus (pattern of behaviour)
        if len(student_incidents) > 1:
            score += 10
            reasons.append(f"Multiple incidents on record ({len(student_incidents)} total)")

        # Rule 8 — Paper cancelled before (very serious)
        cancelled = [i for i in student_incidents if i.get("action_taken") == "paper_cancelled"]
        if cancelled:
            score += 20
            reasons.append("Paper was cancelled in a previous exam")

        score = min(score, 100)

        if score >= 65:
            level = "HIGH"
        elif score >= 40:
            level = "MEDIUM"
        else:
            level = "LOW"

        return {"score": score, "level": level, "reasons": reasons}

    # ─── Natural Language Assessment ─────────────────────────────────────────

    def generate_assessment(self, student: Dict, incidents: List[Dict], risk: Dict) -> str:
        name  = student["name"]
        level = risk["level"]
        score = risk["score"]
        att   = student.get("attendance_percent", 0)
        inc   = [i for i in incidents if i["student_id"] == student["id"]]

        if level == "HIGH":
            parts = [
                f"{name} has been flagged as HIGH RISK with a score of {score}/100."
            ]
            if not student.get("challan_submitted"):
                parts.append("The exam fee has not been submitted, making this student ineligible to sit the exam.")
            if any(i["type"] == "cheating_attempt" for i in inc):
                parts.append("There is a recorded history of cheating attempts — closer invigilator attention is required.")
            if any(i["type"] == "copied_from_peer" for i in inc):
                parts.append("The student has previously been caught copying from peers; seat placement away from others is advised.")
            if any(i["type"] == "misbehavior" for i in inc):
                parts.append("Misbehavior incidents are on record — the invigilator should be prepared for non-compliance.")
            if att < 70:
                parts.append(f"Attendance is only {att}%, indicating poor academic engagement.")
            return " ".join(parts)

        elif level == "MEDIUM":
            parts = [
                f"{name} is a MEDIUM RISK student with a score of {score}/100."
            ]
            if not student.get("challan_submitted"):
                parts.append("Exam fee is pending — the student must present proof of payment before being allowed entry.")
            if att < 70:
                parts.append(f"Attendance stands at {att}%, which is below the required threshold.")
            if inc:
                parts.append("There are minor incidents on record; standard monitoring is recommended.")
            return " ".join(parts)

        else:
            return (
                f"{name} is a LOW RISK student with a score of {score}/100. "
                f"Attendance is {att}%, challan is {'paid' if student.get('challan_submitted') else 'pending'}, "
                f"and there are {'no prior incidents' if not inc else str(len(inc)) + ' minor incident(s)'}. "
                f"Standard exam procedures apply."
            )

    # ─── Recommendations ─────────────────────────────────────────────────────

    def get_recommendations(self, student: Dict, incidents: List[Dict], risk: Dict) -> List[str]:
        recs = []
        inc  = [i for i in incidents if i["student_id"] == student["id"]]
        level = risk["level"]

        if not student.get("challan_submitted"):
            recs.append("Do NOT allow entry — challan not submitted. Verify with admin before granting access.")

        if any(i["type"] == "cheating_attempt" for i in inc):
            recs.append("Perform a thorough physical check before seating.")
            recs.append("Assign to front row, directly visible to invigilator.")
            recs.append("Check inside calculator case, ID card, bottle labels, and clothing.")

        if any(i["type"] == "copied_from_peer" for i in inc):
            recs.append("Seat in an isolated position, not adjacent to other students.")
            recs.append("Do not allow seat changes during the exam.")

        if any(i["type"] in ("mobile_phone_found", "device_found") for i in inc):
            recs.append("Collect all electronic devices before the student is seated.")
            recs.append("Check for smartwatches, earbuds, or Bluetooth devices.")

        if any(i["type"] == "misbehavior" for i in inc):
            recs.append("Brief the invigilator beforehand about this student's history.")
            recs.append("Have a senior invigilator or admin on standby if needed.")

        att = student.get("attendance_percent", 100)
        if att < 50:
            recs.append("Very low attendance — verify student identity carefully with photo ID.")
        elif att < 70:
            recs.append("Low attendance — confirm student eligibility with department before exam.")

        if level == "LOW" and not recs:
            recs.append("Standard exam procedures apply — no special action required.")

        return recs

    # ─── QR Verification Alert ───────────────────────────────────────────────

    def get_alert_message(self, student: Dict, incidents: List[Dict], risk: Dict) -> str:
        inc = [i for i in incidents if i["student_id"] == student["id"]]
        parts = [f"⚠️ HIGH RISK ALERT — {student['name']} (Score: {risk['score']}/100)"]
        if not student.get("challan_submitted"):
            parts.append("❌ Challan not paid — ENTRY NOT ALLOWED")
        if inc:
            last = inc[-1]
            parts.append(f"Last incident: {last['type'].replace('_',' ').title()} during {last['exam']} ({last['date']})")
        parts.append("Action: Notify senior invigilator immediately.")
        return " | ".join(parts)

    # ─── Rule-Based Chat Engine ───────────────────────────────────────────────

    def answer_query(self, query: str, students: List[Dict], incidents: List[Dict], challans: List[Dict]) -> str:
        q = query.lower()

        # Compute risks for all students
        risk_map = {s["id"]: self.compute_risk_score(s, incidents) for s in students}

        # ── High risk questions ──
        if any(x in q for x in ["high risk", "high-risk", "risky", "dangerous", "watch", "flag"]):
            high = [s for s in students if risk_map[s["id"]]["level"] == "HIGH"]
            high.sort(key=lambda s: risk_map[s["id"]]["score"], reverse=True)
            if not high:
                return "No students are currently flagged as HIGH risk."
            lines = [f"• {s['name']} ({s['roll_no']}) — Score: {risk_map[s['id']]['score']}/100 — {s['department']}" for s in high]
            return f"There are {len(high)} HIGH RISK students:\n\n" + "\n".join(lines)

        # ── Challan / fee questions ──
        if any(x in q for x in ["challan", "fee", "unpaid", "payment", "not paid", "pending"]):
            unpaid = [s for s in students if not s.get("challan_submitted")]
            if not unpaid:
                return "All students have submitted their challans. ✅"
            total = sum(s["challan_amount"] for s in unpaid)
            lines = [f"• {s['name']} ({s['roll_no']}) — PKR {s['challan_amount']:,}" for s in unpaid]
            return f"{len(unpaid)} students have NOT paid their challan (Total pending: PKR {total:,}):\n\n" + "\n".join(lines)

        # ── Cheating questions ──
        if any(x in q for x in ["cheat", "cheating", "caught", "dishonest"]):
            cheaters = [s for s in students if any(
                i["student_id"] == s["id"] and "cheat" in i["type"]
                for i in incidents
            )]
            if not cheaters:
                return "No students have cheating incidents on record."
            lines = []
            for s in cheaters:
                inc = [i for i in incidents if i["student_id"] == s["id"] and "cheat" in i["type"]]
                lines.append(f"• {s['name']} ({s['roll_no']}) — {len(inc)} cheating incident(s)")
            return f"{len(cheaters)} students have cheating history:\n\n" + "\n".join(lines)

        # ── Attendance questions ──
        if any(x in q for x in ["attendance", "absent", "low attendance", "present"]):
            low_att = [s for s in students if s.get("attendance_percent", 100) < 70]
            low_att.sort(key=lambda s: s.get("attendance_percent", 100))
            if not low_att:
                return "All students have attendance above 70%. ✅"
            lines = [f"• {s['name']} ({s['roll_no']}) — {s['attendance_percent']}%" for s in low_att]
            return f"{len(low_att)} students have attendance below 70%:\n\n" + "\n".join(lines)

        # ── Specific student lookup ──
        for s in students:
            if s["name"].lower() in q or s["roll_no"].lower() in q:
                risk = risk_map[s["id"]]
                inc  = [i for i in incidents if i["student_id"] == s["id"]]
                assessment = self.generate_assessment(s, incidents, risk)
                recs = self.get_recommendations(s, incidents, risk)
                return (
                    f"Student: {s['name']} ({s['roll_no']})\n"
                    f"Department: {s['department']} | Semester: {s['semester']}\n"
                    f"Risk Score: {risk['score']}/100 ({risk['level']})\n"
                    f"Attendance: {s.get('attendance_percent')}%\n"
                    f"Challan: {'Paid ✅' if s.get('challan_submitted') else 'UNPAID ❌'}\n"
                    f"Incidents: {len(inc)}\n\n"
                    f"Assessment: {assessment}\n\n"
                    f"Recommendations:\n" + "\n".join(f"• {r}" for r in recs)
                )

        # ── Department questions ──
        depts = {
            "computer science": "Computer Science",
            "cs": "Computer Science",
            "electrical": "Electrical Engineering",
            "ee": "Electrical Engineering",
            "mechanical": "Mechanical Engineering",
            "me": "Mechanical Engineering",
            "business": "Business Administration",
            "bba": "Business Administration",
        }
        for key, dept_name in depts.items():
            if key in q:
                dept_students = [s for s in students if s["department"] == dept_name]
                high = sum(1 for s in dept_students if risk_map[s["id"]]["level"] == "HIGH")
                med  = sum(1 for s in dept_students if risk_map[s["id"]]["level"] == "MEDIUM")
                low  = sum(1 for s in dept_students if risk_map[s["id"]]["level"] == "LOW")
                unpaid = sum(1 for s in dept_students if not s.get("challan_submitted"))
                return (
                    f"{dept_name} Department — {len(dept_students)} students\n\n"
                    f"Risk Breakdown:\n"
                    f"  🔴 High Risk:   {high}\n"
                    f"  🟡 Medium Risk: {med}\n"
                    f"  🟢 Low Risk:    {low}\n\n"
                    f"  ❌ Unpaid Challan: {unpaid}"
                )

        # ── Misbehavior questions ──
        if any(x in q for x in ["misbehav", "disrupt", "aggressive", "argument"]):
            mb = [s for s in students if any(
                i["student_id"] == s["id"] and i["type"] == "misbehavior"
                for i in incidents
            )]
            if not mb:
                return "No misbehavior incidents on record."
            lines = [f"• {s['name']} ({s['roll_no']}) — {s['department']}" for s in mb]
            return f"{len(mb)} students have misbehavior incidents:\n\n" + "\n".join(lines)

        # ── Summary / overview questions ──
        if any(x in q for x in ["summary", "overview", "total", "how many", "count", "statistics", "stats"]):
            high  = sum(1 for r in risk_map.values() if r["level"] == "HIGH")
            med   = sum(1 for r in risk_map.values() if r["level"] == "MEDIUM")
            low   = sum(1 for r in risk_map.values() if r["level"] == "LOW")
            unpaid = sum(1 for s in students if not s.get("challan_submitted"))
            return (
                f"📊 ExamGuard AI Summary\n\n"
                f"Total Students:  {len(students)}\n"
                f"🔴 High Risk:    {high}\n"
                f"🟡 Medium Risk:  {med}\n"
                f"🟢 Low Risk:     {low}\n"
                f"❌ Unpaid Challan: {unpaid}\n"
                f"📋 Total Incidents: {len(incidents)}"
            )

        # ── Recommendation questions ──
        if any(x in q for x in ["recommend", "suggest", "advice", "what should", "action"]):
            high_students = [s for s in students if risk_map[s["id"]]["level"] == "HIGH"]
            if not high_students:
                return "No high-risk students detected. Standard exam procedures apply for all students."
            recs = []
            for s in high_students[:3]:
                r = self.get_recommendations(s, incidents, risk_map[s["id"]])
                recs.append(f"{s['name']}:\n" + "\n".join(f"  • {x}" for x in r[:2]))
            return "Top recommendations for high-risk students:\n\n" + "\n\n".join(recs)

        # ── Incident questions ──
        if any(x in q for x in ["incident", "report", "case", "history"]):
            inc_count = len(incidents)
            types = {}
            for i in incidents:
                types[i["type"]] = types.get(i["type"], 0) + 1
            lines = [f"  • {t.replace('_',' ').title()}: {c}" for t, c in sorted(types.items(), key=lambda x: -x[1])]
            return f"Total incidents on record: {inc_count}\n\nBreakdown:\n" + "\n".join(lines)

        # ── Fallback ──
        return (
            "I can answer questions about:\n\n"
            "• High risk students (e.g. 'who are the high risk students?')\n"
            "• Challan status (e.g. 'who hasn't paid challan?')\n"
            "• Cheating history (e.g. 'students with cheating incidents')\n"
            "• Attendance (e.g. 'students with low attendance')\n"
            "• A specific student (e.g. 'tell me about Ali Hassan')\n"
            "• Department summary (e.g. 'CS department risk summary')\n"
            "• Overall stats (e.g. 'give me a summary')\n"
            "• Recommendations (e.g. 'what action should I take?')"
        )