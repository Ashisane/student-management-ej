CREATE DATABASE IF NOT EXISTS studentdb;
USE studentdb;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS course;
DROP TABLE IF EXISTS students;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE students (
    id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255),
    email VARCHAR(255),
    PRIMARY KEY (id)
);

CREATE TABLE course (
    id INT NOT NULL AUTO_INCREMENT,
    course_name VARCHAR(255),
    credits INT NOT NULL,
    student_id INT,
    PRIMARY KEY (id),
    CONSTRAINT fk_course_student FOREIGN KEY (student_id) REFERENCES students(id)
);

INSERT INTO students (id, name, email) VALUES
    (1, 'Rahul', 'rahul@example.com'),
    (2, 'Priya', 'priya@example.com'),
    (3, 'Amit', 'amit@example.com'),
    (4, 'Neha', 'neha@example.com'),
    (5, 'Ravi', 'ravi@example.com'),
    (10, 'Neha Sharma', 'neha@example.com');

ALTER TABLE students AUTO_INCREMENT = 11;

INSERT INTO course (id, course_name, credits, student_id) VALUES
    (1, 'Enterprise Java', 4, 1),
    (2, 'Database Management Systems', 3, 1);
