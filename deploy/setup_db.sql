-- Run this on your RDS MySQL instance
-- Connect: mysql -h YOUR_RDS_ENDPOINT -u intel -pintel123

CREATE DATABASE IF NOT EXISTS intel;
USE intel;

CREATE TABLE IF NOT EXISTS employees (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(100) UNIQUE NOT NULL,
    department  VARCHAR(100) NOT NULL,
    position    VARCHAR(100) NOT NULL,
    salary      DECIMAL(10,2) NOT NULL,
    joined_date DATE NOT NULL
);

-- Sample data to test
INSERT INTO employees (name, email, department, position, salary, joined_date) VALUES
('Deepa Sharma',   'deepa@company.com',   'DevOps',      'Cloud Engineer',       75000, '2024-01-15'),
('Rahul Verma',    'rahul@company.com',    'Engineering', 'Software Engineer',    65000, '2024-03-01'),
('Priya Nair',     'priya@company.com',    'HR',          'HR Manager',           55000, '2023-11-10'),
('Amit Patel',     'amit@company.com',     'Finance',     'Financial Analyst',    60000, '2024-02-20'),
('Sneha Reddy',    'sneha@company.com',    'Marketing',   'Marketing Lead',       58000, '2023-09-05');

SELECT * FROM employees;
