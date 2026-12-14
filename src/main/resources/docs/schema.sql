-- University Registry: database schema for a new, empty database.
--
-- Create the database first (this script does not):
--   CREATE DATABASE university_registry CHARACTER SET utf8mb4;
-- Then run it:
--   mariadb -u <user> -p university_registry < docs/schema.sql
--
-- Tables are created parents first, because foreign keys need the referenced
-- table to exist already.

CREATE TABLE students (
    am        VARCHAR(20)  NOT NULL,
    name      VARCHAR(100) NOT NULL,
    email     VARCHAR(100),
    phone     VARCHAR(20),
    semester  INT          NOT NULL,
    PRIMARY KEY (am),
    CONSTRAINT chk_students_semester CHECK (semester >= 1)
);

CREATE TABLE professors (
    prof_id    VARCHAR(20)  NOT NULL,
    specialty  VARCHAR(100),
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(100),
    phone      VARCHAR(20),
    PRIMARY KEY (prof_id)
);

CREATE TABLE courses (
    course_id        VARCHAR(20)  NOT NULL,
    course_title     VARCHAR(150) NOT NULL,
    course_semester  INT          NOT NULL,
    PRIMARY KEY (course_id),
    CONSTRAINT chk_courses_semester CHECK (course_semester >= 1)
);

-- A student takes a course (one row per pair).
CREATE TABLE student_courses (
    student_am  VARCHAR(20) NOT NULL,
    course_id   VARCHAR(20) NOT NULL,
    PRIMARY KEY (student_am, course_id),
    FOREIGN KEY (student_am) REFERENCES students(am)       ON DELETE RESTRICT,
    FOREIGN KEY (course_id)  REFERENCES courses(course_id) ON DELETE RESTRICT
);

-- A professor teaches a course (one row per pair).
CREATE TABLE professor_courses (
    prof_id    VARCHAR(20) NOT NULL,
    course_id  VARCHAR(20) NOT NULL,
    PRIMARY KEY (prof_id, course_id),
    FOREIGN KEY (prof_id)   REFERENCES professors(prof_id) ON DELETE RESTRICT,
    FOREIGN KEY (course_id) REFERENCES courses(course_id)  ON DELETE RESTRICT
);

-- One grade per student per course.
CREATE TABLE grades (
    student_am   VARCHAR(20)  NOT NULL,
    course_id    VARCHAR(20)  NOT NULL,
    grade_value  DECIMAL(4,2) NOT NULL,
    PRIMARY KEY (student_am, course_id),
    FOREIGN KEY (student_am) REFERENCES students(am)       ON DELETE RESTRICT,
    FOREIGN KEY (course_id)  REFERENCES courses(course_id) ON DELETE RESTRICT,
    CONSTRAINT chk_grades_value CHECK (grade_value >= 0 AND grade_value <= 10)
);

-- A grade requires an enrollment: the (student, course) pair must exist in
-- student_courses, and an enrollment that has a grade cannot be deleted.
ALTER TABLE grades
    ADD CONSTRAINT fk_grades_enrollment
    FOREIGN KEY (student_am, course_id)
    REFERENCES student_courses (student_am, course_id)
    ON DELETE RESTRICT;