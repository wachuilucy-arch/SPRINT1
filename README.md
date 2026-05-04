# The University DB

University database schema and data dump from phpMyAdmin.

## Database: `theuniversitydb`

MariaDB 10.4.32 dump.

**Tables:**
- courses
- department
- exams
- gradescale
- lectures
- room
- section
- students
- units

**Features:**
- Stored procedure: RegisterStudent
- Triggers: AutoAssignGrade, Before_Lecture_Room_Check
- Views: lecture_schedule_view, student_results_portal, view_studentschedules

## Import Instructions
1. Create DB: `CREATE DATABASE theuniversitydb;`
2. Import: `mysql -u root -p theuniversitydb < theuniversitydb.sql`

Or use phpMyAdmin import.
