-- ================================================
-- Student Database Management System
-- Author: PoojithaJonna
-- Database: PostgreSQL (pgAdmin 4)
-- ================================================

-- ================================================
-- TABLE: Students
-- ================================================
CREATE TABLE IF NOT EXISTS Students (
    student_id      SERIAL PRIMARY KEY,
    first_name      VARCHAR(50)  NOT NULL,
    last_name       VARCHAR(50)  NOT NULL,
    email           VARCHAR(100) UNIQUE NOT NULL,
    phone           VARCHAR(15),
    date_of_birth   DATE,
    gender          VARCHAR(10) CHECK (gender IN ('Male', 'Female', 'Other')),
    address         VARCHAR(200),
    enrollment_date DATE DEFAULT CURRENT_DATE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ================================================
-- TABLE: Courses
-- ================================================
CREATE TABLE IF NOT EXISTS Courses (
    course_id    SERIAL PRIMARY KEY,
    course_name  VARCHAR(100) NOT NULL,
    course_code  VARCHAR(10)  UNIQUE NOT NULL,
    credits      INT          NOT NULL CHECK (credits BETWEEN 1 AND 6),
    department   VARCHAR(50),
    description  TEXT,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ================================================
-- TABLE: Teachers
-- ================================================
CREATE TABLE IF NOT EXISTS Teachers (
    teacher_id   SERIAL PRIMARY KEY,
    first_name   VARCHAR(50)  NOT NULL,
    last_name    VARCHAR(50)  NOT NULL,
    email        VARCHAR(100) UNIQUE NOT NULL,
    department   VARCHAR(50),
    hire_date    DATE,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ================================================
-- TABLE: Enrollments
-- ================================================
CREATE TABLE IF NOT EXISTS Enrollments (
    enrollment_id  SERIAL PRIMARY KEY,
    student_id     INT NOT NULL,
    course_id      INT NOT NULL,
    enrolled_date  DATE DEFAULT CURRENT_DATE,
    grade          DECIMAL(4,2) CHECK (grade BETWEEN 0 AND 100),
    status         VARCHAR(10) DEFAULT 'Active' CHECK (status IN ('Active', 'Completed', 'Dropped')),
    FOREIGN KEY (student_id) REFERENCES Students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id)  REFERENCES Courses(course_id)  ON DELETE CASCADE,
    UNIQUE (student_id, course_id)
);

-- ================================================
-- TABLE: CourseAssignments
-- ================================================
CREATE TABLE IF NOT EXISTS CourseAssignments (
    assignment_id SERIAL PRIMARY KEY,
    course_id     INT NOT NULL,
    teacher_id    INT NOT NULL,
    semester      VARCHAR(20),
    year          INT,
    FOREIGN KEY (course_id)  REFERENCES Courses(course_id),
    FOREIGN KEY (teacher_id) REFERENCES Teachers(teacher_id)
);

-- ================================================
-- SAMPLE DATA: Students
-- ================================================
INSERT INTO Students (first_name, last_name, email, phone, date_of_birth, gender, address) VALUES
('Alice',   'Johnson',  'alice.johnson@email.com',  '555-1001', '2002-03-15', 'Female', '123 Maple St'),
('Bob',     'Smith',    'bob.smith@email.com',      '555-1002', '2001-07-22', 'Male',   '456 Oak Ave'),
('Carol',   'Williams', 'carol.w@email.com',        '555-1003', '2003-01-10', 'Female', '789 Pine Rd'),
('David',   'Brown',    'david.b@email.com',        '555-1004', '2002-11-05', 'Male',   '321 Elm St'),
('Eva',     'Davis',    'eva.davis@email.com',      '555-1005', '2001-09-18', 'Female', '654 Birch Blvd'),
('Frank',   'Miller',   'frank.m@email.com',        '555-1006', '2003-05-30', 'Male',   '987 Cedar Ln'),
('Grace',   'Wilson',   'grace.w@email.com',        '555-1007', '2002-08-12', 'Female', '159 Walnut Dr'),
('Henry',   'Moore',    'henry.m@email.com',        '555-1008', '2001-12-25', 'Male',   '357 Spruce Ct');

-- ================================================
-- SAMPLE DATA: Courses
-- ================================================
INSERT INTO Courses (course_name, course_code, credits, department, description) VALUES
('Introduction to Mathematics',   'MATH101', 3, 'Mathematics', 'Basic algebra, geometry, and calculus concepts.'),
('English Composition',           'ENG101',  3, 'English',     'Writing skills and grammar fundamentals.'),
('Computer Science Fundamentals', 'CS101',   4, 'CS',          'Introduction to programming and algorithms.'),
('Physics I',                     'PHY101',  4, 'Physics',     'Mechanics, motion, and thermodynamics.'),
('History of Modern World',       'HIS101',  3, 'History',     'World history from 1800 to present.'),
('Data Structures',               'CS201',   4, 'CS',          'Arrays, linked lists, trees, and graphs.');

-- ================================================
-- SAMPLE DATA: Teachers
-- ================================================
INSERT INTO Teachers (first_name, last_name, email, department, hire_date) VALUES
('Sarah',  'Adams',   'sarah.adams@school.edu',   'Mathematics', '2015-08-01'),
('John',   'Clark',   'john.clark@school.edu',    'English',     '2012-06-15'),
('Emily',  'Harris',  'emily.harris@school.edu',  'CS',          '2018-09-01'),
('Mark',   'Turner',  'mark.turner@school.edu',   'Physics',     '2010-07-20');

-- ================================================
-- SAMPLE DATA: Enrollments
-- ================================================
INSERT INTO Enrollments (student_id, course_id, grade, status) VALUES
(1, 1, 88.5,  'Completed'),
(1, 3, 92.0,  'Active'),
(2, 1, 75.0,  'Completed'),
(2, 4, 80.5,  'Active'),
(3, 2, 95.0,  'Completed'),
(3, 3, 89.0,  'Active'),
(4, 5, 70.0,  'Completed'),
(4, 6, 85.5,  'Active'),
(5, 1, 91.0,  'Completed'),
(5, 2, 87.0,  'Active'),
(6, 3, 78.0,  'Active'),
(7, 4, 83.5,  'Active'),
(8, 6, 76.0,  'Active');

-- ================================================
-- SAMPLE DATA: CourseAssignments
-- ================================================
INSERT INTO CourseAssignments (course_id, teacher_id, semester, year) VALUES
(1, 1, 'Fall',   2024),
(2, 2, 'Fall',   2024),
(3, 3, 'Spring', 2025),
(4, 4, 'Spring', 2025),
(6, 3, 'Fall',   2024);

-- ================================================
-- QUERIES
-- ================================================

-- 1. List all students
SELECT * FROM Students;

-- 2. List all courses
SELECT course_code, course_name, credits, department FROM Courses;

-- 3. Students enrolled in each course
SELECT
    c.course_name,
    COUNT(e.student_id) AS total_students
FROM Courses c
LEFT JOIN Enrollments e ON c.course_id = e.course_id
GROUP BY c.course_name
ORDER BY total_students DESC;

-- 4. Top 5 students by average grade
SELECT
    s.first_name,
    s.last_name,
    ROUND(AVG(e.grade)::numeric, 2) AS avg_grade
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.grade IS NOT NULL
GROUP BY s.student_id, s.first_name, s.last_name
ORDER BY avg_grade DESC
LIMIT 5;

-- 5. Students who scored above 85
SELECT
    s.first_name,
    s.last_name,
    c.course_name,
    e.grade
FROM Enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c  ON e.course_id  = c.course_id
WHERE e.grade > 85
ORDER BY e.grade DESC;

-- 6. Courses taught by each teacher
SELECT
    t.first_name,
    t.last_name,
    c.course_name,
    ca.semester,
    ca.year
FROM CourseAssignments ca
JOIN Teachers t ON ca.teacher_id = t.teacher_id
JOIN Courses  c ON ca.course_id  = c.course_id
ORDER BY t.last_name;

-- 7. Students with no enrollment
SELECT s.first_name, s.last_name
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL;

-- 8. Student count per department
SELECT
    c.department,
    COUNT(DISTINCT e.student_id) AS student_count
FROM Enrollments e
JOIN Courses c ON e.course_id = c.course_id
GROUP BY c.department
ORDER BY student_count DESC;
