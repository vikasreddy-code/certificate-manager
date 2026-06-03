# Digital Certificate Management System

A complete Digital Certificate Management System built using Flask (Python) as the backend, MySQL as the database, and HTML/CSS/JavaScript with Bootstrap for the frontend. This project is ideal for a B.Tech CSE (Cyber Security) mini project.

## Features
- **User Authentication**: Secure session-based registration, login, and logout. Passwords are hashed using Werkzeug security.
- **Role-based Access**: Three distinct roles: `Admin`, `Issuer`, and `User`.
- **Certificate Issuance**: Issuers can generate and issue new certificates using predefined templates.
- **Certificate Verification**: A public verification portal where anyone can verify a certificate by its unique ID.
- **Secure Architecture**: Validates inputs, uses parameterized SQL queries to prevent SQL Injection, and hashes passwords to ensure security best practices.

## System Workflow
1. **Registration**: Institutions register as `Issuer` providing organization details. Students register as standard `User`.
2. **Setup**: Admins initialize digital templates in the system.
3. **Issuance**: An Issuer logs in and fills out the 'Issue Certificate' form. They select a template and provide the recipient's details. Once submitted, the certificate is securely stored as a 'Verified' record in the database.
4. **Verification**: Anyone with the Certificate ID can go to the `/verify` route and input the ID. The system queries the database and verifies the authenticity, securely logging the verification attempt via the requester's IP.

## Setup Instructions

### 1. Database Setup
1. Ensure MySQL Server is running on your machine.
2. Open your MySQL client (or phpMyAdmin) and execute the provided `database.sql` script:
   ```sql
   source /path/to/database.sql;
   ```
3. This will create the `cert_management` database, its tables, and insert sample data (including an admin account, demo issuer, demo user, demo template, and one verified certificate ID: `CERT-SRM-2026-001`).

### 2. Backend Setup
1. Ensure Python 3.8+ is installed.
2. Open a terminal in the project directory (e.g., `e:/cert management`).
3. Create and activate a Virtual Environment (recommended):
   ```bash
   python -m venv venv
   venv\Scripts\activate  # On Windows
   ```
4. Install the backend dependencies:
   ```bash
   pip install -r requirements.txt
   ```

### 3. Application Configuration
Ensure your local MySQL credentials match those in `config.py`. By default it expects:
- Host: `localhost`
- User: `root`
- Password: `''` (no password)

You can set Environment Variables (`MYSQL_USER`, `MYSQL_PASSWORD`) if your local database setup differs.

### 4. Running the Application
Start the Flask development server:
```bash
python app.py
```
Open a web browser and navigate to [http://127.0.0.1:5000/](http://127.0.0.1:5000/).

## Login Credentials (Sample Data)
All passwords for the sample data generated in `database.sql` are **`password123`**.
- **Admin**: Username `admin`
- **Issuer**: Username `srm_issuer` (SRM Institute of Science and Technology)
- **User**: Username `student_john`
