from flask import Flask, request, jsonify
from flask_cors import CORS
from datetime import datetime
import json
import os

from data import STUDENTS, INCIDENTS, EXAM_HALLS, INVIGILATORS, CHALLAN_RECORDS
from ai_engine import ExamGuardAI

app = Flask(__name__)
CORS(app)  # Allow Flutter app to call this API

ai = ExamGuardAI()

# ─────────────────────────────────────────────
#  ROOT
# ─────────────────────────────────────────────

@app.route("/", methods=["GET"])
def root():
    return jsonify({
        "app": "SmartGuard AI — ExamGuard Flask Backend",
        "version": "1.0.0",
        "status": "running",
        "endpoints": [
            "GET  /api/students",
            "GET  /api/students/<id>",
            "GET  /api/students/<id>/risk",
            "GET  /api/students/<id>/incidents",
            "POST /api/students/<id>/incidents",
            "GET  /api/risk/all",
            "GET  /api/risk/high",
            "POST /api/chat",
            "GET  /api/challan/unpaid",
            "GET  /api/halls",
            "GET  /api/halls/<hall_id>/students",
            "GET  /api/invigilators",
            "GET  /api/dashboard/summary",
        ]
    })


# ─────────────────────────────────────────────
#  STUDENTS
# ─────────────────────────────────────────────

@app.route("/api/students", methods=["GET"])
def get_students():
    """Return all students with their AI risk scores."""
    dept   = request.args.get("department")
    level  = request.args.get("risk_level")
    search = request.args.get("search", "").lower()

    result = []
    for s in STUDENTS:
        risk = ai.compute_risk_score(s, INCIDENTS)
        student = {**s, "risk_score": risk["score"], "risk_level": risk["level"]}

        if dept   and student["department"] != dept:       continue
        if level  and student["risk_level"]  != level:     continue
        if search and search not in student["name"].lower() \
                  and search not in student["roll_no"].lower(): continue

        result.append(student)

    result.sort(key=lambda x: x["risk_score"], reverse=True)
    return jsonify({"students": result, "total": len(result)})


@app.route("/api/students/<student_id>", methods=["GET"])
def get_student(student_id):
    """Return a single student's full profile."""
    s = next((x for x in STUDENTS if x["id"] == student_id), None)
    if not s:
        return jsonify({"error": "Student not found"}), 404

    risk      = ai.compute_risk_score(s, INCIDENTS)
    incidents = [i for i in INCIDENTS if i["student_id"] == student_id]
    challan   = next((c for c in CHALLAN_RECORDS if c["student_id"] == student_id), None)

    return jsonify({
        **s,
        "risk_score":  risk["score"],
        "risk_level":  risk["level"],
        "risk_reasons": risk["reasons"],
        "incidents":   incidents,
        "challan":     challan,
        "assessment":  ai.generate_assessment(s, incidents, risk),
        "recommendations": ai.get_recommendations(s, incidents, risk),
    })


@app.route("/api/students/<student_id>/risk", methods=["GET"])
def get_student_risk(student_id):
    """Return only the risk score + reasons for a student."""
    s = next((x for x in STUDENTS if x["id"] == student_id), None)
    if not s:
        return jsonify({"error": "Student not found"}), 404

    risk = ai.compute_risk_score(s, INCIDENTS)
    return jsonify({
        "student_id":   student_id,
        "name":         s["name"],
        "risk_score":   risk["score"],
        "risk_level":   risk["level"],
        "risk_reasons": risk["reasons"],
        "assessment":   ai.generate_assessment(s, INCIDENTS, risk),
        "recommendations": ai.get_recommendations(s, INCIDENTS, risk),
    })


@app.route("/api/students/<student_id>/incidents", methods=["GET"])
def get_student_incidents(student_id):
    """Return all incidents for a student."""
    s = next((x for x in STUDENTS if x["id"] == student_id), None)
    if not s:
        return jsonify({"error": "Student not found"}), 404

    incidents = [i for i in INCIDENTS if i["student_id"] == student_id]
    return jsonify({"student_id": student_id, "incidents": incidents, "count": len(incidents)})


