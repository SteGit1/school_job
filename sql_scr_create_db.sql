-- ============================
-- БД "Школа" (MySQL 8.0)
-- 4 таблицы + связи
-- 10-15 записей (12 учеников)
-- 6 запросов + 3 view + 3 trigger
-- ============================

USE pr_db;

-- ----------------------------
-- 1) Таблицы
-- ----------------------------

-- teachers (7 полей)
CREATE TABLE teachers (
  teacher_id INT AUTO_INCREMENT PRIMARY KEY,
  last_name VARCHAR(50) NOT NULL,
  first_name VARCHAR(50) NOT NULL,
  patronymic VARCHAR(50) NULL,
  phone VARCHAR(20) NULL,
  email VARCHAR(100) NOT NULL,
  hire_date DATE NOT NULL,
  UNIQUE (email)
);

-- classes (7 полей)
CREATE TABLE classes (
  class_id INT AUTO_INCREMENT PRIMARY KEY,
  grade TINYINT NOT NULL,                 -- 1..11
  letter CHAR(1) NOT NULL,                -- А, Б...
  academic_year VARCHAR(9) NOT NULL,       -- 2024/2025
  room_number VARCHAR(10) NULL,
  profile VARCHAR(50) NULL,
  class_teacher_id INT NOT NULL,
  CONSTRAINT fk_classes_teacher
    FOREIGN KEY (class_teacher_id) REFERENCES teachers(teacher_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT uq_class_unique UNIQUE (grade, letter, academic_year)
);

-- students (7 полей)
CREATE TABLE students (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  last_name VARCHAR(50) NOT NULL,
  first_name VARCHAR(50) NOT NULL,
  patronymic VARCHAR(50) NULL,
  birth_date DATE NOT NULL,
  gender CHAR(1) NOT NULL,                -- M/F
  class_id INT NOT NULL,
  CONSTRAINT fk_students_class
    FOREIGN KEY (class_id) REFERENCES classes(class_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

-- subjects (5 полей)
CREATE TABLE subjects (
  subject_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  hours_per_week TINYINT NOT NULL,
  is_profile BOOLEAN NOT NULL DEFAULT 0,
  description VARCHAR(255) NULL,
  UNIQUE (name)
);

-- ----------------------------
-- 2) Данные (teachers, classes, students, subjects)
-- ----------------------------

INSERT INTO teachers (last_name, first_name, patronymic, phone, email, hire_date) VALUES
('Иванова', 'Мария', 'Сергеевна', '+7-999-111-22-33', 'ivanova.ms@school.ru', '2018-09-01'),
('Петров', 'Андрей', 'Викторович', '+7-999-222-33-44', 'petrov.av@school.ru', '2016-08-25'),
('Смирнова', 'Елена', 'Олеговна', '+7-999-333-44-55', 'smirnova.eo@school.ru', '2020-01-15'),
('Кузнецов', 'Дмитрий', 'Ильич', '+7-999-444-55-66', 'kuznetsov.di@school.ru', '2014-09-01'),
('Орлова', 'Наталья', 'Павловна', '+7-999-555-66-77', 'orlova.np@school.ru', '2019-09-01'),
('Соколов', 'Игорь', 'Николаевич', '+7-999-666-77-88', 'sokolov.in@school.ru', '2012-09-01');

INSERT INTO classes (grade, letter, academic_year, room_number, profile, class_teacher_id) VALUES
(7, 'А', '2024/2025', '305', 'Инженерный', 2),
(8, 'Б', '2024/2025', '210', 'Математическая вертикаль', 1),
(9, 'А', '2024/2025', '118', 'Обычный', 3),
(10,'И', '2024/2025', '404', 'Инженерный', 4);

INSERT INTO students (last_name, first_name, patronymic, birth_date, gender, class_id) VALUES
('Волков', 'Кирилл', 'Алексеевич', '2011-02-10', 'M', 1),
('Морозова', 'Алина', 'Денисовна', '2011-06-23', 'F', 1),
('Федоров', 'Максим', 'Игоревич', '2011-11-05', 'M', 1),
('Зайцева', 'Екатерина', 'Романовна', '2010-03-19', 'F', 2),
('Павлов', 'Никита', 'Сергеевич', '2010-08-12', 'M', 2),
('Николаева', 'Дарья', 'Андреевна', '2010-12-30', 'F', 2),
('Егоров', 'Илья', 'Михайлович', '2009-01-17', 'M', 3),
('Климова', 'Софья', 'Петровна', '2009-05-09', 'F', 3),
('Громов', 'Артем', 'Олегович', '2009-09-27', 'M', 3),
('Кузьмина', 'Полина', 'Алексеевна', '2008-04-14', 'F', 4),
('Беляев', 'Тимофей', 'Дмитриевич', '2008-07-02', 'M', 4),
('Семенова', 'Вероника', 'Ильинична', '2008-10-21', 'F', 4);

INSERT INTO subjects (name, hours_per_week, is_profile, description) VALUES
('Информатика', 2, 1, 'Программирование, алгоритмы, базы данных'),
('Математика', 5, 1, 'Алгебра и геометрия'),
('Русский язык', 3, 0, 'Орфография, пунктуация, развитие речи'),
('Физика', 2, 1, 'Механика, электричество, оптика'),
('История', 2, 0, 'История России и всеобщая история'),
('Английский язык', 3, 0, 'Грамматика и практика речи');

-- ----------------------------
-- 3) VIEW (3 штуки)
-- ----------------------------

CREATE OR REPLACE VIEW v_students_with_class AS
SELECT
  s.student_id,
  CONCAT(s.last_name, ' ', s.first_name) AS student_name,
  s.birth_date,
  s.gender,
  CONCAT(c.grade, c.letter) AS class_name,
  c.academic_year
FROM students s
JOIN classes c ON c.class_id = s.class_id;

CREATE OR REPLACE VIEW v_classes_with_teacher AS
SELECT
  c.class_id,
  CONCAT(c.grade, c.letter) AS class_name,
  c.academic_year,
  c.profile,
  c.room_number,
  CONCAT(t.last_name, ' ', t.first_name, ' ', IFNULL(t.patronymic,'')) AS class_teacher
FROM classes c
JOIN teachers t ON t.teacher_id = c.class_teacher_id;

CREATE OR REPLACE VIEW v_class_summary AS
SELECT
  CONCAT(c.grade, c.letter) AS class_name,
  c.academic_year,
  c.profile,
  COUNT(s.student_id) AS students_count
FROM classes c
LEFT JOIN students s ON s.class_id = c.class_id
GROUP BY c.class_id, c.grade, c.letter, c.academic_year, c.profile;

-- ----------------------------
-- 4) TRIGGER (3 штуки)
-- ----------------------------

