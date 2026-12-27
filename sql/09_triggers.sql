-- ============================================================================
-- File: 09_triggers.sql
-- Type: optional | repeatable
-- ============================================================================

USE medical_center_db;

-- Создаёт триггеры аудита смены статусов приёмов в таблице
-- appointment_status_history при вставке и обновлении записи.
-- Типовой жизненный цикл статуса: Scheduled -> Confirmed -> Completed.

-- ============================================================================
-- 1. TRIGGER AFTER INSERT
-- Фиксирует начальный статус при создании новой записи на приём (old_status_id = NULL)
-- ============================================================================
DROP TRIGGER IF EXISTS trg_appointments_after_insert;

DELIMITER $$

CREATE TRIGGER trg_appointments_after_insert
AFTER INSERT ON appointments
FOR EACH ROW
BEGIN
    INSERT INTO appointment_status_history (
        appointment_id,
        old_status_id,
        new_status_id
    )
    VALUES (
        NEW.appointment_id,
        NULL,
        NEW.status_id
    );
END$$

DELIMITER ;

-- ============================================================================
-- 2. TRIGGER AFTER UPDATE
-- Записывает изменение статуса только если status_id действительно изменился
-- ============================================================================
DROP TRIGGER IF EXISTS trg_appointments_after_update;

DELIMITER $$

CREATE TRIGGER trg_appointments_after_update
AFTER UPDATE ON appointments
FOR EACH ROW
BEGIN
    IF OLD.status_id <> NEW.status_id THEN
        INSERT INTO appointment_status_history (
            appointment_id,
            old_status_id,
            new_status_id
        )
        VALUES (
            NEW.appointment_id,
            OLD.status_id,
            NEW.status_id
        );
    END IF;
END$$

DELIMITER ;

-- ============================================================================
-- Проверка триггеров (раскомментируйте при ручном запуске)
-- ============================================================================
/*
-- Созданные триггеры
SHOW TRIGGERS FROM medical_center_db;

-- Список триггеров из information_schema
SELECT
    TRIGGER_NAME,
    EVENT_MANIPULATION,
    EVENT_OBJECT_TABLE,
    ACTION_TIMING
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'medical_center_db';

-- Проверка UPDATE-триггера
UPDATE appointments
SET status_id = 3
WHERE appointment_id = 1;

-- Проверка, что UPDATE-триггер сработал
SELECT
    h.history_id,
    h.appointment_id,
    old_st.name AS old_status,
    new_st.name AS new_status,
    h.changed_at
FROM appointment_status_history AS h
LEFT JOIN appointment_statuses AS old_st
    ON h.old_status_id = old_st.status_id
INNER JOIN appointment_statuses AS new_st
    ON h.new_status_id = new_st.status_id
WHERE h.appointment_id = 1
ORDER BY h.history_id;

-- Проверка INSERT-триггера
INSERT INTO appointments
    (patient_id, doctor_id, specialty_id, service_id,
    room_id, status_id, start_at, end_at,
    price_at_booking)
VALUES
    (2, 1, 1, 1, 1, 1, '2026-12-25 09:00:00', '2026-12-25 09:30:00', 800.00);

-- Проверка, что INSERT-триггер сработал
SELECT *
FROM appointment_status_history
ORDER BY history_id DESC;
*/