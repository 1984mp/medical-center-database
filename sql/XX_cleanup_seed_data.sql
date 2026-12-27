-- ============================================================================
-- File: XX_cleanup_seed_data.sql
-- Type: optional | single-use | IDs are specified explicitly
-- ============================================================================

USE medical_center_db;

-- ============================================================================
-- 1. APPOINTMENT STATUS HISTORY
-- ============================================================================
DELETE FROM appointment_status_history
WHERE appointment_id IN (1, 2, 3, 4, 5, 6);

-- ============================================================================
-- 2. APPOINTMENTS
-- ============================================================================
DELETE FROM appointments
WHERE appointment_id IN (1, 2, 3, 4, 5, 6);

-- ============================================================================
-- 3. DOCTOR SERVICES
-- ============================================================================
DELETE FROM doctor_services
WHERE (doctor_id, service_id) IN (
    (1, 1),
    (1, 2),
    (1, 3),
    (1, 5),
    (2, 4),
    (3, 6),
    (4, 5)
);

-- ============================================================================
-- 4. DOCTOR SPECIALTIES
-- ============================================================================
DELETE FROM doctor_specialties
WHERE (doctor_id, specialty_id) IN (
    (1, 1),
    (1, 2),
    (2, 3),
    (3, 4),
    (4, 2)
);

-- ============================================================================
-- 5. DOCTORS
-- ============================================================================
DELETE FROM doctors
WHERE doctor_id IN (1, 2, 3, 4);

-- ============================================================================
-- 6. PATIENTS
-- ============================================================================
DELETE FROM patients
WHERE patient_id IN (1, 2, 3, 4, 5);

-- ============================================================================
-- 7. ROOMS
-- ============================================================================
DELETE FROM rooms
WHERE room_id IN (1, 2, 3, 4);

-- ============================================================================
-- 8. APPOINTMENT STATUSES
-- ============================================================================
DELETE FROM appointment_statuses
WHERE status_id IN (1, 2, 3, 4, 5);

-- ============================================================================
-- 9. SERVICES
-- ============================================================================
DELETE FROM services
WHERE service_id IN (1, 2, 3, 4, 5, 6);

-- ============================================================================
-- 10. SPECIALTIES
-- ============================================================================
DELETE FROM specialties
WHERE specialty_id IN (1, 2, 3, 4);

-- ============================================================================
-- Verify cleanup
-- ============================================================================
/*
SELECT 'specialties' AS table_name, COUNT(*) AS total FROM specialties
UNION ALL
SELECT 'services', COUNT(*) FROM services
UNION ALL
SELECT 'appointment_statuses', COUNT(*) FROM appointment_statuses
UNION ALL
SELECT 'rooms', COUNT(*) FROM rooms
UNION ALL
SELECT 'patients', COUNT(*) FROM patients
UNION ALL
SELECT 'doctors', COUNT(*) FROM doctors
UNION ALL
SELECT 'doctor_specialties', COUNT(*) FROM doctor_specialties
UNION ALL
SELECT 'doctor_services', COUNT(*) FROM doctor_services
UNION ALL
SELECT 'appointments', COUNT(*) FROM appointments;
*/