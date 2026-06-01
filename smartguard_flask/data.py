"""
data.py — SmartGuard AI seed data
Replace this with Firebase/SQLite calls in production.
"""

STUDENTS = [
    {"id":"STU001","name":"Ali Hassan","roll_no":"2021-CS-101","department":"Computer Science","semester":6,"program":"BS","contact":"0300-1234567","email":"ali.hassan@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":25000,"past_incidents":["cheating_attempt"],"attendance_percent":62},
    {"id":"STU002","name":"Fatima Malik","roll_no":"2021-CS-102","department":"Computer Science","semester":6,"program":"BS","contact":"0311-2345678","email":"fatima.malik@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":25000,"past_incidents":[],"attendance_percent":91},
    {"id":"STU003","name":"Usman Tariq","roll_no":"2022-EE-201","department":"Electrical Engineering","semester":4,"program":"BS","contact":"0321-3456789","email":"usman.tariq@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":27000,"past_incidents":["mobile_phone_found","misbehavior"],"attendance_percent":55},
    {"id":"STU004","name":"Ayesha Noor","roll_no":"2020-ME-301","department":"Mechanical Engineering","semester":8,"program":"BS","contact":"0333-4567890","email":"ayesha.noor@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":27000,"past_incidents":[],"attendance_percent":88},
    {"id":"STU005","name":"Bilal Ahmed","roll_no":"2021-CS-103","department":"Computer Science","semester":6,"program":"BS","contact":"0345-5678901","email":"bilal.ahmed@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":25000,"past_incidents":[],"attendance_percent":74},
    {"id":"STU006","name":"Sana Riaz","roll_no":"2022-CS-201","department":"Computer Science","semester":4,"program":"BS","contact":"0301-6789012","email":"sana.riaz@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":25000,"past_incidents":["cheating_attempt","copied_from_peer"],"attendance_percent":80},
    {"id":"STU007","name":"Hamza Khan","roll_no":"2020-EE-302","department":"Electrical Engineering","semester":8,"program":"BS","contact":"0312-7890123","email":"hamza.khan@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":27000,"past_incidents":[],"attendance_percent":95},
    {"id":"STU008","name":"Madiha Yousuf","roll_no":"2021-BBA-101","department":"Business Administration","semester":6,"program":"BBA","contact":"0322-8901234","email":"madiha.yousuf@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":22000,"past_incidents":["mobile_phone_found"],"attendance_percent":68},
    {"id":"STU009","name":"Zain Ul Abideen","roll_no":"2023-CS-101","department":"Computer Science","semester":2,"program":"BS","contact":"0334-9012345","email":"zain.abideen@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":25000,"past_incidents":[],"attendance_percent":84},
    {"id":"STU010","name":"Hira Baig","roll_no":"2022-BBA-202","department":"Business Administration","semester":4,"program":"BBA","contact":"0346-0123456","email":"hira.baig@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":22000,"past_incidents":["misbehavior"],"attendance_percent":71},
    {"id":"STU011","name":"Faisal Mehmood","roll_no":"2021-ME-101","department":"Mechanical Engineering","semester":6,"program":"BS","contact":"0303-1122334","email":"faisal.mehmood@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":27000,"past_incidents":[],"attendance_percent":90},
    {"id":"STU012","name":"Nadia Iqbal","roll_no":"2020-CS-303","department":"Computer Science","semester":8,"program":"BS","contact":"0315-2233445","email":"nadia.iqbal@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":25000,"past_incidents":["cheating_attempt"],"attendance_percent":60},
    {"id":"STU013","name":"Imran Shahzad","roll_no":"2022-ME-201","department":"Mechanical Engineering","semester":4,"program":"BS","contact":"0324-3344556","email":"imran.shahzad@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":27000,"past_incidents":[],"attendance_percent":86},
    {"id":"STU014","name":"Rabia Saleem","roll_no":"2021-BBA-102","department":"Business Administration","semester":6,"program":"BBA","contact":"0336-4455667","email":"rabia.saleem@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":22000,"past_incidents":[],"attendance_percent":76},
    {"id":"STU015","name":"Asad Raza","roll_no":"2023-EE-101","department":"Electrical Engineering","semester":2,"program":"BS","contact":"0348-5566778","email":"asad.raza@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":27000,"past_incidents":[],"attendance_percent":93},
    {"id":"STU016","name":"Saima Butt","roll_no":"2020-BBA-301","department":"Business Administration","semester":8,"program":"BBA","contact":"0305-6677889","email":"saima.butt@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":22000,"past_incidents":["copied_from_peer","misbehavior"],"attendance_percent":58},
    {"id":"STU017","name":"Shahzaib Mirza","roll_no":"2022-CS-203","department":"Computer Science","semester":4,"program":"BS","contact":"0317-7788990","email":"shahzaib.mirza@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":25000,"past_incidents":[],"attendance_percent":89},
    {"id":"STU018","name":"Amna Siddiqui","roll_no":"2021-EE-102","department":"Electrical Engineering","semester":6,"program":"BS","contact":"0326-8899001","email":"amna.siddiqui@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":27000,"past_incidents":["mobile_phone_found"],"attendance_percent":67},
    {"id":"STU019","name":"Omer Farooq","roll_no":"2020-ME-302","department":"Mechanical Engineering","semester":8,"program":"BS","contact":"0338-9900112","email":"omer.farooq@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":27000,"past_incidents":[],"attendance_percent":92},
    {"id":"STU020","name":"Laiba Zahid","roll_no":"2023-BBA-101","department":"Business Administration","semester":2,"program":"BBA","contact":"0302-0011223","email":"laiba.zahid@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":22000,"past_incidents":[],"attendance_percent":87},
    {"id":"STU021","name":"Junaid Akram","roll_no":"2021-CS-104","department":"Computer Science","semester":6,"program":"BS","contact":"0313-1122233","email":"junaid.akram@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":25000,"past_incidents":["cheating_attempt"],"attendance_percent":63},
    {"id":"STU022","name":"Mehwish Aslam","roll_no":"2022-EE-202","department":"Electrical Engineering","semester":4,"program":"BS","contact":"0325-2233344","email":"mehwish.aslam@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":27000,"past_incidents":[],"attendance_percent":85},
    {"id":"STU023","name":"Tariq Jamil","roll_no":"2020-CS-304","department":"Computer Science","semester":8,"program":"BS","contact":"0337-3344455","email":"tariq.jamil@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":25000,"past_incidents":["misbehavior"],"attendance_percent":70},
    {"id":"STU024","name":"Aroha Pervez","roll_no":"2021-ME-102","department":"Mechanical Engineering","semester":6,"program":"BS","contact":"0349-4455566","email":"aroha.pervez@uni.edu.pk","challan_submitted":True,"challan_due_date":"2025-04-15","challan_amount":27000,"past_incidents":[],"attendance_percent":94},
    {"id":"STU025","name":"Wahab Chaudhry","roll_no":"2022-BBA-203","department":"Business Administration","semester":4,"program":"BBA","contact":"0306-5566677","email":"wahab.chaudhry@uni.edu.pk","challan_submitted":False,"challan_due_date":"2025-04-15","challan_amount":22000,"past_incidents":["copied_from_peer"],"attendance_percent":65},
]

