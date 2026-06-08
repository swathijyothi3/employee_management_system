CREATE DATABASE EMPLOYEE_MANAGEMENT_SYSTEM;
USE EMPLOYEE_MANAGEMENT_SYSTEM;
-- TABLE 1. JOBDEPARTMENT
SELECT * FROM JOBDEPARTMENT;
-- rename columns
ALTER TABLE jobdepartment
CHANGE JobID Job_ID INT;

-- modify data types
ALTER TABLE jobdepartment
MODIFY JobDept VARCHAR(50);

ALTER TABLE jobdepartment
MODIFY Name VARCHAR(100);

ALTER TABLE jobdepartment
MODIFY salaryrange VARCHAR(50);

-- add primary key
ALTER TABLE jobdepartment
ADD PRIMARY KEY (Job_ID);

-- TABLE 2.SALARY_BONUS
-- Rename columns
ALTER TABLE salary_bonus CHANGE SalaryID salary_ID INT;
ALTER TABLE salary_bonus CHANGE JobID Job_ID INT;

-- Modify data types
ALTER TABLE salary_bonus MODIFY Amount DECIMAL(10,2);
ALTER TABLE salary_bonus MODIFY Annual DECIMAL(10,2);
ALTER TABLE salary_bonus MODIFY Bonus DECIMAL(10,2);

-- Add primary key
ALTER TABLE salary_bonus ADD PRIMARY KEY (salary_ID);

-- Add foreign key (only if JobDepartment has Job_ID)
ALTER TABLE salary_bonus
ADD CONSTRAINT fk_salary_job 
FOREIGN KEY (Job_ID) REFERENCES JobDepartment(Job_ID)
ON DELETE CASCADE ON UPDATE CASCADE;
SHOW CREATE TABLE SALARY_BONUS;

-- TABLE 3.EMPLOYEE
SELECT * FROM EMPLOYEE;
SHOW CREATE TABLE EMPLOYEE;
SELECT EmpEmail, COUNT(*) 
FROM Employee
GROUP BY EmpEmail
HAVING COUNT(*) > 1;
SELECT JobID 
FROM Employee
WHERE JobID NOT IN (SELECT Job_ID FROM JobDepartment);
-- Rename columns
ALTER TABLE Employee CHANGE EmpID Emp_ID INT;
ALTER TABLE Employee CHANGE FirstName First_Name VARCHAR(50);
ALTER TABLE Employee CHANGE LastName Last_Name VARCHAR(50);
ALTER TABLE Employee CHANGE ContactAddress Contact_Address VARCHAR(255);
ALTER TABLE Employee CHANGE EmpEmail Emp_Email VARCHAR(100);
ALTER TABLE Employee CHANGE EmpPass Emp_Pass VARCHAR(255);
ALTER TABLE Employee CHANGE JobID Job_ID INT;

-- Modify remaining columns
ALTER TABLE Employee MODIFY Gender VARCHAR(10) ;
ALTER TABLE Employee MODIFY Age INT;

-- Add constraints
ALTER TABLE Employee ADD PRIMARY KEY (Emp_ID);
ALTER TABLE Employee ADD UNIQUE (Emp_Email);

-- Add foreign key
ALTER TABLE Employee
ADD CONSTRAINT fk_emp_job
FOREIGN KEY (Job_ID) REFERENCES JobDepartment(Job_ID)
ON DELETE SET NULL ON UPDATE CASCADE;

-- TABLE 4.QUALIFICATION
SELECT DISTINCT Date_In FROM Qualification;
SELECT EmpID 
FROM Qualification
WHERE EmpID NOT IN (SELECT emp_ID FROM Employee);
SELECT QualID, COUNT(*) 
FROM Qualification
GROUP BY QualID
HAVING COUNT(*) > 1;
-- 1. Rename column
ALTER TABLE Qualification 
CHANGE EmpID Emp_ID INT;

-- 2. Modify text columns
ALTER TABLE Qualification 
MODIFY Position VARCHAR(50);

ALTER TABLE Qualification 
MODIFY Requirements VARCHAR(255);

-- 4. Change to DATE type
ALTER TABLE Qualification 
MODIFY Date_In DATE;

-- 5. Add Primary Key
ALTER TABLE Qualification 
ADD PRIMARY KEY (QualID);

-- 6. Add Foreign Key
ALTER TABLE Qualification
ADD CONSTRAINT fk_qualification_emp 
FOREIGN KEY (Emp_ID) 
REFERENCES Employee(emp_ID)
ON DELETE CASCADE 
ON UPDATE CASCADE;
select * from qualification;
show create table qualification;

