-- ============================================================================
-- File: 11_functions.sql
-- Type: optional | repeatable
-- ============================================================================

USE medical_center_db;

-- ============================================================================
-- 1. DOCTOR APPOINTMENT COUNT
-- Возвращает количество записей на приём для указанного врача.
-- ============================================================================
DROP FUNCTION IF EXISTS fn_doctor_appointment_count;

DELIMITER $$

CREATE FUNCTION fn_doctor_appointment_count(
    p_doctor_id INT UNSIGNED
)
RETURNS BIGINT UNSIGNED
READS SQL DATA
BEGIN
    DECLARE v_count BIGINT UNSIGNED DEFAULT 0;

    SELECT COUNT(*)
    INTO v_count
    FROM appointments
    WHERE doctor_id = p_doctor_id;
    
    RETURN v_count;
END$$

DELIMITER ;

-- ============================================================================
-- 2. DOCTOR BOOKING AMOUNT
-- Возвращает общую сумму забронированных услуг по врачу (0.00, если записей нет).
-- ============================================================================
DROP FUNCTION IF EXISTS fn_doctor_booking_amount;

DELIMITER $$

CREATE FUNCTION fn_doctor_booking_amount(
    p_doctor_id INT UNSIGNED
)
RETURNS DECIMAL(18,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(18,2) DEFAULT 0.00;

    SELECT COALESCE(SUM(price_at_booking), 0.00)
    INTO v_total
    FROM appointments
    WHERE doctor_id = p_doctor_id;

    RETURN v_total;
END$$

DELIMITER ;

-- ============================================================================
-- 3. FORMAT PERSON NAME
-- Склеивает имя, отчество и фамилию через пробел, пропуская NULL в middle_name.
-- ============================================================================
DROP FUNCTION IF EXISTS fn_format_person_name;

DELIMITER $$

CREATE FUNCTION fn_format_person_name(
    p_first_name VARCHAR(100),
    p_middle_name VARCHAR(100),
    p_last_name VARCHAR(100)
)
RETURNS VARCHAR(302)
DETERMINISTIC
NO SQL
BEGIN
    RETURN CONCAT_WS(
        ' ',
        p_first_name,
        p_middle_name,
        p_last_name
    );
END$$

DELIMITER ;

-- ============================================================================
-- Проверка и примеры использования функций (раскомментируйте при ручном запуске)
-- ============================================================================
/*
-- Показать все функции в базе
SHOW FUNCTION STATUS
WHERE Db = 'medical_center_db';

-- Список функций из information_schema
SELECT
    ROUTINE_NAME,
    DATA_TYPE,
    IS_DETERMINISTIC,
    SQL_DATA_ACCESS
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'medical_center_db'
  AND ROUTINE_TYPE = 'FUNCTION';

-- 1. Количество записей врача
SELECT fn_doctor_appointment_count(1);

-- 2. Общая сумма записей врача
SELECT fn_doctor_booking_amount(1);

-- 3. Форматирование ФИО
SELECT fn_format_person_name('Александр', 'Петрович', 'Иванов');

-- 4. Сводка по всем врачам с использованием пользовательских функций
SELECT
    d.doctor_id,
    fn_format_person_name(
        d.first_name,
        d.middle_name,
        d.last_name
    ) AS doctor_name,
    fn_doctor_appointment_count(d.doctor_id) AS appointment_count,
    fn_doctor_booking_amount(d.doctor_id) AS booking_amount
FROM doctors AS d
ORDER BY booking_amount DESC;
*/