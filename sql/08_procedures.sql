-- ============================================================================
-- File: 08_procedures.sql
-- Type: optional | repeatable
-- ============================================================================

USE medical_center_db;

-- ============================================================================
-- 1. Расписание врача на выбранную дату
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_get_doctor_schedule;

DELIMITER $$

CREATE PROCEDURE sp_get_doctor_schedule(
    IN p_doctor_id INT UNSIGNED,
    IN p_date DATE
)
BEGIN
    SELECT
        appointment_id,
        patient_full_name,
        doctor_full_name,
        specialty_name,
        service_name,
        room_number,
        appointment_status,
        start_at,
        end_at,
        price_at_booking
    FROM v_appointment_schedule
    WHERE doctor_id = p_doctor_id
      AND start_at >= p_date
      AND start_at < DATE_ADD(p_date, INTERVAL 1 DAY)
    ORDER BY start_at;
END$$

DELIMITER ;

-- ============================================================================
-- 2. История посещений пациента (от новых к более ранним)
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_get_patient_appointments;

DELIMITER $$

CREATE PROCEDURE sp_get_patient_appointments(
    IN p_patient_id INT UNSIGNED
)
BEGIN
    SELECT
        appointment_id,
        patient_full_name,
        doctor_full_name,
        specialty_name,
        service_name,
        room_number,
        appointment_status,
        start_at,
        end_at,
        price_at_booking
    FROM v_appointment_schedule
    WHERE patient_id = p_patient_id
    ORDER BY start_at DESC;
END$$

DELIMITER ;

-- ============================================================================
-- 3. Количество записей врача (возвращает значение через OUT-параметр)
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_count_doctor_appointments;

DELIMITER $$

CREATE PROCEDURE sp_count_doctor_appointments(
    IN p_doctor_id INT UNSIGNED,
    OUT p_total BIGINT UNSIGNED
)
BEGIN
    SELECT COUNT(*)
    INTO p_total
    FROM appointments
    WHERE doctor_id = p_doctor_id;
END$$

DELIMITER ;

-- ============================================================================
-- Примеры вызовов и проверки процедур (раскомментируйте при ручном запуске)
-- ============================================================================
/*
-- Показать все процедуры в базе
SHOW PROCEDURE STATUS
WHERE Db = 'medical_center_db';

-- Список процедур из information_schema
SELECT
    ROUTINE_NAME,
    ROUTINE_TYPE,
    CREATED
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'medical_center_db'
  AND ROUTINE_TYPE = 'PROCEDURE';

-- Расписание врача №1 за 2026-12-21
CALL sp_get_doctor_schedule(1, '2026-12-21');

-- История посещений пациента №1
CALL sp_get_patient_appointments(1);

-- Подсчёт записей врача №1 через OUT-параметр
CALL sp_count_doctor_appointments(1, @total);
SELECT @total AS total_appointments;
*/