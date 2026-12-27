-- ============================================================================
-- File: 07_views.sql
-- Type: optional | repeatable
-- ============================================================================

USE medical_center_db;

-- ============================================================================
-- 1. DOCTORS AND SPECIALTIES (Врачи и специальности)
-- LEFT JOIN сохраняет врачей даже без привязанных специальностей.
-- ============================================================================
CREATE OR REPLACE VIEW v_doctor_specialties AS
SELECT
    d.doctor_id,
    CONCAT_WS(' ', d.first_name, d.middle_name, d.last_name ) AS doctor_full_name,
    d.is_active AS doctor_is_active,
    s.specialty_id,
    s.name AS specialty_name,
    s.is_active AS specialty_is_active
FROM doctors AS d
LEFT JOIN doctor_specialties AS ds
    ON d.doctor_id = ds.doctor_id
LEFT JOIN specialties AS s
    ON ds.specialty_id = s.specialty_id;

-- ============================================================================
-- 2. DOCTORS AND SERVICES (Врачи и услуги)
-- LEFT JOIN сохраняет врачей даже без привязанных услуг.
-- ============================================================================
CREATE OR REPLACE VIEW v_doctor_services AS
SELECT
    d.doctor_id,
    CONCAT_WS(' ', d.first_name, d.middle_name, d.last_name) AS doctor_full_name,
    s.service_id,
    s.name AS service_name,
    s.duration_minutes,
    s.price,
    s.is_active AS service_is_active
FROM doctors AS d
LEFT JOIN doctor_services AS ds
    ON d.doctor_id = ds.doctor_id
LEFT JOIN services AS s
    ON ds.service_id = s.service_id;

-- ============================================================================
-- 3. APPOINTMENT SCHEDULE (Полное расписание приёмов)
-- ============================================================================
CREATE OR REPLACE VIEW v_appointment_schedule AS
SELECT
    a.appointment_id,
    a.patient_id,
    CONCAT_WS(' ', p.first_name, p.middle_name, p.last_name) AS patient_full_name,
    a.doctor_id,
    CONCAT_WS(' ', d.first_name, d.middle_name, d.last_name) AS doctor_full_name,
    a.specialty_id,
    sp.name AS specialty_name,
    a.service_id,
    s.name AS service_name,
    a.room_id,
    r.room_number,
    a.status_id,
    st.name AS appointment_status,
    a.start_at,
    a.end_at,
    a.price_at_booking,
    a.notes
FROM appointments AS a
INNER JOIN patients AS p
    ON a.patient_id = p.patient_id
INNER JOIN doctors AS d
    ON a.doctor_id = d.doctor_id
INNER JOIN specialties AS sp
    ON a.specialty_id = sp.specialty_id
INNER JOIN services AS s
    ON a.service_id = s.service_id
INNER JOIN rooms AS r
    ON a.room_id = r.room_id
INNER JOIN appointment_statuses AS st
    ON a.status_id = st.status_id;

-- ============================================================================
-- Проверка представлений (раскомментируйте при ручном запуске)
-- ============================================================================
/*
-- 1. Все врачи и их специальности
SELECT *
FROM v_doctor_specialties
ORDER BY doctor_full_name;

-- 2. Краткое расписание приёмов
SELECT
    patient_full_name,
    doctor_full_name,
    service_name,
    start_at,
    room_number,
    appointment_status
FROM v_appointment_schedule
ORDER BY start_at;

-- 3. Количество записей по каждому врачу из расписания
SELECT
    doctor_full_name,
    COUNT(appointment_id) AS total_appointments
FROM v_appointment_schedule
GROUP BY doctor_id, doctor_full_name
ORDER BY total_appointments DESC;

-- 4. Активные врачи и их специальности
SELECT
    doctor_id,
    doctor_full_name,
    specialty_name,
    specialty_is_active
FROM v_doctor_specialties
WHERE doctor_is_active = TRUE
ORDER BY doctor_full_name, specialty_name;

-- 5. Все записи со статусом Completed
SELECT
    appointment_id,
    patient_full_name,
    doctor_full_name,
    service_name,
    start_at,
    end_at,
    price_at_booking
FROM v_appointment_schedule
WHERE appointment_status = 'Completed'
ORDER BY start_at;

-- 6. Общая стоимость записанных услуг по каждому врачу
SELECT
    doctor_id,
    doctor_full_name,
    COALESCE(SUM(price_at_booking), 0) AS total_revenue
FROM v_appointment_schedule
GROUP BY
    doctor_id,
    doctor_full_name
ORDER BY total_revenue DESC;
*/