@app.route("/api/students/<student_id>/incidents", methods=["POST"])
def add_incident(student_id):
    """Report a new incident for a student (invigilator submits this)."""
    s = next((x for x in STUDENTS if x["id"] == student_id), None)
    if not s:
        return jsonify({"error": "Student not found"}), 404

    body = request.get_json()
    required = ["type", "exam", "hall", "description", "invigilator_id", "action_taken", "severity"]
    for field in required:
        if field not in body:
            return jsonify({"error": f"Missing field: {field}"}), 400

    new_incident = {
        "incident_id":  f"INC{len(INCIDENTS)+1:03d}",
        "student_id":   student_id,
        "type":         body["type"],
        "date":         datetime.today().strftime("%Y-%m-%d"),
        "exam":         body["exam"],
        "hall":         body["hall"],
        "description":  body["description"],
        "invigilator":  body["invigilator_id"],
        "action_taken": body["action_taken"],
        "severity":     body["severity"],
    }
    INCIDENTS.append(new_incident)

    # Recompute risk after new incident
    risk = ai.compute_risk_score(s, INCIDENTS)
    return jsonify({
        "message":     "Incident reported successfully",
        "incident":    new_incident,
        "new_risk_score": risk["score"],
        "new_risk_level": risk["level"],
    }), 201


# ─────────────────────────────────────────────
#  RISK ENGINE
# ─────────────────────────────────────────────

@app.route("/api/risk/all", methods=["GET"])
def get_all_risks():
    """Return risk scores for every student, sorted highest first."""
    result = []
    for s in STUDENTS:
        risk = ai.compute_risk_score(s, INCIDENTS)
        result.append({
            "student_id":  s["id"],
            "name":        s["name"],
            "roll_no":     s["roll_no"],
            "department":  s["department"],
            "risk_score":  risk["score"],
            "risk_level":  risk["level"],
            "risk_reasons": risk["reasons"],
        })
    result.sort(key=lambda x: x["risk_score"], reverse=True)
    return jsonify({"risks": result, "total": len(result)})


@app.route("/api/risk/high", methods=["GET"])
def get_high_risk():
    """Return only HIGH risk students — used by invigilator alert screen."""
    result = []
    for s in STUDENTS:
        risk = ai.compute_risk_score(s, INCIDENTS)
        if risk["level"] == "HIGH":
            result.append({
                "student_id":      s["id"],
                "name":            s["name"],
                "roll_no":         s["roll_no"],
                "department":      s["department"],
                "contact":         s["contact"],
                "risk_score":      risk["score"],
                "risk_reasons":    risk["reasons"],
                "recommendations": ai.get_recommendations(s, INCIDENTS, risk),
            })
    result.sort(key=lambda x: x["risk_score"], reverse=True)
    return jsonify({"high_risk_students": result, "count": len(result)})


# ─────────────────────────────────────────────
#  AI CHAT  (rule-based NLP — no API needed)
# ─────────────────────────────────────────────

@app.route("/api/chat", methods=["POST"])
def chat():
    """
    Rule-based AI chat. Flutter sends a question, Flask returns an answer
    built entirely from student data — no external API required.
    """
    body = request.get_json()
    if not body or "message" not in body:
        return jsonify({"error": "Missing 'message' field"}), 400

    query    = body["message"].lower().strip()
    response = ai.answer_query(query, STUDENTS, INCIDENTS, CHALLAN_RECORDS)
    return jsonify({"query": body["message"], "response": response})


# ─────────────────────────────────────────────
#  CHALLAN
# ─────────────────────────────────────────────

@app.route("/api/challan/unpaid", methods=["GET"])
def get_unpaid_challan():
    """Return all students with unpaid challans."""
    unpaid = []
    for s in STUDENTS:
        if not s["challan_submitted"]:
            risk = ai.compute_risk_score(s, INCIDENTS)
            unpaid.append({
                "student_id":    s["id"],
                "name":          s["name"],
                "roll_no":       s["roll_no"],
                "department":    s["department"],
                "contact":       s["contact"],
                "email":         s["email"],
                "challan_amount": s["challan_amount"],
                "challan_due_date": s.get("challan_due_date"),
                "risk_level":    risk["level"],
                "risk_score":    risk["score"],
            })
    unpaid.sort(key=lambda x: x["risk_score"], reverse=True)
    total_amount = sum(u["challan_amount"] for u in unpaid)
    return jsonify({
        "unpaid_students": unpaid,
        "count":           len(unpaid),
        "total_pending_pkr": total_amount,
    })


# ─────────────────────────────────────────────
#  EXAM HALLS
# ─────────────────────────────────────────────

@app.route("/api/halls", methods=["GET"])
def get_halls():
    """Return all exam halls with student risk summary."""
    dept_to_hall = {
        "Computer Science":       "HALL-A",
        "Electrical Engineering": "HALL-B",
        "Mechanical Engineering": "HALL-C",
        "Business Administration":"HALL-D",
    }
    result = []
    for hall in EXAM_HALLS:
        dept = next((d for d, h in dept_to_hall.items() if h == hall["hall_id"]), None)
        hall_students = [s for s in STUDENTS if s["department"] == dept] if dept else []
        risks = [ai.compute_risk_score(s, INCIDENTS) for s in hall_students]
        high  = sum(1 for r in risks if r["level"] == "HIGH")
        med   = sum(1 for r in risks if r["level"] == "MEDIUM")
        low   = sum(1 for r in risks if r["level"] == "LOW")
        result.append({
            **hall,
            "department":   dept,
            "student_count": len(hall_students),
            "risk_summary": {"HIGH": high, "MEDIUM": med, "LOW": low},
            "alert_level":  "HIGH" if high >= 3 else "MEDIUM" if high >= 1 else "LOW",
        })
    return jsonify({"halls": result})


