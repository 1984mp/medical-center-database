-- ============================================================================
-- File: 10_transactions.sql
-- Type: optional | repeatable
-- ============================================================================

USE medical_center_db;

-- ============================================================================
-- Проверка autocommit, уровня изоляции и настройки сессии (по необходимости)
-- ============================================================================
/*
SELECT
    @@autocommit AS autocommit_mode,
    @@transaction_isolation AS isolation_level;

-- Уровень изоляции только для следующей транзакции:
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT * FROM appointments;
COMMIT;

-- Уровень изоляции для текущей сессии:
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
*/

-- ============================================================================
-- Сценарий 1: START TRANSACTION и полный откат (ROLLBACK)
-- ============================================================================
START TRANSACTION;

-- Создаём тестовую запись
INSERT INTO appointments (
    patient_id,
    doctor_id,
    specialty_id,
    service_id,
    room_id,
    status_id,
    start_at,
    end_at,
    price_at_booking
)
VALUES (
    1, 1, 1, 1, 1, 1,
    '2099-01-15 10:00:00',
    '2099-01-15 10:30:00',
    800.00
);

-- Сохраняем ID созданной записи
SET @test_appointment_id = LAST_INSERT_ID();

-- Проверяем первоначальную историю
SELECT *
FROM appointment_status_history
WHERE appointment_id = @test_appointment_id;

-- Меняем статус на Confirmed (2)
UPDATE appointments
SET status_id = 2
WHERE appointment_id = @test_appointment_id;

-- Проверяем историю изменений
SELECT *
FROM appointment_status_history
WHERE appointment_id = @test_appointment_id
ORDER BY history_id;

-- Откатываем всю транзакцию
ROLLBACK;

-- Проверяем результат отката
SELECT *
FROM appointments
WHERE appointment_id = @test_appointment_id;

SELECT *
FROM appointment_status_history
WHERE appointment_id = @test_appointment_id;

-- ============================================================================
-- Сценарий 2: SAVEPOINT и частичный откат (ROLLBACK TO SAVEPOINT)
-- ============================================================================
START TRANSACTION;

INSERT INTO appointments (
    patient_id,
    doctor_id,
    specialty_id,
    service_id,
    room_id,
    status_id,
    start_at,
    end_at,
    price_at_booking
)
VALUES (
    1, 1, 1, 1, 1, 1,
    '2099-01-16 10:00:00',
    '2099-01-16 10:30:00',
    800.00
);

SET @test_appointment_id = LAST_INSERT_ID();

-- Создаём точку сохранения
SAVEPOINT after_insert;

-- Изменяем статус
UPDATE appointments
SET status_id = 2
WHERE appointment_id = @test_appointment_id;

-- Откатываем только UPDATE
ROLLBACK TO SAVEPOINT after_insert;

-- Проверяем текущий статус и историю
SELECT
    appointment_id,
    status_id
FROM appointments
WHERE appointment_id = @test_appointment_id;

SELECT *
FROM appointment_status_history
WHERE appointment_id = @test_appointment_id
ORDER BY history_id;

-- Откатываем всю транзакцию
ROLLBACK;

-- ============================================================================
-- Сценарий 3: COMMIT и очистка тестовых данных
-- ============================================================================
SET @test_specialty_name = CONCAT('Transaction demo ', UUID());

START TRANSACTION;

INSERT INTO specialties (
    name,
    description
)
VALUES (
    @test_specialty_name,
    'Temporary transaction test'
);

SET @test_specialty_id = LAST_INSERT_ID();

-- Подтверждаем транзакцию
COMMIT;

-- Проверяем, что запись сохранилась после COMMIT
SELECT *
FROM specialties
WHERE specialty_id = @test_specialty_id;

-- Удаляем тестовую запись после COMMIT
DELETE FROM specialties
WHERE specialty_id = @test_specialty_id;