CREATE DATABASE IF NOT EXISTS smart_campus
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE smart_campus;

DROP TABLE IF EXISTS event_registrations;
DROP TABLE IF EXISTS timetable_items;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS announcements;
DROP TABLE IF EXISTS users;

CREATE TABLE IF NOT EXISTS users (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(160) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('student', 'admin') NOT NULL DEFAULT 'student',
  avatar_url VARCHAR(500),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS announcements (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(180) NOT NULL,
  body TEXT NOT NULL,
  category VARCHAR(80) NOT NULL DEFAULT 'General',
  is_pinned BOOLEAN NOT NULL DEFAULT FALSE,
  created_by INT UNSIGNED,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_announcements_title (title),
  CONSTRAINT fk_announcements_created_by
    FOREIGN KEY (created_by) REFERENCES users(id)
    ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS events (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(180) NOT NULL,
  description TEXT NOT NULL,
  location VARCHAR(180) NOT NULL,
  start_at DATETIME NOT NULL,
  end_at DATETIME NOT NULL,
  image_url VARCHAR(700) NOT NULL,
  created_by INT UNSIGNED,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_events_title_start (title, start_at),
  CONSTRAINT fk_events_created_by
    FOREIGN KEY (created_by) REFERENCES users(id)
    ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS timetable_items (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  course VARCHAR(160) NOT NULL,
  room VARCHAR(80) NOT NULL,
  start_at DATETIME NOT NULL,
  end_at DATETIME NOT NULL,
  lecturer VARCHAR(120) NOT NULL,
  created_by INT UNSIGNED,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_timetable_course_start (course, start_at),
  CONSTRAINT fk_timetable_created_by
    FOREIGN KEY (created_by) REFERENCES users(id)
    ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS event_registrations (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL,
  event_id INT UNSIGNED NOT NULL,
  note_photo_path VARCHAR(700),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_event_registration (user_id, event_id),
  CONSTRAINT fk_registrations_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_registrations_event
    FOREIGN KEY (event_id) REFERENCES events(id)
    ON DELETE CASCADE
);

INSERT INTO users (full_name, email, password_hash, role, avatar_url)
VALUES
  (
    'Demo Student',
    'student@university.edu',
    '$2a$10$cpjXzAOQBw46QlXY4idcwe1GGtfW80J0AytzMOVPDB2mlcF1LbDmG',
    'student',
    'https://api.dicebear.com/7.x/avataaars/png?seed=Demo%20Student'
  ),
  (
    'Campus Admin',
    'admin@university.edu',
    '$2a$10$cpjXzAOQBw46QlXY4idcwe1GGtfW80J0AytzMOVPDB2mlcF1LbDmG',
    'admin',
    'https://api.dicebear.com/7.x/avataaars/png?seed=Campus%20Admin'
  )
ON DUPLICATE KEY UPDATE email = VALUES(email);

INSERT INTO announcements (title, body, category, is_pinned, created_by)
VALUES
  ('Midterm Exam Schedule', 'The midterm exam schedule is now available. Please check your timetable.', 'Academic', TRUE, 2),
  ('Library Hours Update', 'New extended hours during exam period.', 'General', FALSE, 2),
  ('Campus Maintenance', 'Network maintenance on Friday, 4:00 PM-6:00 PM.', 'General', FALSE, 2),
  ('Sports Day Registration', 'Annual sports day registration closes this week.', 'General', FALSE, 2),
  ('Scholarship Reminder', 'Submit your scholarship renewal form before Monday.', 'Academic', TRUE, 2)
ON DUPLICATE KEY UPDATE title = VALUES(title);

INSERT INTO events (title, description, location, start_at, end_at, image_url, created_by)
VALUES
  ('Tech Festival 2026', 'A flagship technology event with keynote talks, live demos, and student innovation showcases.', 'Main Campus Arena', '2026-05-08 09:00:00', '2026-05-08 17:00:00', 'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?auto=format&fit=crop&w=1200&q=80', 2),
  ('Hackathon Challenge', 'An intense coding sprint where teams solve real campus and industry challenges.', 'Engineering Building', '2026-05-12 10:00:00', '2026-05-12 18:00:00', 'https://images.unsplash.com/photo-1515187029135-18ee286d815b?auto=format&fit=crop&w=1200&q=80', 2),
  ('Career Fair', 'Meet recruiters, explore internships, and attend career coaching sessions.', 'Student Center', '2026-05-16 09:30:00', '2026-05-16 16:30:00', 'https://images.unsplash.com/photo-1552664730-d307ca884978?auto=format&fit=crop&w=1200&q=80', 2),
  ('AI Workshop Series', 'Hands-on AI sessions covering model building, deployment, and ethical AI practices.', 'Innovation Hub', '2026-05-20 11:00:00', '2026-05-20 15:00:00', 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?auto=format&fit=crop&w=1200&q=80', 2)
ON DUPLICATE KEY UPDATE title = VALUES(title);

INSERT INTO timetable_items (course, room, start_at, end_at, lecturer, created_by)
VALUES
  ('Mobile Computing', 'Room A10', '2026-05-01 08:00:00', '2026-05-01 10:00:00', 'Dr. Smith', 2),
  ('Artificial Intelligence', 'Room B11', '2026-05-01 10:00:00', '2026-05-01 12:00:00', 'Prof. Nguyen', 2),
  ('Operating Systems', 'Room C12', '2026-05-01 12:00:00', '2026-05-01 14:00:00', 'Dr. Ibrahim', 2),
  ('Data Structures', 'Room D13', '2026-05-01 14:00:00', '2026-05-01 16:00:00', 'Prof. Gomez', 2),
  ('Cloud Services', 'Room A14', '2026-05-02 09:00:00', '2026-05-02 11:00:00', 'Dr. Ahmed', 2)
ON DUPLICATE KEY UPDATE course = VALUES(course);
