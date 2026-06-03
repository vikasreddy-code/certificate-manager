-- ===========================================================================
-- SQL COMMANDS FOR cert_management DATABASE
-- Covers: DML, DDL/Constraints, SET Operations, Subqueries,
--         Joins, Views, Functions, Triggers, Cursors, Exception Handling
-- ===========================================================================

USE cert_management;

-- ===========================
-- 1. DML (Data Manipulation Language)
-- ===========================

-- 1.1 INSERT - Add a new user
INSERT INTO User (username, email, password_hash, role) VALUES
('jane_smith', 'jane.smith@student.srmist.edu.in',
 'scrypt:32768:8:1$hUQqx50NfC57mS5s$05a81ca8379ba9dce8356f91ee9eb26fc2630713beae205a2cd1c7885b5cdba8', 'User');

-- 1.2 INSERT - Add a new certificate
INSERT INTO Certificate (certificate_id, recipient_name, recipient_email, course_name, issue_date, issuer_id, template_id, status) VALUES
('CERT-SRM-2026-002', 'Jane Smith', 'jane.smith@student.srmist.edu.in', 'B.Tech IT', '2026-06-01', 1, 1, 'Pending');

-- 1.3 UPDATE - Update a certificate status from Pending to Verified
UPDATE Certificate
SET status = 'Verified'
WHERE certificate_id = 'CERT-SRM-2026-002';

-- 1.4 UPDATE - Update user email
UPDATE User
SET email = 'john.updated@student.srmist.edu.in'
WHERE username = 'student_john';

-- 1.5 DELETE - Delete a verification record
DELETE FROM Verification
WHERE id = 1;

-- 1.6 DELETE - Delete a user (cascades to related Issuer records)
DELETE FROM User
WHERE username = 'jane_smith';

-- 1.7 SELECT - Retrieve all certificates with status 'Verified'
SELECT * FROM Certificate
WHERE status = 'Verified';

-- 1.8 SELECT - Retrieve users created in the last 30 days
SELECT id, username, email, role, created_at
FROM User
WHERE created_at >= NOW() - INTERVAL 30 DAY;


-- ===========================
-- 2. DDL & CONSTRAINTS
-- ===========================

-- 2.1 ALTER TABLE - Add a new column
ALTER TABLE User
ADD COLUMN email VARCHAR(100) NOT NULL UNIQUE;

-- 2.2 ALTER TABLE - Modify column data type
ALTER TABLE Certificate
MODIFY course_name VARCHAR(150) NOT NULL;

-- 2.3 ALTER TABLE - Add a CHECK constraint
ALTER TABLE Certificate
ADD CONSTRAINT chk_issue_date CHECK (issue_date <= CURDATE());

-- 2.4 ALTER TABLE - Add a default value
ALTER TABLE Certificate
ALTER COLUMN status SET DEFAULT 'Pending';

-- 2.5 ALTER TABLE - Drop a column
ALTER TABLE User
DROP COLUMN email;

-- 2.6 CREATE INDEX - Index on recipient_email for fast lookups
CREATE INDEX idx_cert_recipient_email ON Certificate(recipient_email);

-- 2.7 DROP INDEX
DROP INDEX idx_cert_recipient_email ON Certificate;

-- 2.8 TRUNCATE - Remove all records from Verification (keeps structure)
TRUNCATE TABLE Verification;


-- ===========================
-- 3. SET OPERATIONS
-- ===========================

-- 3.1 UNION - All distinct emails from User and Certificate tables
SELECT email AS email_address FROM User
UNION
SELECT recipient_email AS email_address FROM Certificate;

-- 3.2 UNION ALL - All emails (with duplicates)
SELECT email AS email_address FROM User
UNION ALL
SELECT recipient_email AS email_address FROM Certificate;

-- 3.3 INTERSECT (simulated) - Emails present in both User and Certificate
SELECT U.email
FROM User U
WHERE U.email IN (SELECT C.recipient_email FROM Certificate C);

-- 3.4 EXCEPT / MINUS (simulated) - Users who have NOT received any certificate
SELECT U.email
FROM User U
WHERE U.email NOT IN (SELECT C.recipient_email FROM Certificate C);


