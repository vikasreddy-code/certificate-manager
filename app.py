from flask import Flask, render_template, request, redirect, url_for, flash, session, g
import mysql.connector
from werkzeug.security import generate_password_hash, check_password_hash
from functools import wraps
import os
from config import Config

app = Flask(__name__)
app.config.from_object(Config)

def get_db_connection():
    return mysql.connector.connect(
        host='localhost',
        user='root',
        password='Qwertyuiop@0000',
        database='cert_management'
    )

def login_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'user_id' not in session:
            flash('Please log in to access this page.', 'danger')
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated_function

def role_required(roles):
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            if session.get('role') not in roles and session.get('role') != 'Admin':
                flash('You do not have permission to access this page.', 'danger')
                return redirect(url_for('dashboard'))
            return f(*args, **kwargs)
        return decorated_function
    return decorator

@app.route('/')
def index():
    if 'user_id' in session:
        return redirect(url_for('dashboard'))
    return redirect(url_for('login'))

@app.route('/register', methods=['GET', 'POST'])
def register():
    if request.method == 'POST':
        username = request.form['username']
        email = request.form['email']
        password = request.form['password']
        role = request.form.get('role', 'User')

        db = get_db_connection()
        cursor = db.cursor(dictionary=True)

        cursor.execute("SELECT id FROM User WHERE username = %s OR email = %s", (username, email))
        if cursor.fetchone():
            flash('Username or email already exists.', 'warning')
            cursor.close()
            db.close()
            return redirect(url_for('register'))

        password_hash = generate_password_hash(password)
        cursor.execute("INSERT INTO User (username, email, password_hash, role) VALUES (%s, %s, %s, %s)",
                       (username, email, password_hash, role))
        db.commit()
        
        if role == 'Issuer':
            org_name = request.form.get('organization_name', 'Unknown Organization')
            contact_info = request.form.get('contact_info', '')
            user_id = cursor.lastrowid
            cursor.execute("INSERT INTO Issuer (user_id, organization_name, contact_info) VALUES (%s, %s, %s)",
                           (user_id, org_name, contact_info))
            db.commit()

        cursor.close()
        db.close()
        flash('Registration successful. Please log in.', 'success')
        return redirect(url_for('login'))
    return render_template('register.html')

@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        username = request.form['username']
        password = request.form['password']

        db = get_db_connection()
        cursor = db.cursor(dictionary=True)
        cursor.execute("SELECT * FROM User WHERE username = %s", (username,))
        user = cursor.fetchone()
        cursor.close()
        db.close()

        if user and check_password_hash(user['password_hash'], password):
            session['user_id'] = user['id']
            session['username'] = user['username']
            session['role'] = user['role']
            flash('Logged in successfully.', 'success')
            return redirect(url_for('dashboard'))
        else:
            flash('Invalid username or password.', 'danger')

    return render_template('login.html')

@app.route('/logout')
def logout():
    session.clear()
    flash('You have been logged out.', 'info')
    return redirect(url_for('login'))

@app.route('/dashboard')
@login_required
def dashboard():
    db = get_db_connection()
    cursor = db.cursor(dictionary=True)
    
    certificates = []
    stats = {'total': 0, 'verified': 0, 'pending': 0, 'revoked': 0,
             'total_verifications': 0, 'total_users': 0, 'total_issuers': 0}
    recent_verifications = []
    
    if session['role'] == 'Admin':
        cursor.execute("""
            SELECT c.*, i.organization_name 
            FROM Certificate c 
            JOIN Issuer i ON c.issuer_id = i.id
            ORDER BY c.issue_date DESC
        """)
        certificates = cursor.fetchall()
        
        # Admin-specific stats
        cursor.execute("SELECT COUNT(*) as cnt FROM User")
        stats['total_users'] = cursor.fetchone()['cnt']
        cursor.execute("SELECT COUNT(*) as cnt FROM Issuer")
        stats['total_issuers'] = cursor.fetchone()['cnt']
        
    elif session['role'] == 'Issuer':
        cursor.execute("SELECT id FROM Issuer WHERE user_id = %s", (session['user_id'],))
        issuer = cursor.fetchone()
        if issuer:
            cursor.execute("""
                SELECT c.*, t.name as template_name 
                FROM Certificate c 
                JOIN Template t ON c.template_id = t.id 
                WHERE c.issuer_id = %s
                ORDER BY c.issue_date DESC
            """, (issuer['id'],))
            certificates = cursor.fetchall()
            
    else:
        # For standard users, perhaps show certs mapped to their email, but we'll show all verified for demo
        cursor.execute("""
            SELECT c.*, i.organization_name 
            FROM Certificate c 
            JOIN Issuer i ON c.issuer_id = i.id 
            WHERE c.status = 'Verified'
            ORDER BY c.issue_date DESC
        """)
        certificates = cursor.fetchall()
    
    # Compute certificate stats
    stats['total'] = len(certificates)
    stats['verified'] = sum(1 for c in certificates if c['status'] == 'Verified')
    stats['pending'] = sum(1 for c in certificates if c['status'] == 'Pending')
    stats['revoked'] = sum(1 for c in certificates if c['status'] == 'Revoked')
    
    # Verification percentage
    if stats['total'] > 0:
        stats['verified_pct'] = round((stats['verified'] / stats['total']) * 100)
    else:
        stats['verified_pct'] = 0
    
    # Recent verification logs
    cursor.execute("""
        SELECT v.*, c.certificate_id as cert_code, c.recipient_name
        FROM Verification v
        JOIN Certificate c ON v.certificate_id = c.id
        ORDER BY v.verification_date DESC
        LIMIT 5
    """)
    recent_verifications = cursor.fetchall()
    stats['total_verifications'] = len(recent_verifications)
    
    # Count all verifications
    cursor.execute("SELECT COUNT(*) as cnt FROM Verification")
    stats['total_verifications'] = cursor.fetchone()['cnt']
        
    cursor.close()
    db.close()
    return render_template('dashboard.html', certificates=certificates, stats=stats,
                           recent_verifications=recent_verifications)

