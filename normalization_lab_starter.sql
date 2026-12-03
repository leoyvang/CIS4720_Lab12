/* ================================================================
   CIS 4720  Normalization Lab
   Starter file: normalization_lab_starter.sql

   Name: Leo Vang
   Date: 19 Nov 2026

   Work in this file and keep its name. It lives in your OneDrive
   folder CIS4720_Normalization, and it is the one file you publish
   to GitHub at the end.

   Write a comment in your own words above every statement.
   Total: 10 points.

   For EVERY problem below, complete all five steps:

     Step 1  DIAGNOSE  Which normal form (1NF, 2NF, or 3NF) does the
                       table break? Why? Name the columns involved.
     Step 2  DESIGN    List your new tables. Mark the primary key (PK)
                       and every foreign key (FK).
     Step 3  CREATE    Write a CREATE TABLE statement for each table,
                       with PRIMARY KEY and FOREIGN KEY constraints.
                       Create parent tables before child tables.
     Step 4  INSERT    Insert at least TWO rows into EVERY table.
                       Insert parent rows before child rows.
     Step 5  JOIN      Write one SELECT with JOINs that shows the data
                       from all of the problem's tables together.

   Use ONLY the table names given in each problem.
   The whole file must run from top to bottom without errors.
   ================================================================ */
-- create misc_db
CREATE DATABASE IF NOT EXISTS misc_db;
-- switch to misc_db so that all statements can run
USE misc_db;
-- drop the table to rerun teh script more clean
DROP TABLE IF EXISTS enrollment, pet, apartment_unit, employee, student, course, building, owner;

/* ================================================================
   PROBLEM 1  Pet owners and their pets                 (2 points)
   ================================================================

   A pet grooming shop keeps one table named owner_pets:

     owner_id, owner_name, owner_city, pet1_name, pet2_name, pet3_name

   Sample rows:

   owner_id | owner_name   | owner_city | pet1_name | pet2_name | pet3_name
   =========+==============+============+===========+===========+==========
   1        | Maria Lopez  | Turlock    | Bella     | Max       | NULL
   2        | James Chen   | Modesto    | Luna      | NULL      | NULL
   3        | Priya Singh  | Ceres      | Rocky     | Daisy     | Coco

   The shop just signed up a customer with four pets.

   Use these table names:  owner, pet

   Step 1  DIAGNOSE: As I can see pets are all stored in many repeating colunms and it can not hold owners who have 4 pet.


   Step 2  DESIGN: we can identify them with there uniqie identifer by adding a id
owner table: owner_id(PK), owner_name, owner_city
pet table: pet_id(PK), owner_id(FK), pet_name


*/

/* Step 3  CREATE */
-- make owner table to keep all info stored for each customer once
CREATE TABLE owner (
    owner_id INT PRIMARY KEY,
    owner_name VARCHAR(50) NOT NULL,
    owner_city VARCHAR(50) NOT NULL
);


-- make pet table
CREATE TABLE pet (
    pet_id INT PRIMARY KEY,
    pet_name VARCHAR(50) NOT NULL,
    owner_id INT NOT NULL,
    FOREIGN KEY (owner_id) REFERENCES owner (owner_id)
);

/* Step 4  INSERT */
-- add owners to owner table
INSERT INTO owner (owner_id, owner_name, owner_city) VALUES
(1, 'Maria Lopez', 'Turlock'),
(2, 'James Chen', 'Modesto'),
(3, 'Priya Singh', 'Ceres');
-- add pets to pet table
INSERT INTO pet (pet_id, pet_name, owner_id) VALUES
    (101, 'Bella', 1),
    (102, 'Max', 1),
    (103, 'Luna', 2),
    (104, 'Rocky', 3),
    (105, 'Daisy', 3),
    (106, 'Coco', 3);

/* Step 5  JOIN */
-- combine owner and pet as it list all owner and pet with one another
SELECT o.owner_id, o.owner_name, o.owner_city, p.pet_id, p.pet_name
FROM owner o
JOIN pet p ON o.owner_id = p.owner_id;


