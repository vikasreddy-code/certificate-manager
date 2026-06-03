import os

class Config:
    # Set the secret key for session management
    SECRET_KEY = os.environ.get('SECRET_KEY') or 'you-will-never-guess-certificate'
    
    # MySQL Database Configuration
    MYSQL_HOST = os.environ.get('MYSQL_HOST') or 'localhost'
    MYSQL_USER = os.environ.get('MYSQL_USER') or 'root'
    MYSQL_PASSWORD = os.environ.get('MYSQL_PASSWORD') or ''
    MYSQL_DB = os.environ.get('MYSQL_DB') or 'cert_management'
