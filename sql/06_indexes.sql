-- ============================================================================
-- File: 06_indexes.sql
-- Type: optional | single-use
-- ============================================================================

USE medical_center_db;

-- PRIMARY KEY и UNIQUE уже создают индексы, а для
-- FOREIGN KEY InnoDB автоматически создаёт индекс при необходимости.
-- Правило левого префикса (Leftmost Prefix Rule): составной
-- индекс (a, b) помогает при поиске по (a) или (a, b), но не по (b).
-- Индексировать следует только те столбцы, по которым часто проводится поиск.

-- ============================================================================
-- PATIENTS
-- ============================================================================

-- Поиск пациентов по фамилии
CREATE INDEX idx_patients_last_name
ON patients (last_name);

-- Поиск пациентов по телефону
CREATE INDEX idx_patients_phone
ON patients (phone);

-- ============================================================================
-- DOCTORS
-- ============================================================================

-- Поиск врачей по фамилии
CREATE INDEX idx_doctors_last_name
ON doctors (last_name);

-- ============================================================================
-- SERVICES
-- ============================================================================

-- Поиск услуг по стоимости
CREATE INDEX idx_services_price
ON services (price);

-- ============================================================================
-- APPOINTMENTS
-- ============================================================================

-- Поиск записей по дате и времени
CREATE INDEX idx_appointments_start_at
ON appointments (start_at);

-- Расписание конкретного врача (левый префикс: doctor_id, затем start_at)
CREATE INDEX idx_appointments_doctor_start
ON appointments (doctor_id, start_at);

-- История посещений конкретного пациента
CREATE INDEX idx_appointments_patient_start
ON appointments (patient_id, start_at);

-- Занятость конкретного кабинета
CREATE INDEX idx_appointments_room_start
ON appointments (room_id, start_at);

-- ============================================================================
-- APPOINTMENT STATUS HISTORY
-- ============================================================================

-- История смены статусов записи с хронологической сортировкой
CREATE INDEX idx_status_history_appointment_changed
ON appointment_status_history (appointment_id, changed_at);

-- ============================================================================
-- Проверка плана выполнения через EXPLAIN (раскомментируйте при ручном запуске)
-- ============================================================================
/*
EXPLAIN
SELECT
    appointment_id,
    doctor_id,
    start_at,
    end_at
FROM appointments
WHERE doctor_id = 1
  AND start_at >= '2026-12-21 00:00:00'
  AND start_at < '2026-12-22 00:00:00'
ORDER BY start_at;

-- Список индексов из information_schema
SELECT
    TABLE_NAME,
    INDEX_NAME,
    NON_UNIQUE,
    GROUP_CONCAT(
        COLUMN_NAME
        ORDER BY SEQ_IN_INDEX
    ) AS indexed_columns
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'medical_center_db'
GROUP BY TABLE_NAME, INDEX_NAME, NON_UNIQUE
ORDER BY TABLE_NAME, INDEX_NAME;
*/