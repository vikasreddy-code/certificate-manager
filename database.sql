CREATE DATABASE IF NOT EXISTS cert_management;
USE cert_management;


CREATE TABLE IF NOT EXISTS User (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('Admin', 'Issuer', 'User') NOT NULL DEFAULT 'User',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS Issuer (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    organization_name VARCHAR(100) NOT NULL,
    contact_info VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES User(id) ON DELETE CASCADE
);


CREATE TABLE IF NOT EXISTS Template (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    layout_path VARCHAR(255) NOT NULL,
    created_by INT,
    FOREIGN KEY (created_by) REFERENCES User(id) ON DELETE SET NULL
);


CREATE TABLE IF NOT EXISTS Certificate (
    id INT AUTO_INCREMENT PRIMARY KEY,
    certificate_id VARCHAR(50) NOT NULL UNIQUE,
    recipient_name VARCHAR(100) NOT NULL,
    recipient_email VARCHAR(100) NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    issue_date DATE NOT NULL,
    issuer_id INT NOT NULL,
    template_id INT NOT NULL,
    status ENUM('Pending', 'Verified', 'Revoked') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (issuer_id) REFERENCES Issuer(id) ON DELETE CASCADE,
    FOREIGN KEY (template_id) REFERENCES Template(id) ON DELETE CASCADE
);


CREATE TABLE IF NOT EXISTS Verification (
    id INT AUTO_INCREMENT PRIMARY KEY,
    certificate_id INT NOT NULL,
    verified_by_ip VARCHAR(45),
    verification_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Valid', 'Invalid') NOT NULL,
    FOREIGN KEY (certificate_id) REFERENCES Certificate(id) ON DELETE CASCADE
);


INSERT IGNORE INTO User (id, username, email, password_hash, role) VALUES
(1, 'admin', 'admin@srmist.edu.in', 'scrypt:32768:8:1$jZFteTZdFBBerDNj$ae751342974909a65ba33d49f5deb3953eaa2af55ddd4592b6124108e9a62b2150e7801731c3c2ab96c1521daa46c31f5361240fa8f1db5c85f353e505f19ed7', 'Admin'),
(2, 'srm_issuer', 'issuer@srmist.edu.in', 'scrypt:32768:8:1$jZFteTZdFBBerDNj$ae751342974909a65ba33d49f5deb3953eaa2af55ddd4592b6124108e9a62b2150e7801731c3c2ab96c1521daa46c31f5361240fa8f1db5c85f353e505f19ed7', 'Issuer'),
(3, 'student_john', 'john.doe@student.srmist.edu.in', 'scrypt:32768:8:1$jZFteTZdFBBerDNj$ae751342974909a65ba33d49f5deb3953eaa2af55ddd4592b6124108e9a62b2150e7801731c3c2ab96c1521daa46c31f5361240fa8f1db5c85f353e505f19ed7', 'User');

INSERT IGNORE INTO Issuer (id, user_id, organization_name, contact_info) VALUES
(1, 2, 'SRM Institute of Science and Technology', 'registrar@srmist.edu.in');

INSERT IGNORE INTO Template (id, name, layout_path, created_by) VALUES
(1, 'Standard B.Tech Certificate', 'static/images/template_btech.png', 1);

INSERT IGNORE INTO Certificate (id, certificate_id, recipient_name, recipient_email, course_name, issue_date, issuer_id, template_id, status) VALUES
(1, 'CERT-SRM-2026-001', 'John Doe', 'john.doe@student.srmist.edu.in', 'B.Tech CSE (Cyber Security)', '2026-05-15', 1, 1, 'Verified');

INSERT IGNORE INTO Verification (id, certificate_id, verified_by_ip, status) VALUES
(1, 1, '192.168.1.100', 'Valid');