/* ================================================================
   PROBLEM 2  Apartment buildings and units             (2 points)
   ================================================================

   A property manager keeps one table named building_unit.
   Unit numbers repeat across buildings (every building has a 101),
   so the primary key is (building_id, unit_number).

     building_id, unit_number, building_name, building_address,
     bedrooms, monthly_rent

   Sample rows:

   building_id | unit_number | building_name | building_address  | bedrooms | monthly_rent
   ============+=============+===============+===================+==========+=============
   B1          | 101         | Oak Terrace   | 100 Oak St        | 1        | 1250.00
   B1          | 102         | Oak Terrace   | 100 Oak St        | 2        | 1600.00
   B2          | 101         | Canal Court   | 45 Canal Dr       | 2        | 1550.00
   B2          | 201         | Canal Court   | 45 Canal Dr       | 3        | 1900.00

   Hint: look at which columns need BOTH key columns and which
   need only one of them.

   Use these table names:  building, apartment_unit

   Step 1  DIAGNOSE:
 THe building_name and building_address only depend on building_id, not the full primary key (building_id + unit_number). Only bedrooms and monthly_rent actually depend on both together.

   Step 2  DESIGN:
building (building_id [PK], building_name, building_address)
   apartment_unit (building_id [PK, FK -> building.building_id], unit_number [PK], bedrooms, monthly_rent)

*/

/* Step 3  CREATE */
-- parent building
CREATE TABLE building (
    building_id VARCHAR(5) PRIMARY KEY,
    building_name VARCHAR(50) NOT NULL,
    building_address VARCHAR(100) NOT NULL
);
--child building 
CREATE TABLE apartment_unit (
    building_id VARCHAR(5) NOT NULL,
    unit_number VARCHAR(10) NOT NULL,
    bedrooms INT NOT NULL,
    monthly_rent DECIMAL(8, 2) NOT NULL,
    PRIMARY KEY (building_id, unit_number),
    FOREIGN KEY (building_id) REFERENCES building (building_id)
);

/* Step 4  INSERT */
-- Insert 2 apartment buldings into the parent table first
INSERT INTO building (building_id, building_name, building_address) VALUES
    ('B1', 'Oak Terrace', '100 Oak St'),
    ('B2', 'Canal Court', '45 Canal Dr');
-- Insert the four apartment units into apartment_unit 
INSERT INTO apartment_unit (building_id, unit_number, bedrooms, monthly_rent) VALUES
    ('B1', '101', 1, 1250.00),
    ('B1', '102', 2, 1600.00),
    ('B2', '101', 2, 1550.00),
    ('B2', '201', 3, 1900.00);

/* Step 5  JOIN */
-- Join building to remake the full property table .
SELECT b.building_id, u.unit_number, b.building_name, b.building_address, u.bedrooms, u.monthly_rent
FROM building b
JOIN apartment_unit u ON b.building_id = u.building_id;

/* ================================================================
   PROBLEM 3  Employees and departments                 (2 points)
   ================================================================

   A company keeps one table named employee_info.
   The primary key is emp_id.

     emp_id, emp_name, hire_year, dept_id, dept_name, dept_phone

   Sample rows:

   emp_id | emp_name      | hire_year | dept_id | dept_name  | dept_phone
   =======+===============+===========+=========+============+=============
   E01    | Linda Park    | 2019      | D10     | Accounting | 209.555.0300
   E02    | Raj Mehta     | 2021      | D20     | Marketing  | 209.555.0400
   E03    | Carlos Vega   | 2022      | D10     | Accounting | 209.555.0300
   E04    | Emma Wilson   | 2024      | D20     | Marketing  | 209.555.0400

   Accounting gets a new phone number. How many rows must change?
   What happens to the Marketing department if Raj and Emma both quit?

   Use these table names:  department, employee

   Step 1  DIAGNOSE:
It fails 3NF because dept_name and dept_phone depend on dept_id (a non-key column) rather than the primary key emp_id, which causes update anomalies (changing a phone number requires updating multiple rows) and deletion anomalies (losing department info if all employees in that department quit).
    Step 2  DESIGN:
department (dept_id [PK], dept_name, dept_phone)
   employee   (emp_id [PK], emp_name, hire_year, dept_id [FK -> department.dept_id])
   */

/* Step 3  CREATE */
-- parent department
CREATE TABLE department (
    dept_id VARCHAR(5) PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL,
    dept_phone VARCHAR(20) NOT NULL
);
-- Build the child employee table linked dept_id.
CREATE TABLE employee (
    emp_id VARCHAR(5) PRIMARY KEY,
    emp_name VARCHAR(50) NOT NULL,
    hire_year INT NOT NULL,
    dept_id VARCHAR(5) NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES department (dept_id)
);

/* Step 4  INSERT */
-- Insert the two departments into the parent department
INSERT INTO department (dept_id, dept_name, dept_phone) VALUES
    ('D10', 'Accounting', '209.555.0300'),
    ('D20', 'Marketing', '209.555.0400');
