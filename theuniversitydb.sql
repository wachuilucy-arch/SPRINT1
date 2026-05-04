-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: May 04, 2026 at 09:14 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `theuniversitydb`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `RegisterStudent` (IN `p_first_name` VARCHAR(50), IN `p_last_name` VARCHAR(50), IN `p_email` VARCHAR(100), IN `p_course_code` VARCHAR(20))   BEGIN
    DECLARE v_course_id INT;
    
    -- Find course ID based on code
    SELECT course_id INTO v_course_id FROM Courses WHERE course_code = p_course_code;
    
    IF v_course_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Course code not found.';
    ELSE
        INSERT INTO Students (first_name, last_name, email, enrollment_date, course_id)
        VALUES (p_first_name, p_last_name, p_email, CURDATE(), v_course_id);
    END IF;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `courses`
--

CREATE TABLE `courses` (
  `course_id` int(11) NOT NULL,
  `course_name` varchar(150) NOT NULL,
  `course_code` varchar(20) NOT NULL,
  `description` text DEFAULT NULL,
  `duration_years` int(11) NOT NULL,
  `department` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `courses`
--

INSERT INTO `courses` (`course_id`, `course_name`, `course_code`, `description`, `duration_years`, `department`, `created_at`) VALUES
(1, 'Bachelor of Computer Science', 'BCS', '4-year computer science degree', 4, 'Computing', '2026-05-01 11:44:05'),
(2, 'Bachelor of Engineering', 'BENG', '4-year engineering degree', 4, 'Engineering', '2026-05-01 11:44:05'),
(3, 'Bachelor of Arts', 'BA', '3-year arts degree', 3, 'Arts', '2026-05-01 11:44:05'),
(4, 'Master of Computer Science', 'MCS', '2-year postgraduate degree', 2, 'Computing', '2026-05-01 11:44:05');

-- --------------------------------------------------------

--
-- Table structure for table `department`
--

CREATE TABLE `department` (
  `department_id` int(11) NOT NULL,
  `department_name` varchar(100) NOT NULL,
  `department_code` varchar(10) NOT NULL,
  `office_location` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `department`
--

INSERT INTO `department` (`department_id`, `department_name`, `department_code`, `office_location`, `created_at`) VALUES
(1, 'Computing and Information Technology', 'CIT', 'Level 3, Science Block', '2026-05-03 08:18:38'),
(2, 'School of Engineering', 'ENG', 'Ground Floor, Engineering Wing', '2026-05-03 08:18:38'),
(3, 'Humanities and Social Sciences', 'HSS', 'Level 1, Arts Building', '2026-05-03 08:18:38');

-- --------------------------------------------------------

--
-- Table structure for table `exams`
--

CREATE TABLE `exams` (
  `exam_id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `department_id` int(11) NOT NULL,
  `unit_id` int(11) NOT NULL,
  `score` int(11) NOT NULL CHECK (`score` between 0 and 100),
  `grade_assigned` char(2) DEFAULT NULL,
  `exam_date` date DEFAULT curdate()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `exams`
--

INSERT INTO `exams` (`exam_id`, `student_id`, `department_id`, `unit_id`, `score`, `grade_assigned`, `exam_date`) VALUES
(1, 6, 1, 3, 75, 'A', '2026-05-03'),
(2, 6, 1, 3, 82, 'A', '2026-05-03');

--
-- Triggers `exams`
--
DELIMITER $$
CREATE TRIGGER `AutoAssignGrade` BEFORE INSERT ON `exams` FOR EACH ROW BEGIN
    DECLARE v_grade CHAR(2);
    
    -- Find the letter grade based on the score range
    SELECT grade_letter INTO v_grade 
    FROM GradeScale 
    WHERE NEW.score BETWEEN min_score AND max_score
    LIMIT 1;
    
    SET NEW.grade_assigned = v_grade;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `gradescale`
--

CREATE TABLE `gradescale` (
  `grade_id` int(11) NOT NULL,
  `grade_letter` char(2) NOT NULL,
  `min_score` int(11) NOT NULL,
  `max_score` int(11) NOT NULL,
  `grade_points` decimal(3,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `gradescale`
--

INSERT INTO `gradescale` (`grade_id`, `grade_letter`, `min_score`, `max_score`, `grade_points`) VALUES
(1, 'A', 70, 100, 4.00),
(2, 'B', 60, 69, 3.00),
(3, 'C', 50, 59, 2.00),
(4, 'D', 40, 49, 1.00),
(5, 'F', 0, 39, 0.00);

-- --------------------------------------------------------

--
-- Table structure for table `lectures`
--

CREATE TABLE `lectures` (
  `lecture_id` int(11) NOT NULL,
  `lecture_name` varchar(150) NOT NULL,
  `lecturer_name` varchar(100) NOT NULL,
  `schedule_day` varchar(20) DEFAULT NULL,
  `start_time` time DEFAULT NULL,
  `end_time` time DEFAULT NULL,
  `room_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `department_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `lectures`
--

INSERT INTO `lectures` (`lecture_id`, `lecture_name`, `lecturer_name`, `schedule_day`, `start_time`, `end_time`, `room_id`, `created_at`, `department_id`) VALUES
(1, 'CS101 Lecture', 'Dr. Smith', 'Monday', '09:00:00', '11:00:00', 1, '2026-05-01 11:44:05', 1),
(2, 'CS101 Lab', 'Dr. Smith', 'Wednesday', '14:00:00', '16:00:00', 2, '2026-05-01 11:44:05', 1),
(3, 'CS201 Lecture', 'Prof. Johnson', 'Tuesday', '10:00:00', '12:00:00', 1, '2026-05-01 11:44:05', 1),
(4, 'CS301 Lecture', 'Dr. Williams', 'Thursday', '11:00:00', '13:00:00', 3, '2026-05-01 11:44:05', 3),
(5, 'MATH101 Lecture', 'Prof. Davis', 'Monday', '14:00:00', '16:00:00', 4, '2026-05-01 11:44:05', 1);

--
-- Triggers `lectures`
--
DELIMITER $$
CREATE TRIGGER `Before_Lecture_Room_Check` BEFORE INSERT ON `lectures` FOR EACH ROW BEGIN
    DECLARE room_cap INT;
    SELECT capacity INTO room_cap FROM Room WHERE room_id = NEW.room_id;
    
    -- Logic: If the lecture is expected to have many students (example threshold 50)
    -- but the room is too small, throw an error.
    IF room_cap < 10 THEN 
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Selected room capacity is too low for a standard lecture.';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Stand-in structure for view `lecture_schedule_view`
-- (See below for the actual view)
--
CREATE TABLE `lecture_schedule_view` (
`lecture_id` int(11)
,`lecture_name` varchar(150)
,`lecturer_name` varchar(100)
,`department_name` varchar(100)
,`unit_name` varchar(150)
,`unit_code` varchar(20)
,`schedule_day` varchar(20)
,`start_time` time
,`end_time` time
,`room_number` varchar(20)
,`building` varchar(100)
);

-- --------------------------------------------------------

--
-- Table structure for table `room`
--

CREATE TABLE `room` (
  `room_id` int(11) NOT NULL,
  `room_number` varchar(20) NOT NULL,
  `building` varchar(100) NOT NULL,
  `capacity` int(11) NOT NULL,
  `room_type` enum('lecture','lab','seminar','auditorium') DEFAULT 'lecture',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `room`
--

INSERT INTO `room` (`room_id`, `room_number`, `building`, `capacity`, `room_type`, `created_at`) VALUES
(1, 'R101', 'Science Building', 50, 'lecture', '2026-05-01 11:44:05'),
(2, 'R102', 'Science Building', 30, 'lab', '2026-05-01 11:44:05'),
(3, 'R201', 'Arts Building', 100, 'lecture', '2026-05-01 11:44:05'),
(4, 'R301', 'Main Building', 200, 'auditorium', '2026-05-01 11:44:05'),
(5, 'R401', 'Engineering Building', 40, 'lecture', '2026-05-01 11:44:05');

-- --------------------------------------------------------

--
-- Table structure for table `section`
--

CREATE TABLE `section` (
  `section_id` int(11) NOT NULL,
  `unit_id` int(11) NOT NULL,
  `lecture_id` int(11) NOT NULL,
  `semester` varchar(20) NOT NULL,
  `academic_year` varchar(20) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `section`
--

INSERT INTO `section` (`section_id`, `unit_id`, `lecture_id`, `semester`, `academic_year`, `created_at`) VALUES
(1, 1, 1, 'Fall', '2024-2025', '2026-05-01 11:44:05'),
(2, 1, 2, 'Fall', '2024-2025', '2026-05-01 11:44:05'),
(3, 2, 3, 'Fall', '2024-2025', '2026-05-01 11:44:05'),
(4, 3, 4, 'Fall', '2024-2025', '2026-05-01 11:44:05'),
(5, 5, 5, 'Fall', '2024-2025', '2026-05-01 11:44:05');

-- --------------------------------------------------------

--
-- Table structure for table `students`
--

CREATE TABLE `students` (
  `student_id` int(11) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `enrollment_date` date NOT NULL,
  `status` enum('active','inactive','graduated','suspended') DEFAULT 'active',
  `course_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `department_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `students`
--

INSERT INTO `students` (`student_id`, `first_name`, `last_name`, `email`, `phone`, `date_of_birth`, `address`, `enrollment_date`, `status`, `course_id`, `created_at`, `department_id`) VALUES
(1, 'John', 'Smith', 'john.smith@university.edu', '555-0101', '2000-05-15', '123 Main St, City', '2020-09-01', 'active', 1, '2026-05-01 11:44:05', 1),
(2, 'Jane', 'Doe', 'jane.doe@university.edu', '555-0102', '2001-03-22', '456 Oak Ave, City', '2020-09-01', 'active', 1, '2026-05-01 11:44:05', 1),
(3, 'Bob', 'Johnson', 'bob.johnson@university.edu', '555-0103', '2000-11-08', '789 Pine Rd, City', '2019-09-01', 'active', 2, '2026-05-01 11:44:05', 2),
(4, 'Alice', 'Williams', 'alice.williams@university.edu', '555-0104', '2001-07-30', '321 Elm St, City', '2021-09-01', 'active', 3, '2026-05-01 11:44:05', 3),
(5, 'Charlie', 'Brown', 'charlie.brown@university.edu', '555-0105', '2000-01-12', '654 Maple Dr, City', '2020-09-01', 'graduated', 4, '2026-05-01 11:44:05', 1),
(6, 'Edward', 'Student', 'edward.test@university.edu', NULL, NULL, NULL, '2026-05-03', 'active', 1, '2026-05-03 08:48:03', NULL),
(7, 'Edward', 'Student', 'edward.cit@university.edu', NULL, NULL, NULL, '2026-05-03', 'active', 1, '2026-05-03 08:51:29', NULL);

-- --------------------------------------------------------

--
-- Stand-in structure for view `student_results_portal`
-- (See below for the actual view)
--
CREATE TABLE `student_results_portal` (
`student_name` varchar(101)
,`unit_name` varchar(150)
,`grade` char(2)
);

-- --------------------------------------------------------

--
-- Table structure for table `units`
--

CREATE TABLE `units` (
  `unit_id` int(11) NOT NULL,
  `unit_name` varchar(150) NOT NULL,
  `unit_code` varchar(20) NOT NULL,
  `description` text DEFAULT NULL,
  `credit_hours` int(11) NOT NULL,
  `semester` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `units`
--

INSERT INTO `units` (`unit_id`, `unit_name`, `unit_code`, `description`, `credit_hours`, `semester`, `course_id`, `created_at`) VALUES
(1, 'Introduction to Programming', 'CS101', 'Basic programming concepts', 4, 1, 1, '2026-05-01 11:44:05'),
(2, 'Data Structures', 'CS201', 'Arrays, linked lists, trees', 4, 2, 1, '2026-05-01 11:44:05'),
(3, 'Database Systems', 'CS301', 'Relational database design', 4, 3, 1, '2026-05-01 11:44:05'),
(4, 'Web Development', 'CS302', 'HTML, CSS, JavaScript', 4, 3, 1, '2026-05-01 11:44:05'),
(5, 'Calculus I', 'MATH101', 'Introduction to calculus', 4, 1, 1, '2026-05-01 11:44:05'),
(6, 'Linear Algebra', 'MATH201', 'Vectors and matrices', 4, 2, 1, '2026-05-01 11:44:05');

-- --------------------------------------------------------

--
-- Stand-in structure for view `view_studentschedules`
-- (See below for the actual view)
--
CREATE TABLE `view_studentschedules` (
`student_id` int(11)
,`student_name` varchar(101)
,`unit_name` varchar(150)
,`unit_code` varchar(20)
,`lecturer_name` varchar(100)
,`schedule_day` varchar(20)
,`start_time` time
,`room_number` varchar(20)
,`building` varchar(100)
);

-- --------------------------------------------------------

--
-- Structure for view `lecture_schedule_view`
--
DROP TABLE IF EXISTS `lecture_schedule_view`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `lecture_schedule_view`  AS SELECT `l`.`lecture_id` AS `lecture_id`, `l`.`lecture_name` AS `lecture_name`, `l`.`lecturer_name` AS `lecturer_name`, `d`.`department_name` AS `department_name`, `u`.`unit_name` AS `unit_name`, `u`.`unit_code` AS `unit_code`, `l`.`schedule_day` AS `schedule_day`, `l`.`start_time` AS `start_time`, `l`.`end_time` AS `end_time`, `r`.`room_number` AS `room_number`, `r`.`building` AS `building` FROM ((((`lectures` `l` join `department` `d` on(`l`.`department_id` = `d`.`department_id`)) join `section` `s` on(`l`.`lecture_id` = `s`.`lecture_id`)) join `units` `u` on(`s`.`unit_id` = `u`.`unit_id`)) join `room` `r` on(`l`.`room_id` = `r`.`room_id`)) ;

-- --------------------------------------------------------

--
-- Structure for view `student_results_portal`
--
DROP TABLE IF EXISTS `student_results_portal`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `student_results_portal`  AS SELECT concat(`s`.`first_name`,' ',`s`.`last_name`) AS `student_name`, `u`.`unit_name` AS `unit_name`, `e`.`grade_assigned` AS `grade` FROM ((`exams` `e` join `students` `s` on(`e`.`student_id` = `s`.`student_id`)) join `units` `u` on(`e`.`unit_id` = `u`.`unit_id`)) ;

-- --------------------------------------------------------

--
-- Structure for view `view_studentschedules`
--
DROP TABLE IF EXISTS `view_studentschedules`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `view_studentschedules`  AS SELECT `s`.`student_id` AS `student_id`, concat(`s`.`first_name`,' ',`s`.`last_name`) AS `student_name`, `u`.`unit_name` AS `unit_name`, `u`.`unit_code` AS `unit_code`, `l`.`lecturer_name` AS `lecturer_name`, `l`.`schedule_day` AS `schedule_day`, `l`.`start_time` AS `start_time`, `r`.`room_number` AS `room_number`, `r`.`building` AS `building` FROM (((((`students` `s` join `courses` `c` on(`s`.`course_id` = `c`.`course_id`)) join `units` `u` on(`c`.`course_id` = `u`.`course_id`)) join `section` `sec` on(`u`.`unit_id` = `sec`.`unit_id`)) join `lectures` `l` on(`sec`.`lecture_id` = `l`.`lecture_id`)) join `room` `r` on(`l`.`room_id` = `r`.`room_id`)) ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `courses`
--
ALTER TABLE `courses`
  ADD PRIMARY KEY (`course_id`),
  ADD UNIQUE KEY `course_code` (`course_code`);

--
-- Indexes for table `department`
--
ALTER TABLE `department`
  ADD PRIMARY KEY (`department_id`),
  ADD UNIQUE KEY `department_name` (`department_name`),
  ADD UNIQUE KEY `department_code` (`department_code`);

--
-- Indexes for table `exams`
--
ALTER TABLE `exams`
  ADD PRIMARY KEY (`exam_id`),
  ADD KEY `student_id` (`student_id`),
  ADD KEY `department_id` (`department_id`),
  ADD KEY `unit_id` (`unit_id`);

--
-- Indexes for table `gradescale`
--
ALTER TABLE `gradescale`
  ADD PRIMARY KEY (`grade_id`),
  ADD UNIQUE KEY `grade_letter` (`grade_letter`);

--
-- Indexes for table `lectures`
--
ALTER TABLE `lectures`
  ADD PRIMARY KEY (`lecture_id`),
  ADD KEY `room_id` (`room_id`),
  ADD KEY `fk_lecture_department` (`department_id`);

--
-- Indexes for table `room`
--
ALTER TABLE `room`
  ADD PRIMARY KEY (`room_id`),
  ADD UNIQUE KEY `room_number` (`room_number`);

--
-- Indexes for table `section`
--
ALTER TABLE `section`
  ADD PRIMARY KEY (`section_id`),
  ADD UNIQUE KEY `unique_unit_lecture` (`unit_id`,`lecture_id`,`semester`,`academic_year`),
  ADD KEY `lecture_id` (`lecture_id`);

--
-- Indexes for table `students`
--
ALTER TABLE `students`
  ADD PRIMARY KEY (`student_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `course_id` (`course_id`),
  ADD KEY `fk_student_department` (`department_id`);

--
-- Indexes for table `units`
--
ALTER TABLE `units`
  ADD PRIMARY KEY (`unit_id`),
  ADD UNIQUE KEY `unit_code` (`unit_code`),
  ADD KEY `course_id` (`course_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `courses`
--
ALTER TABLE `courses`
  MODIFY `course_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `department`
--
ALTER TABLE `department`
  MODIFY `department_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `exams`
--
ALTER TABLE `exams`
  MODIFY `exam_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `gradescale`
--
ALTER TABLE `gradescale`
  MODIFY `grade_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `lectures`
--
ALTER TABLE `lectures`
  MODIFY `lecture_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `room`
--
ALTER TABLE `room`
  MODIFY `room_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `section`
--
ALTER TABLE `section`
  MODIFY `section_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `students`
--
ALTER TABLE `students`
  MODIFY `student_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `units`
--
ALTER TABLE `units`
  MODIFY `unit_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `exams`
--
ALTER TABLE `exams`
  ADD CONSTRAINT `exams_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`),
  ADD CONSTRAINT `exams_ibfk_2` FOREIGN KEY (`department_id`) REFERENCES `department` (`department_id`),
  ADD CONSTRAINT `exams_ibfk_3` FOREIGN KEY (`unit_id`) REFERENCES `units` (`unit_id`);

--
-- Constraints for table `lectures`
--
ALTER TABLE `lectures`
  ADD CONSTRAINT `fk_lecture_department` FOREIGN KEY (`department_id`) REFERENCES `department` (`department_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `lectures_ibfk_1` FOREIGN KEY (`room_id`) REFERENCES `room` (`room_id`) ON UPDATE CASCADE;

--
-- Constraints for table `section`
--
ALTER TABLE `section`
  ADD CONSTRAINT `section_ibfk_1` FOREIGN KEY (`unit_id`) REFERENCES `units` (`unit_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `section_ibfk_2` FOREIGN KEY (`lecture_id`) REFERENCES `lectures` (`lecture_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `students`
--
ALTER TABLE `students`
  ADD CONSTRAINT `fk_student_department` FOREIGN KEY (`department_id`) REFERENCES `department` (`department_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `students_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`course_id`) ON UPDATE CASCADE;

--
-- Constraints for table `units`
--
ALTER TABLE `units`
  ADD CONSTRAINT `units_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`course_id`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
