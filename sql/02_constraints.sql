-- ============================================================================
-- File: 02_constraints.sql
-- Type: required | single-use
-- ============================================================================

USE medical_center_db;

-- Соглашение об именовании: fk_<текущая_таблица>_<главная_таблица>.

-- ============================================================================
-- DOCTOR SPECIALTIES
-- При удалении врача или специальности удаляем привязку (ON DELETE CASCADE)
-- ============================================================================
ALTER TABLE doctor_specialties
    -- fk_doctor_specialties_doctor — следит, чтобы doctor_id реально существовал в таблице doctors
    ADD CONSTRAINT fk_doctor_specialties_doctor
        FOREIGN KEY (doctor_id)
        REFERENCES doctors (doctor_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    -- fk_doctor_specialties_specialty — следит, чтобы specialty_id реально существовал в таблице specialties.
    ADD CONSTRAINT fk_doctor_specialties_specialty
        FOREIGN KEY (specialty_id)
        REFERENCES specialties (specialty_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE;

-- ============================================================================
-- DOCTOR SERVICES
-- При удалении врача или услуги удаляем привязку (ON DELETE CASCADE)
-- ============================================================================
ALTER TABLE doctor_services
    ADD CONSTRAINT fk_doctor_services_doctor
        FOREIGN KEY (doctor_id)
        REFERENCES doctors (doctor_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    ADD CONSTRAINT fk_doctor_services_service
        FOREIGN KEY (service_id)
        REFERENCES services (service_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE;

-- ============================================================================
-- APPOINTMENTS
-- Составные FK гарантируют, что врач действительно имеет указанную
-- специальность и оказывает выбранную услугу. ON DELETE RESTRICT защищает
-- историю записей от случайного удаления связанных сущностей.
-- ============================================================================
ALTER TABLE appointments
    ADD CONSTRAINT fk_appointments_patient
        FOREIGN KEY (patient_id)
        REFERENCES patients (patient_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    ADD CONSTRAINT fk_appointments_doctor_specialty
        FOREIGN KEY (doctor_id, specialty_id)
        REFERENCES doctor_specialties (doctor_id, specialty_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    ADD CONSTRAINT fk_appointments_doctor_service
        FOREIGN KEY (doctor_id, service_id)
        REFERENCES doctor_services (doctor_id, service_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    ADD CONSTRAINT fk_appointments_room
        FOREIGN KEY (room_id)
        REFERENCES rooms (room_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    ADD CONSTRAINT fk_appointments_status
        FOREIGN KEY (status_id)
        REFERENCES appointment_statuses (status_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE;

-- ============================================================================
-- Appointment status history foreign keys
-- Связи журнала смены статусов с записями (appointments) и справочником
-- статусов (appointment_statuses)
-- ============================================================================
ALTER TABLE appointment_status_history
    ADD CONSTRAINT fk_status_history_appointment
        FOREIGN KEY (appointment_id)
        REFERENCES appointments (appointment_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    ADD CONSTRAINT fk_status_history_old_status
        FOREIGN KEY (old_status_id)
        REFERENCES appointment_statuses (status_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    ADD CONSTRAINT fk_status_history_new_status
        FOREIGN KEY (new_status_id)
        REFERENCES appointment_statuses (status_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE;

-- ============================================================================
-- Проверка созданных ограничений (раскомментируйте при ручном запуске)
-- ============================================================================
/*
-- Проверка ограничений и ключей
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'medical_center_db'
ORDER BY TABLE_NAME, CONSTRAINT_TYPE;

-- Проверка внешних ключей
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE CONSTRAINT_SCHEMA = 'medical_center_db'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, CONSTRAINT_NAME, ORDINAL_POSITION;
*/