-- ===========================
-- 4. SUBQUERIES
-- ===========================

-- 4.1 Scalar Subquery - Certificate with the latest issue date
SELECT * FROM Certificate
WHERE issue_date = (SELECT MAX(issue_date) FROM Certificate);

-- 4.2 IN Subquery - Users who are also issuers
SELECT username, email, role FROM User
WHERE id IN (SELECT user_id FROM Issuer);

-- 4.3 NOT IN Subquery - Certificates that have never been verified
SELECT certificate_id, recipient_name, status FROM Certificate
WHERE id NOT IN (SELECT certificate_id FROM Verification);

-- 4.4 EXISTS Subquery - Issuers who have issued at least one certificate
SELECT I.organization_name
FROM Issuer I
WHERE EXISTS (
    SELECT 1 FROM Certificate C WHERE C.issuer_id = I.id
);

-- 4.5 Correlated Subquery - Each issuer with their total certificate count
SELECT I.organization_name,
    (SELECT COUNT(*) FROM Certificate C WHERE C.issuer_id = I.id) AS total_certificates
FROM Issuer I;

-- 4.6 Subquery in FROM (Derived Table) - Average certificates per issuer
SELECT AVG(cert_count) AS avg_certificates_per_issuer
FROM (
    SELECT issuer_id, COUNT(*) AS cert_count
    FROM Certificate
    GROUP BY issuer_id
) AS issuer_stats;


-- ===========================
-- 5. JOINS
-- ===========================

-- 5.1 INNER JOIN - Certificates with issuer organization details
SELECT C.certificate_id, C.recipient_name, C.course_name, C.status,
       I.organization_name
FROM Certificate C
INNER JOIN Issuer I ON C.issuer_id = I.id;

-- 5.2 LEFT JOIN - All users with their issuer info (NULL if not an issuer)
SELECT U.username, U.email, U.role,
       I.organization_name
FROM User U
LEFT JOIN Issuer I ON U.id = I.user_id;

-- 5.3 RIGHT JOIN - All issuers with their user account info
SELECT U.username, U.role,
       I.organization_name, I.contact_info
FROM User U
RIGHT JOIN Issuer I ON U.id = I.user_id;

-- 5.4 CROSS JOIN - All possible user-template combinations
SELECT U.username, T.name AS template_name
FROM User U
CROSS JOIN Template T;

-- 5.5 SELF JOIN (simulated) - Users sharing the same role
SELECT A.username AS user_1, B.username AS user_2, A.role
FROM User A
JOIN User B ON A.role = B.role AND A.id < B.id;

-- 5.6 Multi-table JOIN - Full certificate details with issuer, user, and template
SELECT C.certificate_id, C.recipient_name, C.course_name, C.issue_date, C.status,
       I.organization_name AS issuer_organization,
       U.username AS issuer_username,
       T.name AS template_name
FROM Certificate C
JOIN Issuer I ON C.issuer_id = I.id
JOIN User U ON I.user_id = U.id
JOIN Template T ON C.template_id = T.id;

-- 5.7 JOIN with Verification - Certificates along with verification status
SELECT C.certificate_id, C.recipient_name,
       V.verification_date, V.verified_by_ip, V.status AS verification_status
FROM Certificate C
LEFT JOIN Verification V ON C.id = V.certificate_id;


-- ===========================
-- 6. VIEWS
-- ===========================

-- 6.1 View - Certificate summary with issuer details
CREATE OR REPLACE VIEW vw_certificate_summary AS
SELECT C.certificate_id, C.recipient_name, C.recipient_email,
       C.course_name, C.issue_date, C.status,
       I.organization_name AS issuing_organization
FROM Certificate C
JOIN Issuer I ON C.issuer_id = I.id;

-- Query the view
SELECT * FROM vw_certificate_summary;

-- 6.2 View - User roles overview
CREATE OR REPLACE VIEW vw_user_roles AS
SELECT U.id, U.username, U.email, U.role, U.created_at,
       CASE
           WHEN I.id IS NOT NULL THEN I.organization_name
           ELSE 'N/A'
       END AS organization
