-- ============================================================================
-- File: 12_programming_fundamentals.sql
-- Type: optional | dev-only (do NOT run in production)
-- ============================================================================

USE medical_center_db;

-- ============================================================================
-- Процедура: sp_demo_doctor_workload
-- Назначение: оценивает загрузку врача (No appointments / Low / Moderate / High)
--             в зависимости от количества записей в таблице appointments.
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_demo_doctor_workload;

DELIMITER $$

CREATE PROCEDURE sp_demo_doctor_workload(
    IN p_doctor_id INT UNSIGNED
)
BEGIN
    DECLARE v_doctor_name VARCHAR(302);
    DECLARE v_appointment_count BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_workload VARCHAR(30);
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;

    -- Получаем ФИО врача (CONCAT_WS пропускает NULL в middle_name)
    SELECT CONCAT_WS(' ', first_name, middle_name, last_name)
    INTO v_doctor_name
    FROM doctors
    WHERE doctor_id = p_doctor_id;

    -- Проверяем, найден ли врач
    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Doctor not found';
    END IF;

    -- Считаем записи врача
    SELECT COUNT(*)
    INTO v_appointment_count
    FROM appointments
    WHERE doctor_id = p_doctor_id;

    -- Определяем уровень загрузки по количеству записей через CASE
    CASE
        WHEN v_appointment_count = 0 THEN
            SET v_workload = 'No appointments';
        WHEN v_appointment_count <= 2 THEN
            SET v_workload = 'Low';
        WHEN v_appointment_count <= 5 THEN
            SET v_workload = 'Moderate';
        ELSE
            SET v_workload = 'High';
    END CASE;

    -- Возвращаем результат
    SELECT
        p_doctor_id AS doctor_id,
        v_doctor_name AS doctor_name,
        v_appointment_count AS appointment_count,
        v_workload AS workload;
END$$

DELIMITER ;

-- ============================================================================
-- Процедура: sp_demo_loops
-- Назначение: демонстрирует работу циклов WHILE, REPEAT и LOOP;
--             считает сумму чисел от 1 до p_limit (и отдельно сумму чётных).
-- Пример:     CALL sp_demo_loops(10);
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_demo_loops;

DELIMITER $$

CREATE PROCEDURE sp_demo_loops(
    IN p_limit SMALLINT UNSIGNED
)
BEGIN
    DECLARE v_counter INT UNSIGNED DEFAULT 1;
    DECLARE v_while_sum BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_repeat_sum BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_even_sum BIGINT UNSIGNED DEFAULT 0;
    DECLARE v_loop_counter INT UNSIGNED DEFAULT 1;

    -- Проверяем входное значение
    IF p_limit IS NULL OR p_limit = 0 OR p_limit > 1000 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Limit must be between 1 and 1000';
    END IF;

    -- 1. Цикл WHILE: сумма всех чисел от 1 до p_limit
    SET v_counter = 1;
    WHILE v_counter <= p_limit DO
        SET v_while_sum = v_while_sum + v_counter;
        SET v_counter = v_counter + 1;
    END WHILE;

    -- 2. Цикл REPEAT: выполняется до тех пор, пока условие в UNTIL не станет истинным
    SET v_counter = 1;
    REPEAT
        SET v_repeat_sum = v_repeat_sum + v_counter;
        SET v_counter = v_counter + 1;
    UNTIL v_counter > p_limit
    END REPEAT;

    -- 3. Цикл LOOP: сумма только чётных чисел
    SET v_loop_counter = 1;
    even_loop: LOOP
        IF v_loop_counter > p_limit THEN
            LEAVE even_loop;
        END IF;

        -- Пропускаем нечётные числа
        IF MOD(v_loop_counter, 2) <> 0 THEN
            SET v_loop_counter = v_loop_counter + 1;
            ITERATE even_loop;
        END IF;

        SET v_even_sum = v_even_sum + v_loop_counter;
        SET v_loop_counter = v_loop_counter + 1;
    END LOOP;

    -- Возвращаем результат
    SELECT
        p_limit AS input_limit,
        v_while_sum AS while_sum,
        v_repeat_sum AS repeat_sum,
        v_even_sum AS sum_of_even_numbers;
END$$

DELIMITER ;

-- ============================================================================
-- Процедура: sp_get_service_details
-- Назначение: возвращает название, длительность и цену услуги по ID;
--             при отсутствии записи выбрасывает ошибку (обработка NOT FOUND).
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_get_service_details;

DELIMITER $$

CREATE PROCEDURE sp_get_service_details(
    IN p_service_id INT UNSIGNED
)
BEGIN
    DECLARE v_service_name VARCHAR(150);
    DECLARE v_duration SMALLINT UNSIGNED;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;

    -- Запрашиваем данные услуги
    SELECT
        name,
        duration_minutes,
        price
    INTO
        v_service_name,
        v_duration,
        v_price
    FROM services
    WHERE service_id = p_service_id;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Service not found';
    END IF;

    -- Возвращаем детали услуги
    SELECT
        p_service_id AS service_id,
        v_service_name AS service_name,
        v_duration AS duration_minutes,
        v_price AS price;
END$$

DELIMITER ;

-- ============================================================================
-- Процедура: sp_demo_error_handler
-- Назначение: проверяет, что значение не NULL и не меньше 0; записывает текст
--             ошибки в пользовательскую переменную @last_demo_error и пробрасывает
--             исключение дальше (RESIGNAL). Пример вызова: CALL sp_demo_error_handler(-100);
-- ============================================================================
DROP PROCEDURE IF EXISTS sp_demo_error_handler;

DELIMITER $$

CREATE PROCEDURE sp_demo_error_handler(
    IN p_value INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @last_demo_error =
            'An SQL exception occurred';
        RESIGNAL;
    END;

    SET @last_demo_error = NULL;

    -- Проверяем корректность входного значения
    IF p_value IS NULL OR p_value < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Value must be zero or greater';
    END IF;

    SELECT p_value AS validated_value;
END$$

DELIMITER ;

-- ============================================================================
-- Финал: сводка объектов в базе (раскомментируйте при ручном запуске)
-- ============================================================================
/*
SELECT
    (SELECT COUNT(*)
     FROM information_schema.TABLES
     WHERE TABLE_SCHEMA = 'medical_center_db'
       AND TABLE_TYPE = 'BASE TABLE') AS tables_count,
    (SELECT COUNT(*)
     FROM information_schema.VIEWS
     WHERE TABLE_SCHEMA = 'medical_center_db') AS views_count,
    (SELECT COUNT(*)
     FROM information_schema.ROUTINES
     WHERE ROUTINE_SCHEMA = 'medical_center_db'
       AND ROUTINE_TYPE = 'PROCEDURE') AS procedures_count,
    (SELECT COUNT(*)
     FROM information_schema.ROUTINES
     WHERE ROUTINE_SCHEMA = 'medical_center_db'
       AND ROUTINE_TYPE = 'FUNCTION') AS functions_count,
    (SELECT COUNT(*)
     FROM information_schema.TRIGGERS
     WHERE TRIGGER_SCHEMA = 'medical_center_db') AS triggers_count;
*/