INCIDENTS = [
    {"incident_id":"INC001","student_id":"STU001","type":"cheating_attempt","date":"2024-11-15","exam":"Data Structures Mid","hall":"Hall A","description":"Student found with cheat notes written on palm","invigilator":"INV001","action_taken":"written_warning","severity":"HIGH"},
    {"incident_id":"INC002","student_id":"STU003","type":"mobile_phone_found","date":"2025-01-20","exam":"Circuit Analysis Final","hall":"Hall B","description":"Mobile phone found powered on in pocket during exam","invigilator":"INV002","action_taken":"phone_confiscated","severity":"MEDIUM"},
    {"incident_id":"INC003","student_id":"STU003","type":"misbehavior","date":"2024-09-10","exam":"Physics Mid","hall":"Hall C","description":"Refused to follow invigilator instructions, became argumentative","invigilator":"INV001","action_taken":"verbal_warning","severity":"MEDIUM"},
    {"incident_id":"INC004","student_id":"STU006","type":"cheating_attempt","date":"2024-11-20","exam":"Accounting Final","hall":"Hall D","description":"Formula sheet hidden inside calculator case","invigilator":"INV003","action_taken":"paper_cancelled","severity":"HIGH"},
    {"incident_id":"INC005","student_id":"STU006","type":"copied_from_peer","date":"2025-01-18","exam":"Marketing Mid","hall":"Hall A","description":"Caught turning to copy answers from adjacent student","invigilator":"INV002","action_taken":"written_warning","severity":"HIGH"},
    {"incident_id":"INC006","student_id":"STU008","type":"mobile_phone_found","date":"2025-02-05","exam":"HRM Final","hall":"Hall B","description":"Student attempted to use phone in washroom during exam","invigilator":"INV003","action_taken":"phone_confiscated","severity":"HIGH"},
    {"incident_id":"INC007","student_id":"STU010","type":"misbehavior","date":"2024-12-02","exam":"Finance Mid","hall":"Hall C","description":"Loud and disruptive, disturbing other students","invigilator":"INV001","action_taken":"verbal_warning","severity":"LOW"},
    {"incident_id":"INC008","student_id":"STU012","type":"cheating_attempt","date":"2025-01-25","exam":"OOP Final","hall":"Hall A","description":"Printed code snippets found taped to back of ID card","invigilator":"INV002","action_taken":"paper_cancelled","severity":"HIGH"},
    {"incident_id":"INC009","student_id":"STU016","type":"copied_from_peer","date":"2024-10-30","exam":"Business Law Mid","hall":"Hall D","description":"Identical answers found in two adjacent students papers","invigilator":"INV003","action_taken":"investigation_opened","severity":"HIGH"},
    {"incident_id":"INC010","student_id":"STU016","type":"misbehavior","date":"2024-12-15","exam":"Entrepreneurship Final","hall":"Hall B","description":"Refused to surrender phone, threatened invigilator verbally","invigilator":"INV001","action_taken":"dm_notified","severity":"HIGH"},
    {"incident_id":"INC011","student_id":"STU018","type":"mobile_phone_found","date":"2025-02-10","exam":"Signals Mid","hall":"Hall C","description":"Smartwatch with calculator app found on wrist","invigilator":"INV002","action_taken":"device_confiscated","severity":"MEDIUM"},
    {"incident_id":"INC012","student_id":"STU021","type":"cheating_attempt","date":"2025-01-22","exam":"DBMS Final","hall":"Hall A","description":"Cheat sheet found inside water bottle label","invigilator":"INV003","action_taken":"paper_cancelled","severity":"HIGH"},
    {"incident_id":"INC013","student_id":"STU023","type":"misbehavior","date":"2024-11-08","exam":"Software Engineering Mid","hall":"Hall D","description":"Aggressive behavior when asked to move seats","invigilator":"INV001","action_taken":"verbal_warning","severity":"MEDIUM"},
    {"incident_id":"INC014","student_id":"STU025","type":"copied_from_peer","date":"2025-03-01","exam":"Statistics Final","hall":"Hall B","description":"Caught passing answer sheet to neighbor during exam","invigilator":"INV002","action_taken":"written_warning","severity":"HIGH"},
]