FROM User U
LEFT JOIN Issuer I ON U.id = I.user_id;

-- Query the view
SELECT * FROM vw_user_roles;

-- 6.3 View - Verification log
CREATE OR REPLACE VIEW vw_verification_log AS
SELECT V.id AS verification_id,
       C.certificate_id, C.recipient_name,
       V.verified_by_ip, V.verification_date, V.status
FROM Verification V
JOIN Certificate C ON V.certificate_id = C.id;

-- Query the view
SELECT * FROM vw_verification_log;

-- 6.4 Drop a view
DROP VIEW IF EXISTS vw_verification_log;


-- ===========================
-- 7. AGGREGATE FUNCTIONS & GROUP BY
-- ===========================

-- 7.1 COUNT - Total certificates per status
SELECT status, COUNT(*) AS total
FROM Certificate
GROUP BY status;

-- 7.2 COUNT with HAVING - Issuers with more than 1 certificate
SELECT issuer_id, COUNT(*) AS cert_count
FROM Certificate
GROUP BY issuer_id
HAVING COUNT(*) > 1;

-- 7.3 MIN/MAX - Earliest and latest certificate issue dates
SELECT MIN(issue_date) AS earliest_issue, MAX(issue_date) AS latest_issue
FROM Certificate;

-- 7.4 COUNT - Total verifications per certificate
SELECT C.certificate_id, C.recipient_name, COUNT(V.id) AS verification_count
FROM Certificate C
LEFT JOIN Verification V ON C.id = V.certificate_id
GROUP BY C.id, C.certificate_id, C.recipient_name;


-- ===========================
-- 8. STORED FUNCTIONS
-- ===========================

