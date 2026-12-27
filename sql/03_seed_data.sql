-- ============================================================================
-- File: 03_seed_data.sql
-- Type: optional | single-use | IDs are specified explicitly
-- ============================================================================

USE medical_center_db;

-- ============================================================================
-- 1. SPECIALTIES
-- ============================================================================
INSERT INTO specialties
    (specialty_id, name, description)
VALUES
    (1, 'Cardiology', 'Diagnosis and treatment of cardiovascular diseases'),
    (2, 'Therapy', 'General medical practice'),
    (3, 'Neurology', 'Diagnosis and treatment of nervous system diseases'),
    (4, 'Pediatrics', 'Medical care for children');

-- ============================================================================
-- 2. SERVICES
-- ============================================================================
INSERT INTO services
    (service_id, name, description, duration_minutes, price)
VALUES
    (1, 'Cardiologist consultation', 'Consultation with a cardiologist', 30, 800.00),
    (2, 'ECG', 'Electrocardiography', 15, 450.00),
    (3, 'Cardiac ultrasound', 'Ultrasound examination of the heart', 40, 1200.00),
    (4, 'Neurologist consultation', 'Consultation with a neurologist', 30, 750.00),
    (5, 'General practitioner consultation', 'General medical consultation', 20, 600.00),
    (6, 'Pediatric consultation', 'Consultation with a pediatrician', 30, 700.00);

-- ============================================================================
-- 3. APPOINTMENT STATUSES
-- ============================================================================
INSERT INTO appointment_statuses
    (status_id, name, description)
VALUES
    (1, 'Scheduled', 'Appointment scheduled'),
    (2, 'Confirmed', 'Appointment confirmed'),
    (3, 'Completed', 'Appointment completed'),
    (4, 'Cancelled', 'Appointment cancelled'),
    (5, 'No-show', 'Patient did not arrive');

-- ============================================================================
-- 4. ROOMS
-- ============================================================================
INSERT INTO rooms
    (room_id, room_number, description)
VALUES
    (1, '101', 'Cardiology room'),
    (2, '102', 'General consultation room'),
    (3, '201', 'Neurology room'),
    (4, '202', 'Pediatrics room');

-- ============================================================================
-- 5. PATIENTS
-- ============================================================================
INSERT INTO patients
    (patient_id, first_name, last_name, middle_name,
     date_of_birth, phone, email)
VALUES
    (1, 'Анна', 'Петрова', NULL, '1992-04-15', '+380000000001', 'anna@example.test'),
    (2, 'Олег', 'Коваленко', NULL, '1985-11-02', '+380000000002', NULL),
    (3, 'Мария', 'Шевченко', NULL, '2001-07-22', '+380000000003', 'maria@example.test'),
    (4, 'Оксана', 'Мельник', NULL, '1978-02-10', '+380000000004', NULL), -- non-UNIQUE
    (5, 'Андрей', 'Мельник', NULL, '1975-08-19', '+380000000004', 'andrew@example.test');

-- ============================================================================
-- 6. DOCTORS
-- ============================================================================
INSERT INTO doctors
    (doctor_id, first_name, last_name, middle_name, phone, email)
VALUES
    (1, 'Александр', 'Иванов', 'Петрович', '+380000000101', 'ivanov@example.test'),
    (2, 'Елена', 'Коваленко', 'Сергеевна', '+380000000102', 'kovalenko@example.test'),
    (3, 'Ирина', 'Шевченко', 'Николаевна', '+380000000103', 'shevchenko@example.test'),
    (4, 'Андрей', 'Мельник', 'Олегович', '+380000000104', 'melnyk@example.test');

-- ============================================================================
-- 7. DOCTOR SPECIALTIES
-- ============================================================================
INSERT INTO doctor_specialties
    (doctor_id, specialty_id)
VALUES
    (1, 1),
    (1, 2),
    (2, 3),
    (3, 4),
    (4, 2);

-- ============================================================================
-- 8. DOCTOR SERVICES
-- ============================================================================
INSERT INTO doctor_services
    (doctor_id, service_id)
VALUES
    (1, 1),
    (1, 2),
    (1, 3),
    (1, 5),
    (2, 4),
    (3, 6),
    (4, 5);

-- ============================================================================
-- 9. APPOINTMENTS
-- ============================================================================
INSERT INTO appointments
    (appointment_id, patient_id, doctor_id, specialty_id,
     service_id, room_id, status_id,
     start_at, end_at, price_at_booking, notes)
VALUES
    (1, 1, 1, 1, 1, 1, 2, '2026-12-21 09:00:00', '2026-12-21 09:30:00', 800.00, 'Initial cardiology consultation'),
    (2, 2, 1, 1, 2, 1, 1, '2026-12-21 09:30:00', '2026-12-21 09:45:00', 450.00, NULL),
    (3, 3, 2, 3, 4, 3, 1, '2026-12-21 10:00:00', '2026-12-21 10:30:00', 750.00, NULL),
    (4, 4, 3, 4, 6, 4, 3, '2026-12-19 11:00:00', '2026-12-19 11:30:00', 700.00, 'Completed pediatric consultation'),
    (5, 5, 4, 2, 5, 2, 4, '2026-12-21 11:00:00', '2026-12-21 11:20:00', 600.00, 'Cancelled by patient'),
    (6, 1, 1, 2, 5, 1, 1, '2026-12-21 10:00:00', '2026-12-21 10:20:00', 600.00, 'Therapy consultation');

-- ============================================================================
-- Проверка загруженных данных (раскомментируйте при ручном запуске)
-- ============================================================================
/*
SELECT COUNT(*) AS total_patients
FROM patients;

SELECT *
FROM doctor_specialties;

SELECT *
FROM appointments;
*/