@app.route("/api/halls/<hall_id>/students", methods=["GET"])
def get_hall_students(hall_id):
    """Return all students assigned to a specific hall with risk info."""
    hall = next((h for h in EXAM_HALLS if h["hall_id"] == hall_id.upper()), None)
    if not hall:
        return jsonify({"error": "Hall not found"}), 404

    dept_to_hall = {
        "Computer Science":       "HALL-A",
        "Electrical Engineering": "HALL-B",
        "Mechanical Engineering": "HALL-C",
        "Business Administration":"HALL-D",
    }
    dept = next((d for d, h in dept_to_hall.items() if h == hall_id.upper()), None)
    hall_students = [s for s in STUDENTS if s["department"] == dept] if dept else []

    result = []
    for s in hall_students:
        risk = ai.compute_risk_score(s, INCIDENTS)
        result.append({**s, "risk_score": risk["score"], "risk_level": risk["level"]})

    result.sort(key=lambda x: x["risk_score"], reverse=True)
    return jsonify({"hall": hall, "students": result, "count": len(result)})


# ─────────────────────────────────────────────
#  INVIGILATORS
# ─────────────────────────────────────────────

@app.route("/api/invigilators", methods=["GET"])
def get_invigilators():
    return jsonify({"invigilators": INVIGILATORS})


# ─────────────────────────────────────────────
#  DASHBOARD SUMMARY
# ─────────────────────────────────────────────

@app.route("/api/dashboard/summary", methods=["GET"])
def dashboard_summary():
    """Single endpoint for the admin dashboard — all key stats at once."""
    all_risks = [ai.compute_risk_score(s, INCIDENTS) for s in STUDENTS]
    high  = sum(1 for r in all_risks if r["level"] == "HIGH")
    med   = sum(1 for r in all_risks if r["level"] == "MEDIUM")
    low   = sum(1 for r in all_risks if r["level"] == "LOW")
    unpaid = sum(1 for s in STUDENTS if not s["challan_submitted"])

    top_risk = sorted(
        [{"name": s["name"], "roll_no": s["roll_no"], "department": s["department"],
          "risk_score": r["score"], "risk_level": r["level"]}
         for s, r in zip(STUDENTS, all_risks)],
        key=lambda x: x["risk_score"], reverse=True
    )[:5]

    return jsonify({
        "total_students":  len(STUDENTS),
        "high_risk":       high,
        "medium_risk":     med,
        "low_risk":        low,
        "unpaid_challan":  unpaid,
        "total_incidents": len(INCIDENTS),
        "top_5_risk_students": top_risk,
    })


# ─────────────────────────────────────────────
#  QR VERIFICATION
# ─────────────────────────────────────────────

@app.route("/api/verify/<roll_no>", methods=["GET"])
def verify_student(roll_no):
    """
    Called when invigilator scans a student's QR code.
    Returns eligibility status + risk alert.
    """
    s = next((x for x in STUDENTS if x["roll_no"] == roll_no), None)
    if not s:
        return jsonify({"verified": False, "reason": "Student not found in system"}), 404

    risk      = ai.compute_risk_score(s, INCIDENTS)
    incidents = [i for i in INCIDENTS if i["student_id"] == s["id"]]
    eligible  = s["challan_submitted"]

    return jsonify({
        "verified":    True,
        "eligible":    eligible,
        "student": {
            "id":         s["id"],
            "name":       s["name"],
            "roll_no":    s["roll_no"],
            "department": s["department"],
            "semester":   s["semester"],
            "program":    s["program"],
        },
        "challan_status": "PAID" if eligible else "UNPAID",
        "risk_score":     risk["score"],
        "risk_level":     risk["level"],
        "risk_alert":     risk["level"] == "HIGH",
        "alert_message":  ai.get_alert_message(s, incidents, risk) if risk["level"] == "HIGH" else None,
        "past_incident_count": len(incidents),
    })


if __name__ == "__main__":
    print("\n✅  SmartGuard AI Flask Backend running at http://localhost:5000\n")
    app.run(debug=True, host="0.0.0.0", port=5000)