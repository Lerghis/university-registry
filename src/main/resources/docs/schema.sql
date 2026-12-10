
CREATE TABLE IF NOT EXISTS students (
    am VARCHAR(20) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL,
    semester INT NOT NULL CHECK (semester >= 1)
)

CREATE TABLE IF NOT EXISTS professors (
    prof_id VARCHAR(20) PRIMARY KEY,
    specialty VARCHAR(100) NOT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL
)

CREATE TABLE IF NOT EXISTS courses (
    course_id VARCHAR(20) PRIMARY KEY,
    course_title VARCHAR(150) NOT NULL,
    course_semester INT NOT NULL CHECK (course_semester >= 1)
)

CREATE TABLE IF NOT EXISTS student_courses (
    student_am VARCHAR(20) NOT NULL,
    course_id VARCHAR(20) NOT NULL,
    PRIMARY KEY (student_am, course_id),
    CONSTRAINT fk_sc_student
        FOREIGN KEY (student_am) REFERENCES students (am)
        ON DELETE RESTRICT,
    CONSTRAINT fk_sc_course
        FOREIGN KEY (course_id) REFERENCES courses (course_id)
        ON DELETE RESTRICT
)

CREATE TABLE IF NOT EXISTS professor_courses (
    prof_id VARCHAR(20) NOT NULL,
    course_id VARCHAR(20) NOT NULL,
    PRIMARY KEY (prof_id, course_id),
    CONSTRAINT fk_pc_professor
        FOREIGN KEY (prof_id) REFERENCES professors (prof_id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_pc_course
        FOREIGN KEY (course_id) REFERENCES courses (course_id)
        ON DELETE RESTRICT
)

CREATE TABLE IF NOT EXISTS grades (
    student_am VARCHAR(20) NOT NULL,
    course_id VARCHAR(20) NOT NULL,
    grade_value DECIMAL(4, 2) NOT NULL CHECK (grade_value >= 0.00 AND grade_value <= 10.00),
    PRIMARY KEY (student_am, course_id),
    CONSTRAINT fk_grades_enrollment
        FOREIGN KEY (student_am, course_id)
        REFERENCES student_courses (student_am, course_id)
        ON DELETE RESTRICT
)