-- Insert the four employees into the child employee table
INSERT INTO employee (emp_id, emp_name, hire_year, dept_id) VALUES
    ('E01', 'Linda Park', 2019, 'D10'),
    ('E02', 'Raj Mehta', 2021, 'D20'),
    ('E03', 'Carlos Vega', 2022, 'D10'),
    ('E04', 'Emma Wilson', 2024, 'D20');
/* Step 5  JOIN */
-- show all employee and department columns
SELECT e.emp_id, e.emp_name, e.hire_year, d.dept_id, d.dept_name, d.dept_phone
FROM employee e
JOIN department d ON e.dept_id = d.dept_id;

/* ================================================================
   PROBLEM 4  Students and courses                     (2.5 points)
              This problem REQUIRES a bridge table with a
              composite primary key.
   ================================================================

   A college keeps one table named student_course.
   One student takes many courses, and one course has many students.

     student_id, student_name, student_major, course_id,
     course_name, course_description, units, grade

   Sample rows:

   student_id | student_name | student_major | course_id | course_name        | course_description                 | units | grade
   ===========+==============+===============+===========+====================+====================================+=======+======
   S100       | Ana Torres   | CIS           | CIS4720   | Database Mgmt      | Relational design and SQL          | 3     | A
   S100       | Ana Torres   | CIS           | CIS2000   | Intro to Python    | Programming fundamentals in Python | 3     | B
   S200       | Ben Shah     | Business      | CIS4720   | Database Mgmt      | Relational design and SQL          | 3     | B
   S300       | Chloe Nguyen | CIS           | CIS2000   | Intro to Python    | Programming fundamentals in Python | 3     | A

   Questions to think about:
     Which columns describe only the STUDENT?
     Which columns describe only the COURSE?
     Which column describes "this student in this course"?

   Use these table names:  student, course, enrollment
   enrollment is the bridge table. Its primary key must be the
   composite key (student_id, course_id), and each of those columns
   must also be a foreign key.

   Step 1  DIAGNOSE:
It fails 2nf because student_name and student_major only belong to student_id, and course_name, course_description, and units only belong to course_id   

Step 2  DESIGN:
student (student_id [PK], student_name, student_major)
course (course_id [PK], course_name, course_description, units)
enrollment (student_id [PK, FK -> student.student_id], course_id [PK, FK -> course.course_id], grade)
*/
/* Step 3  CREATE */
-- create course table to keep all info stored for each course once
CREATE TABLE student (
    student_id VARCHAR(10) PRIMARY KEY,
    student_name VARCHAR(50) NOT NULL,
    student_major VARCHAR(50) NOT NULL
);
-- create course table to keep all info stored for each course once
CREATE TABLE course (
    course_id VARCHAR(10) PRIMARY KEY,
    course_name VARCHAR(50) NOT NULL,
    course_description VARCHAR(100) NOT NULL,
    units INT NOT NULL
);

-- enrollment table for linking students and courses with their grade
CREATE TABLE enrollment (
    student_id VARCHAR(10) NOT NULL,
    course_id VARCHAR(10) NOT NULL,
    grade CHAR(2) NOT NULL,
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES student (student_id),
    FOREIGN KEY (course_id) REFERENCES course (course_id)
);


/* Step 4  INSERT
   Enroll at least one student in two courses, and put at least two
   students in the same course, so the many to many relationship shows. */
-- three student into parent student table
INSERT INTO student (student_id, student_name, student_major) VALUES
    ('S100', 'Ana Torres', 'CIS'),
    ('S200', 'Ben Shah', 'Business'),
    ('S300', 'Chloe Nguyen', 'CIS');
    

-- Insert the two courses into the parent course table.
INSERT INTO course (course_id, course_name, course_description, units) VALUES
    ('CIS4720', 'Database Mgmt', 'Relational design and SQL', 3),
    ('CIS2000', 'Intro to Python', 'Programming fundamentals in Python', 3);
-- insert 4 course enrollment 
INSERT INTO enrollment (student_id, course_id, grade) VALUES
    ('S100', 'CIS4720', 'A'),
    ('S100', 'CIS2000', 'B'),
    ('S200', 'CIS4720', 'B'),
    ('S300', 'CIS2000', 'A');
/* Step 5  JOIN  (three tables: student, enrollment, course) */
-- Join student, enrollment, and course
SELECT s.student_id, s.student_name, s.student_major,
       c.course_id, c.course_name, c.course_description, c.units,
       e.grade
FROM enrollment e
JOIN student s ON e.student_id = s.student_id
JOIN course c ON e.course_id = c.course_id;