@app.route('/issue_certificate', methods=['GET', 'POST'])
@login_required
@role_required(['Issuer'])
def issue_certificate():
    db = get_db_connection()
    cursor = db.cursor(dictionary=True)
    
    if request.method == 'POST':
        cert_id = request.form['certificate_id']
        recipient_name = request.form['recipient_name']
        recipient_email = request.form['recipient_email']
        course_name = request.form['course_name']
        issue_date = request.form['issue_date']
        template_id = request.form['template_id']
        
        cursor.execute("SELECT id FROM Issuer WHERE user_id = %s", (session['user_id'],))
        issuer = cursor.fetchone()
        
        if not issuer:
            flash('Issuer profile not found.', 'danger')
            return redirect(url_for('dashboard'))
            
        try:
            cursor.execute("""
                INSERT INTO Certificate (certificate_id, recipient_name, recipient_email, course_name, issue_date, issuer_id, template_id, status)
                VALUES (%s, %s, %s, %s, %s, %s, %s, 'Verified')
            """, (cert_id, recipient_name, recipient_email, course_name, issue_date, issuer['id'], template_id))
            db.commit()
            flash(f'Certificate {cert_id} issued successfully.', 'success')
            return redirect(url_for('dashboard'))
        except mysql.connector.Error as err:
            flash(f"Database Error: {err}", 'danger')
            
    cursor.execute("SELECT * FROM Template")
    templates = cursor.fetchall()
    cursor.close()
    db.close()
    return render_template('issuer.html', templates=templates)

@app.route('/verify', methods=['GET', 'POST'])
def verify():
    if request.method == 'POST':
        cert_id = request.form['certificate_id']
        return redirect(url_for('verify_result', certificate_id=cert_id))
    return render_template('verify.html')

@app.route('/verify/<certificate_id>')
def verify_result(certificate_id):
    db = get_db_connection()
    cursor = db.cursor(dictionary=True)
    
    cursor.execute("""
        SELECT c.*, i.organization_name, t.name as template_name 
        FROM Certificate c
        JOIN Issuer i ON c.issuer_id = i.id
        JOIN Template t ON c.template_id = t.id
        WHERE c.certificate_id = %s
    """, (certificate_id,))
    certificate = cursor.fetchone()
    
    # Log the verification attempt
    if certificate:
        cursor.execute("""
            INSERT INTO Verification (certificate_id, verified_by_ip, status)
            VALUES (%s, %s, 'Valid')
        """, (certificate['id'], request.remote_addr))
        db.commit()
    
    cursor.close()
    db.close()
    
    return render_template('verify.html', certificate=certificate, searched=True, query=certificate_id)

@app.route('/view_certificate/<int:id>')
def view_certificate(id):
    db = get_db_connection()
    cursor = db.cursor(dictionary=True)
    cursor.execute("""
        SELECT c.*, i.organization_name, i.contact_info, t.layout_path 
        FROM Certificate c
        JOIN Issuer i ON c.issuer_id = i.id
        JOIN Template t ON c.template_id = t.id
        WHERE c.id = %s
    """, (id,))
    certificate = cursor.fetchone()
    cursor.close()
    db.close()
    
    if not certificate:
        flash('Certificate not found.', 'danger')
        return redirect(url_for('dashboard'))
        
    return render_template('certificate.html', certificate=certificate)

@app.route('/upload_certificate', methods=['GET', 'POST'])
@login_required
@role_required(['Issuer'])
def upload_certificate():
    if request.method == 'POST':
        # Simulated upload process
        flash('CSV/Bulk upload functionality goes here. (Feature stubbed for demo)', 'info')
        return redirect(url_for('dashboard'))
    return render_template('upload.html')

@app.route('/download_certificate/<int:id>')
def download_certificate(id):
    flash('PDF Generation functionality would normally trigger here.', 'info')
    return redirect(url_for('view_certificate', id=id))

if __name__ == '__main__':
    app.run(debug=True, port=5000)