DELIMITER $$

CREATE TRIGGER trg_students_before_insert_validate
BEFORE INSERT ON students
FOR EACH ROW
BEGIN
  IF NEW.gender NOT IN ('M', 'F') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ошибка: gender должен быть M или F';
  END IF;

  IF NEW.birth_date > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ошибка: дата рождения не может быть в будущем';
  END IF;
END$$

CREATE TRIGGER trg_classes_before_insert_validate
BEFORE INSERT ON classes
FOR EACH ROW
BEGIN
  IF NEW.grade < 1 OR NEW.grade > 11 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ошибка: grade должен быть в диапазоне 1..11';
  END IF;

  IF CHAR_LENGTH(NEW.letter) <> 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ошибка: letter должна быть одним символом';
  END IF;
END$$

CREATE TRIGGER trg_teachers_before_insert_validate
BEFORE INSERT ON teachers
FOR EACH ROW
BEGIN
  IF NEW.email NOT LIKE '%@%' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ошибка: некорректный email';
  END IF;
END$$

DELIMITER ;

-- ----------------------------
-- 5) 6 обычных запросов (просто запускай по одному)
-- ----------------------------

-- Q1: ученики с классом
SELECT
  s.student_id,
  CONCAT(s.last_name, ' ', s.first_name) AS student_name,
  CONCAT(c.grade, c.letter) AS class_name,
  c.academic_year
FROM students s
JOIN classes c ON c.class_id = s.class_id
ORDER BY c.grade, c.letter, s.last_name;

-- Q2: ученики 8Б
SELECT
  CONCAT(s.last_name, ' ', s.first_name) AS student_name,
  s.birth_date,
  s.gender
FROM students s
JOIN classes c ON c.class_id = s.class_id
WHERE c.grade = 8 AND c.letter = 'Б' AND c.academic_year = '2024/2025'
ORDER BY s.last_name;

-- Q3: кол-во учеников по классам
SELECT
  CONCAT(c.grade, c.letter) AS class_name,
  c.academic_year,
  COUNT(*) AS students_count
FROM classes c
JOIN students s ON s.class_id = c.class_id
GROUP BY c.class_id, c.grade, c.letter, c.academic_year
ORDER BY c.grade, c.letter;

-- Q4: классы и классные руководители
SELECT
  CONCAT(c.grade, c.letter) AS class_name,
  c.academic_year,
  CONCAT(t.last_name, ' ', t.first_name, ' ', IFNULL(t.patronymic,'')) AS class_teacher
FROM classes c
JOIN teachers t ON t.teacher_id = c.class_teacher_id
ORDER BY c.grade, c.letter;

-- Q5: учителя после 2017-01-01
SELECT
  teacher_id,
  CONCAT(last_name, ' ', first_name) AS teacher_name,
  hire_date,
  email
FROM teachers
WHERE hire_date >= '2017-01-01'
ORDER BY hire_date;

-- Q6: предметы по нагрузке
SELECT
  name,
  hours_per_week,
  CASE WHEN is_profile = 1 THEN 'Профильный' ELSE 'Базовый' END AS level
FROM subjects
ORDER BY hours_per_week DESC, name;