-- TABLE 5. LEAVES
SELECT * FROM LEAVES;
SHOW CREATE TABLE LEAVES;
SELECT leaveID, COUNT(*) 
FROM Leaves
GROUP BY leaveID
HAVING COUNT(*) > 1;
-- 1. Rename columns
ALTER TABLE Leaves CHANGE LeaveID leave_ID INT;
ALTER TABLE Leaves CHANGE EmpID emp_ID INT;
ALTER TABLE Leaves CHANGE Date leave_date TEXT;


-- 2. Change datatype
ALTER TABLE Leaves 
MODIFY leave_date DATE;

-- 3. Add Primary Key
ALTER TABLE Leaves 
ADD PRIMARY KEY (leave_ID);

-- 4. Check FK validity
SELECT emp_ID 
FROM Leaves
WHERE emp_ID NOT IN (SELECT emp_ID FROM Employee);

-- 5. Add Foreign Key
ALTER TABLE Leaves
ADD CONSTRAINT fk_leave_emp 
FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
ON DELETE CASCADE 
ON UPDATE CASCADE;
show create table leaves;

-- TABLE 6. payroll
SELECT empID FROM Payroll
WHERE empID NOT IN (SELECT emp_ID FROM Employee);
SELECT jobID FROM Payroll
WHERE jobID NOT IN (SELECT Job_ID FROM JobDepartment);
SELECT salaryID FROM Payroll
WHERE salaryID NOT IN (SELECT salary_ID FROM salary_bonus);
SELECT leaveID FROM Payroll
WHERE leaveID NOT IN (SELECT leave_ID FROM Leaves);
-- 1. Rename columns
ALTER TABLE Payroll CHANGE PayrollID payroll_ID INT;
ALTER TABLE Payroll CHANGE EmpID emp_ID INT;
ALTER TABLE Payroll CHANGE JobID job_ID INT;
ALTER TABLE Payroll CHANGE SalaryID salary_ID INT;
ALTER TABLE Payroll CHANGE LeaveID leave_ID INT;
ALTER TABLE Payroll CHANGE Date pay_date TEXT;
ALTER TABLE Payroll CHANGE TotalAmount total_amount DECIMAL(10,2);
ALTER TABLE Payroll CHANGE Report report TEXT;

-- 2. Change to DATE
ALTER TABLE Payroll 
MODIFY pay_date DATE;

-- 4. Add Primary Key
ALTER TABLE Payroll 
ADD PRIMARY KEY (payroll_ID);
-- 5. ADD FORIEGN KEY 
ALTER TABLE Payroll
ADD CONSTRAINT fk_payroll_emp 
FOREIGN KEY (emp_ID) REFERENCES Employee(emp_ID)
ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE Payroll
ADD CONSTRAINT fk_payroll_job 
FOREIGN KEY (job_ID) REFERENCES JobDepartment(Job_ID)
ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE Payroll
ADD CONSTRAINT fk_payroll_salary 
FOREIGN KEY (salary_ID) REFERENCES salary_bonus(salary_ID)
ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE Payroll
ADD CONSTRAINT fk_payroll_leave 
FOREIGN KEY (leave_ID) REFERENCES Leaves(leave_ID)
ON DELETE SET NULL ON UPDATE CASCADE;
SHOW CREATE TABLE PAYROLL;

-- Analysis Questions 
-- 1. EMPLOYEE INSIGHTS 
-- ● How many unique employees are currently in the system? 
SELECT COUNT(DISTINCT emp_ID) AS total_employees 
FROM employee;

-- ● Which departments have the highest number of employees? 
SELECT j.jobdept, COUNT(e.emp_ID) AS total_employees
FROM employee e
JOIN jobdepartment j 
ON e.Job_ID = j.Job_ID
GROUP BY j.jobdept
ORDER BY total_employees DESC;

-- ● What is the average salary per department? 
SELECT j.jobdept, ROUND(AVG(s.Amount),2) AS avg_salary
FROM jobdepartment j
JOIN salary_bonus s
ON j.Job_ID = s.Job_ID
GROUP BY j.jobdept;

-- ● Who are the top 5 highest-paid employees? 
SELECT e.emp_ID, concat(e.first_name,' ', e.last_name) as emp_name, s.Amount
FROM employee e
JOIN salary_bonus s 
ON e.Job_ID = s.Job_ID
ORDER BY s.Amount DESC
LIMIT 5;

-- ● What is the total salary expenditure across the company?
SELECT SUM(total_amount) AS total_expenditure
FROM payroll;

-- 2. JOB ROLE AND DEPARTMENT ANALYSIS 
-- ● How many different job roles exist in each department? 
SELECT jobdept, COUNT(Job_ID) AS total_roles
FROM jobdepartment
GROUP BY jobdept;