EXAM_HALLS = [
    {"hall_id":"HALL-A","name":"Hall A","capacity":60,"block":"Academic Block 1","floor":1,"qr_code":"HALL-A-QR-2025"},
    {"hall_id":"HALL-B","name":"Hall B","capacity":80,"block":"Academic Block 1","floor":2,"qr_code":"HALL-B-QR-2025"},
    {"hall_id":"HALL-C","name":"Hall C","capacity":50,"block":"Academic Block 2","floor":1,"qr_code":"HALL-C-QR-2025"},
    {"hall_id":"HALL-D","name":"Hall D","capacity":40,"block":"Academic Block 2","floor":2,"qr_code":"HALL-D-QR-2025"},
]

INVIGILATORS = [
    {"id":"INV001","name":"Prof. Dr. Khalid Mahmood","designation":"Associate Professor","department":"Computer Science","contact":"0300-9988776"},
    {"id":"INV002","name":"Ms. Sehrish Farhan","designation":"Lecturer","department":"Electrical Engineering","contact":"0311-8877665"},
    {"id":"INV003","name":"Mr. Tahir Nawaz","designation":"Lab Instructor","department":"Business Administration","contact":"0322-7766554"},
]

CHALLAN_RECORDS = [
    {"challan_id":"CH001","student_id":"STU002","amount":25000,"submission_date":"2025-04-10","status":"paid","bank":"HBL","transaction_ref":"HBL-2025-78432"},
    {"challan_id":"CH002","student_id":"STU004","amount":27000,"submission_date":"2025-04-12","status":"paid","bank":"MCB","transaction_ref":"MCB-2025-56123"},
    {"challan_id":"CH003","student_id":"STU007","amount":27000,"submission_date":"2025-04-08","status":"paid","bank":"UBL","transaction_ref":"UBL-2025-90211"},
    {"challan_id":"CH004","student_id":"STU009","amount":25000,"submission_date":"2025-04-14","status":"paid","bank":"Allied Bank","transaction_ref":"ABL-2025-34521"},
    {"challan_id":"CH005","student_id":"STU011","amount":27000,"submission_date":"2025-04-09","status":"paid","bank":"HBL","transaction_ref":"HBL-2025-11234"},
    {"challan_id":"CH006","student_id":"STU013","amount":27000,"submission_date":"2025-04-11","status":"paid","bank":"Meezan Bank","transaction_ref":"MBL-2025-67890"},
    {"challan_id":"CH007","student_id":"STU015","amount":27000,"submission_date":"2025-04-07","status":"paid","bank":"MCB","transaction_ref":"MCB-2025-22345"},
    {"challan_id":"CH008","student_id":"STU017","amount":25000,"submission_date":"2025-04-13","status":"paid","bank":"UBL","transaction_ref":"UBL-2025-44567"},
    {"challan_id":"CH009","student_id":"STU019","amount":27000,"submission_date":"2025-04-10","status":"paid","bank":"HBL","transaction_ref":"HBL-2025-99876"},
    {"challan_id":"CH010","student_id":"STU020","amount":22000,"submission_date":"2025-04-06","status":"paid","bank":"Sadapay","transaction_ref":"SAP-2025-55123"},
    {"challan_id":"CH011","student_id":"STU022","amount":27000,"submission_date":"2025-04-11","status":"paid","bank":"Allied Bank","transaction_ref":"ABL-2025-78654"},
    {"challan_id":"CH012","student_id":"STU024","amount":27000,"submission_date":"2025-04-09","status":"paid","bank":"Meezan Bank","transaction_ref":"MBL-2025-33412"},
    {"challan_id":"CH-P001","student_id":"STU001","amount":25000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P002","student_id":"STU003","amount":27000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P003","student_id":"STU005","amount":25000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P004","student_id":"STU008","amount":22000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P005","student_id":"STU010","amount":22000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P006","student_id":"STU012","amount":25000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P007","student_id":"STU014","amount":22000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P008","student_id":"STU016","amount":22000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P009","student_id":"STU018","amount":27000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P010","student_id":"STU021","amount":25000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P011","student_id":"STU023","amount":25000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
    {"challan_id":"CH-P012","student_id":"STU025","amount":22000,"submission_date":None,"status":"unpaid","bank":None,"transaction_ref":None},
]