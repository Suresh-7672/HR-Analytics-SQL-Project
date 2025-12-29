CREATE DATABASE HR_Analytics;
GO

USE HR_Analytics;
GO

CREATE TABLE Departments (
	Department_id INT PRIMARY KEY,
	Department_name VARCHAR(50)
);

CREATE TABLE Employees(
	EMP_id INT PRIMARY KEY,
	EMP_name VARCHAR(50),
	AGE INT,
	Gender VARCHAR(10),
	Department_id INT,
	Job_role VARCHAR(20),
	Salary INT,
	Hire_Date DATE,
	Performance_rating INT,
	Attrition VARCHAR(5)
	FOREIGN KEY(Department_id) REFERENCES Departments (Department_id)
);

INSERT INTO Departments VALUES
(1, 'HR'),
(2, 'Finance'),
(3, 'IT'),
(4, 'Sales');

INSERT INTO Employees VALUES
(101, 'Rahul', 25, 'Male', 1, 'HR', 45000, '2025-11-25', 4, 'Yes'),
(102, 'Anita', 32, 'Female', 2, 'Analyst', 60000, '2019-03-20', 3, 'Yes'),
(103, 'Suresh', 26, 'Male', 3, 'Tester', 40000, '2021-01-10', 2, 'No'),
(104, 'Kiran', 35, 'Male', 4, 'Sales Executive', 45000, '2018-11-12', 3, 'Yes'),
(105, 'Meena', 29, 'Female', 1, 'HR Executive', 38000, '2020-09-01', 4, 'No');

--Total Employees & Attrition Count
SELECT 
	Attrition,
	COUNT(*) AS Total_Employees
FROM Employees
GROUP BY Attrition;

--Department-wise Employee Count
SELECT
	d.Department_name,
	COUNT(e.EMP_ID) AS Total_employees
FROM Employees e
JOIN Departments d
ON e.Department_id = d.Department_id
GROUP BY d.Department_name

--Department-wise Attrition
SELECT
	d.Department_name,
	COUNT(e.EMP_ID) AS Attrition_Count
FROM Employees e
JOIN Departments d
ON e.Department_id = d.Department_id
WHERE e.Attrition = 'Yes'
GROUP BY d.Department_name

--Attrition Rate by Department (CTE)
WITH Dept_Attrition AS(
	SELECT
		Department_id,
		COUNT(*) AS Total_Emp,
		SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END ) AS Attrition_EMP
		FROM Employees
		GROUP BY Department_id
)
SELECT 
	d.Department_name,
	da.Total_Emp,
	da.Attrition_EMP,
	CAST(da.Attrition_EMP*100.0 / da.Total_Emp AS DECIMAL(5,2)) AS Attrition_Rate
FROM Dept_Attrition da 
JOIN Departments d
ON da.Department_id = d.Department_id

--Average Salary by Department
SELECT 
	d.Department_name,
	AVG(e.Salary) Average_Salary
FROM Employees e
JOIN Departments d
ON e.Department_id = d.Department_id
GROUP BY d.Department_name

--Performance Classification (CASE)
SELECT
	 EMP_id,
	 Emp_name,
	 Performance_Rating,
	 CASE
		WHEN Performance_Rating >= 4 THEN 'High Performance'
		WHEN Performance_Rating = 3 THEN 'Average Performance'
		ELSE 'Low Performance'
	 END AS Performance_Category
FROM Employees

--Average Performance by Department
SELECT
	d.Department_name,
	AVG(e.Performance_rating) AS Average_Performance
FROM Employees e
JOIN Departments d
ON e.Department_id = d.Department_id
GROUP BY d.Department_name

--Rank Employees by Salary (Window Function)
SELECT
	EMP_id,
	Emp_name,
	Department_id,
	Salary,
	RANK() OVER(PARTITION BY Department_id ORDER BY Salary DESC) AS Salary_Rank
FROM Employees

--Employees Paid Above Department Average
SELECT
	e.EMP_id,
	e.Emp_name,
	d.Department_name,
	e.Salary
FROM Employees e
JOIN Departments d
ON e.Department_id = d.Department_id
WHERE e.Salary>(
	SELECT 
		AVG(Salary) 
		FROM Employees
		WHERE Department_id = e.Department_id
		)