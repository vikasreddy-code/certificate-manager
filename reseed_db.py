"""Quick script to drop and re-create the cert_management database from database.sql"""
import mysql.connector

db = mysql.connector.connect(
    host='localhost',
    user='root',
    password='Qwertyuiop@0000'
)
cursor = db.cursor()

# Drop and recreate
cursor.execute("DROP DATABASE IF EXISTS cert_management")
db.commit()
print("Old database dropped.")

# Read and execute database.sql
with open('database.sql', 'r') as f:
    sql = f.read()

for statement in sql.split(';'):
    statement = statement.strip()
    if statement:
        try:
            cursor.execute(statement)
            db.commit()
        except Exception as e:
            print(f"Error: {e}")
            print(f"Statement: {statement[:80]}...")

print("Database re-seeded successfully!")
print("\nYou can now log in with any of these accounts (password: admin123):")
print("  admin       / admin123  (Admin role)")
print("  srm_issuer  / admin123  (Issuer role)")
print("  student_john/ admin123  (User role)")

cursor.close()
db.close()