-- ● What is the average salary range per department? 
SELECT j.jobdept, AVG(s.Amount) AS avg_salary
FROM jobdepartment j
JOIN salary_bonus s
ON j.Job_ID = s.Job_ID
GROUP BY j.jobdept;

-- ● Which job roles offer the highest salary? 
SELECT j.name AS job_role, s.Amount AS salary
FROM jobdepartment j
JOIN salary_bonus s
ON j.Job_ID = s.Job_ID
ORDER BY s.Amount DESC
LIMIT 5;

-- ● Which departments have the highest total salary allocation?
SELECT j.jobdept, SUM(s.amount) AS total_salary
FROM jobdepartment j
JOIN salary_bonus s 
ON j.Job_ID = s.Job_ID
GROUP BY j.jobdept
ORDER BY total_salary DESC;

-- 3. QUALIFICATION AND SKILLS ANALYSIS 
-- ● How many employees have at least one qualification listed? 
SELECT COUNT(DISTINCT Emp_ID) AS employees_with_qualification
FROM qualification;

-- ● Which positions require the most qualifications? 
SELECT Position, COUNT(*) AS total_required
FROM qualification
GROUP BY Position
ORDER BY total_required DESC;

-- ● Which employees have the highest number of qualifications?
SELECT e.emp_ID, concat(e.first_name, ' ', e.last_name) as emp_fullname, COUNT(q.QualID) AS total_qualifications
FROM employee e
JOIN qualification q ON e.emp_ID = q.Emp_ID
GROUP BY e.emp_ID, emp_fullname
ORDER BY total_qualifications DESC
limit 5;

-- 4. LEAVE AND ABSENCE PATTERNS 
-- ● Which year had the most employees taking leaves? 
SELECT YEAR(leave_date) AS year, COUNT(DISTINCT emp_ID) AS total_employees
FROM leaves
GROUP BY YEAR(leave_date)
ORDER BY total_employees DESC;

-- ● What is the average number of leave days taken by its employees per department? 
SELECT j.jobdept, AVG(COALESCE(l.leave_count, 0)) AS avg_leaves
FROM employee e
LEFT JOIN (
    SELECT emp_ID, COUNT(*) AS leave_count
    FROM leaves
    GROUP BY emp_ID
) l ON e.emp_ID = l.emp_ID
JOIN jobdepartment j ON e.Job_ID = j.Job_ID
GROUP BY j.jobdept;

-- ● Which employees have taken the most leaves? 
SELECT e.emp_ID, concat(e.first_name,' ',e.last_name) as emp_name ,COUNT(l.leave_ID) AS total_leaves
FROM employee e
JOIN leaves l ON e.emp_ID = l.emp_ID
GROUP BY e.emp_ID, emp_name
ORDER BY total_leaves DESC
LIMIT 5;

-- ● What is the total number of leave days taken company-wide? 
SELECT COUNT(*) AS total_leave_days
FROM leaves;

-- ● How do leave days correlate with payroll amounts? 
SELECT e.emp_ID, 
       CONCAT(e.first_name,' ',e.last_name) AS emp_fname,
       l.total_leaves,
       p.total_salary
FROM employee e

LEFT JOIN (
    SELECT emp_ID, COUNT(*) AS total_leaves
    FROM leaves
    GROUP BY emp_ID
) l ON e.emp_ID = l.emp_ID

LEFT JOIN (
    SELECT emp_ID, SUM(total_amount) AS total_salary
    FROM payroll
    GROUP BY emp_ID
) p ON e.emp_ID = p.emp_ID

ORDER BY total_leaves DESC;

-- 5. PAYROLL AND COMPENSATION ANALYSIS 
-- ● What is the total monthly payroll processed? 
SELECT DATE_FORMAT(pay_date, '%Y-%m') AS month_name,
       SUM(total_amount) AS total_monthly_payroll
FROM payroll
GROUP BY month_name
ORDER BY month_name;

-- ● What is the average bonus given per department? 
SELECT j.jobdept, AVG(s.bonus) AS avg_bonus
FROM jobdepartment j
JOIN salary_bonus s ON j.Job_ID = s.Job_ID
GROUP BY j.jobdept;

-- ● Which department receives the highest total bonuses? 
SELECT j.jobdept, SUM(s.bonus) AS total_bonus
FROM jobdepartment j
JOIN salary_bonus s ON j.Job_ID = s.Job_ID
GROUP BY j.jobdept
ORDER BY total_bonus DESC
LIMIT 1;

-- ● What is the average value of total_amount after considering leave deductions?
SELECT AVG(total_amount) AS avg_salary_after_leaves
FROM payroll;