-- 8.1 Function - Get total certificates issued by a specific issuer
DELIMITER //
CREATE FUNCTION fn_get_certificate_count(p_issuer_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE cert_count INT;
    SELECT COUNT(*) INTO cert_count
    FROM Certificate
    WHERE issuer_id = p_issuer_id;
    RETURN cert_count;
END //
DELIMITER ;

-- Usage
SELECT fn_get_certificate_count(1) AS total_certificates_by_issuer_1;

-- 8.2 Function - Get user role by username
DELIMITER //
CREATE FUNCTION fn_get_user_role(p_username VARCHAR(50))
RETURNS VARCHAR(10)
DETERMINISTIC
BEGIN
    DECLARE user_role VARCHAR(10);
    SELECT role INTO user_role
    FROM User
    WHERE username = p_username;
    RETURN user_role;
END //
DELIMITER ;

-- Usage
SELECT fn_get_user_role('admin') AS admin_role;

-- 8.3 Function - Check if a certificate is verified (returns 'Yes'/'No')
DELIMITER //
CREATE FUNCTION fn_is_verified(p_cert_id VARCHAR(50))
RETURNS VARCHAR(3)
DETERMINISTIC
BEGIN
    DECLARE cert_status ENUM('Pending', 'Verified', 'Revoked');
    SELECT status INTO cert_status
    FROM Certificate
    WHERE certificate_id = p_cert_id;
    IF cert_status = 'Verified' THEN
        RETURN 'Yes';
    ELSE
        RETURN 'No';
    END IF;
END //
DELIMITER ;

-- Usage
SELECT fn_is_verified('CERT-SRM-2026-001') AS is_verified;


-- ===========================
-- 9. STORED PROCEDURES
-- ===========================

-- 9.1 Procedure - Issue a new certificate
DELIMITER //
CREATE PROCEDURE sp_issue_certificate(
    IN p_cert_id VARCHAR(50),
    IN p_name VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_course VARCHAR(100),
    IN p_issuer_id INT,
    IN p_template_id INT
)
BEGIN
    INSERT INTO Certificate (certificate_id, recipient_name, recipient_email, course_name, issue_date, issuer_id, template_id, status)
    VALUES (p_cert_id, p_name, p_email, p_course, CURDATE(), p_issuer_id, p_template_id, 'Pending');
END //
DELIMITER ;

-- Usage
CALL sp_issue_certificate('CERT-SRM-2026-003', 'Alice Brown', 'alice@student.srmist.edu.in', 'M.Tech AI', 1, 1);

-- 9.2 Procedure - Revoke a certificate by ID
DELIMITER //
CREATE PROCEDURE sp_revoke_certificate(
    IN p_cert_id VARCHAR(50)
)
BEGIN
    UPDATE Certificate
    SET status = 'Revoked'
    WHERE certificate_id = p_cert_id;
END //
DELIMITER ;

-- Usage
CALL sp_revoke_certificate('CERT-SRM-2026-003');


-- ===========================
-- 10. TRIGGERS
-- ===========================

-- 10.1 AFTER INSERT Trigger - Auto-log verification when a certificate is verified
DELIMITER //
CREATE TRIGGER trg_after_cert_verified
AFTER UPDATE ON Certificate
FOR EACH ROW
BEGIN
    IF NEW.status = 'Verified' AND OLD.status != 'Verified' THEN
        INSERT INTO Verification (certificate_id, verified_by_ip, status)
        VALUES (NEW.id, '0.0.0.0', 'Valid');
    END IF;
END //
DELIMITER ;

-- 10.2 BEFORE INSERT Trigger - Prevent inserting certificates with future issue dates
DELIMITER //
CREATE TRIGGER trg_before_cert_insert
BEFORE INSERT ON Certificate
FOR EACH ROW
BEGIN
    IF NEW.issue_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Issue date cannot be in the future';
    END IF;
END //
DELIMITER ;

-- 10.3 AFTER DELETE Trigger - Log deleted user info (requires an audit table)
CREATE TABLE IF NOT EXISTS User_Audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    deleted_user_id INT,
    deleted_username VARCHAR(50),
    deleted_role VARCHAR(10),
    deleted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //
CREATE TRIGGER trg_after_user_delete
AFTER DELETE ON User
FOR EACH ROW
BEGIN
    INSERT INTO User_Audit (deleted_user_id, deleted_username, deleted_role)
    VALUES (OLD.id, OLD.username, OLD.role);
END //
DELIMITER ;


-- ===========================
-- 11. CURSORS
-- ===========================

-- 11.1 Cursor - Loop through all certificates and print info
DELIMITER //
CREATE PROCEDURE sp_list_all_certificates()
BEGIN
    DECLARE v_cert_id VARCHAR(50);
    DECLARE v_name VARCHAR(100);
    DECLARE v_status VARCHAR(10);
    DECLARE done INT DEFAULT FALSE;

    DECLARE cert_cursor CURSOR FOR
        SELECT certificate_id, recipient_name, status FROM Certificate;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cert_cursor;

    read_loop: LOOP
        FETCH cert_cursor INTO v_cert_id, v_name, v_status;
        IF done THEN
            LEAVE read_loop;
        END IF;
        -- Process each row (here we just SELECT it as output)
        SELECT v_cert_id AS CertificateID, v_name AS RecipientName, v_status AS Status;
    END LOOP;

    CLOSE cert_cursor;
END //
DELIMITER ;

-- Usage
CALL sp_list_all_certificates();

-- 11.2 Cursor - Count verified certificates per issuer
DELIMITER //
CREATE PROCEDURE sp_verified_count_per_issuer()
BEGIN
    DECLARE v_issuer_id INT;
    DECLARE v_org_name VARCHAR(100);
    DECLARE v_count INT;
    DECLARE done INT DEFAULT FALSE;

    DECLARE issuer_cursor CURSOR FOR
        SELECT id, organization_name FROM Issuer;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    CREATE TEMPORARY TABLE IF NOT EXISTS temp_issuer_stats (
        organization_name VARCHAR(100),
        verified_count INT
    );

    OPEN issuer_cursor;

    issuer_loop: LOOP
        FETCH issuer_cursor INTO v_issuer_id, v_org_name;
        IF done THEN
            LEAVE issuer_loop;
        END IF;

        SELECT COUNT(*) INTO v_count
        FROM Certificate
        WHERE issuer_id = v_issuer_id AND status = 'Verified';

        INSERT INTO temp_issuer_stats VALUES (v_org_name, v_count);
    END LOOP;

    CLOSE issuer_cursor;

    SELECT * FROM temp_issuer_stats;
    DROP TEMPORARY TABLE IF EXISTS temp_issuer_stats;
END //
DELIMITER ;

-- Usage
CALL sp_verified_count_per_issuer();


-- ===========================
-- 12. EXCEPTION HANDLING
-- ===========================

-- 12.1 Exception Handling - Safely insert a user with duplicate check
DELIMITER //
CREATE PROCEDURE sp_safe_insert_user(
    IN p_username VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_password_hash VARCHAR(255),
    IN p_role VARCHAR(10)
)
BEGIN
    DECLARE CONTINUE HANDLER FOR 1062
    BEGIN
        SELECT CONCAT('ERROR: Duplicate entry for username "', p_username, '" or email "', p_email, '"') AS error_message;
    END;

    INSERT INTO User (username, email, password_hash, role)
    VALUES (p_username, p_email, p_password_hash, p_role);

    SELECT CONCAT('User "', p_username, '" inserted successfully.') AS success_message;
END //
DELIMITER ;

-- Usage (will fail gracefully if duplicate)
CALL sp_safe_insert_user('admin', 'admin@srmist.edu.in', 'somehash', 'Admin');

-- 12.2 Exception Handling - Verify a certificate with error handling
DELIMITER //
CREATE PROCEDURE sp_verify_certificate(
    IN p_cert_id VARCHAR(50),
    IN p_ip VARCHAR(45)
)
BEGIN
    DECLARE v_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'ERROR: An unexpected error occurred during verification.' AS error_message;
    END;

    DECLARE EXIT HANDLER FOR NOT FOUND
    BEGIN
        SELECT CONCAT('ERROR: Certificate "', p_cert_id, '" not found.') AS error_message;
    END;

    START TRANSACTION;

    SELECT id INTO v_id FROM Certificate WHERE certificate_id = p_cert_id;

    UPDATE Certificate SET status = 'Verified' WHERE id = v_id;

    INSERT INTO Verification (certificate_id, verified_by_ip, status)
    VALUES (v_id, p_ip, 'Valid');

    COMMIT;
    SELECT CONCAT('Certificate "', p_cert_id, '" verified successfully.') AS success_message;
END //
DELIMITER ;

-- Usage
CALL sp_verify_certificate('CERT-SRM-2026-001', '192.168.1.200');

-- 12.3 Exception Handling - Custom SIGNAL for invalid role
DELIMITER //
CREATE PROCEDURE sp_validate_role(
    IN p_role VARCHAR(10)
)
BEGIN
    IF p_role NOT IN ('Admin', 'Issuer', 'User') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid role. Must be Admin, Issuer, or User.';
    ELSE
        SELECT CONCAT('Role "', p_role, '" is valid.') AS result;
    END IF;
END //
DELIMITER ;

-- Usage
CALL sp_validate_role('SuperAdmin');  -- Will throw error
CALL sp_validate_role('Admin');       -- Will succeed


-- ===========================
-- 13. GRANT & REVOKE (DCL)
-- ===========================

-- 13.1 Create a read-only user
CREATE USER IF NOT EXISTS 'cert_reader'@'localhost' IDENTIFIED BY 'ReadOnly@123';
GRANT SELECT ON cert_management.* TO 'cert_reader'@'localhost';

-- 13.2 Create an issuer-level user with limited permissions
CREATE USER IF NOT EXISTS 'cert_issuer'@'localhost' IDENTIFIED BY 'Issuer@123';
GRANT SELECT, INSERT, UPDATE ON cert_management.Certificate TO 'cert_issuer'@'localhost';
GRANT SELECT ON cert_management.Template TO 'cert_issuer'@'localhost';

-- 13.3 Revoke permissions
REVOKE INSERT, UPDATE ON cert_management.Certificate FROM 'cert_issuer'@'localhost';

-- 13.4 Apply privilege changes
FLUSH PRIVILEGES;


-- ===========================================================================
-- END OF SQL COMMANDS
-- ===========================================================================
