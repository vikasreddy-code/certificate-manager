import mysql.connector

try:
    db = mysql.connector.connect(
        host='localhost',
        user='root',
        password='Qwertyuiop@0000',
        database='cert_management'
    )
    cursor = db.cursor()

    queries = [
        # New Certificates
        "INSERT IGNORE INTO Certificate (id, certificate_id, recipient_name, recipient_email, course_name, issue_date, issuer_id, template_id, status) VALUES (2, 'CERT-SRM-2026-002', 'Jane Smith', 'jane.smith@student.srmist.edu.in', 'B.Tech CSE (AI & ML)', '2026-05-16', 1, 1, 'Pending')",
        "INSERT IGNORE INTO Certificate (id, certificate_id, recipient_name, recipient_email, course_name, issue_date, issuer_id, template_id, status) VALUES (3, 'CERT-SRM-2026-003', 'Alice Johnson', 'alice.j@student.srmist.edu.in', 'B.Tech ECE', '2026-05-17', 1, 1, 'Revoked')",
        "INSERT IGNORE INTO Certificate (id, certificate_id, recipient_name, recipient_email, course_name, issue_date, issuer_id, template_id, status) VALUES (4, 'CERT-SRM-2026-004', 'Bob Williams', 'bob.w@student.srmist.edu.in', 'B.Tech Mechanical', '2026-05-18', 1, 1, 'Verified')",
        "INSERT IGNORE INTO Certificate (id, certificate_id, recipient_name, recipient_email, course_name, issue_date, issuer_id, template_id, status) VALUES (5, 'CERT-SRM-2026-005', 'Charlie Brown', 'charlie.b@student.srmist.edu.in', 'B.Tech Civil', '2026-05-19', 1, 1, 'Verified')",
        
        # Additional Verifications for the dashboard activity feed
        "INSERT IGNORE INTO Verification (id, certificate_id, verified_by_ip, status) VALUES (2, 4, '192.168.1.105', 'Valid')",
        "INSERT IGNORE INTO Verification (id, certificate_id, verified_by_ip, status) VALUES (3, 3, '192.168.1.106', 'Invalid')",
        "INSERT IGNORE INTO Verification (id, certificate_id, verified_by_ip, status) VALUES (4, 5, '192.168.1.107', 'Valid')"
    ]

    for q in queries:
        cursor.execute(q)
    
    db.commit()
    print("New data has been successfully appended to the live database!")

    cursor.close()
    db.close()
except Exception as e:
    print(f"Error connecting to or modifying the database: {e}")
