-- ============================================================================
-- File: 05_subqueries.sql
-- Type: optional | read-only examples
-- ============================================================================

USE medical_center_db;

-- ============================================================================
-- 1. SCALAR SUBQUERY
-- Услуги с ценой выше средней по прайсу
-- ============================================================================
SELECT
    service_id,
    name,
    price
FROM services
WHERE price > (
    SELECT AVG(price)
    FROM services
)
ORDER BY price DESC;

-- ============================================================================
-- 2. MULTI-ROW SUBQUERY
-- Врачи, оказывающие услуги дороже средней цены
-- ============================================================================
SELECT
    d.doctor_id,
    d.first_name,
    d.last_name
FROM doctors AS d
WHERE d.doctor_id IN (
    SELECT ds.doctor_id
    FROM doctor_services AS ds
    WHERE ds.service_id IN (
        SELECT s.service_id
        FROM services AS s
        WHERE s.price > (
            SELECT AVG(price)
            FROM services
        )
    )
)
ORDER BY d.last_name;

-- ============================================================================
-- 3. EXISTS
-- Врачи, у которых есть хотя бы одна запись на приём
-- ============================================================================
SELECT
    d.doctor_id,
    d.first_name,
    d.last_name
FROM doctors AS d
WHERE EXISTS (
    SELECT 1
    FROM appointments AS a
    WHERE a.doctor_id = d.doctor_id
);

-- ============================================================================
-- 4. NOT EXISTS
-- Пациенты без записей на приём
-- ============================================================================
SELECT
    p.patient_id,
    p.first_name,
    p.last_name
FROM patients AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM appointments AS a
    WHERE a.patient_id = p.patient_id
);

-- ============================================================================
-- 5. CORRELATED SCALAR SUBQUERY
-- Количество записей для каждого врача (подзапрос ссылается на внешний d.doctor_id)
-- ============================================================================
SELECT
    d.doctor_id,
    CONCAT_WS(' ', d.first_name, d.last_name) AS doctor_name,
    (
        SELECT COUNT(*)
        FROM appointments AS a
        WHERE a.doctor_id = d.doctor_id
    ) AS appointment_count
FROM doctors AS d
ORDER BY appointment_count DESC;

-- ============================================================================
-- 6. DERIVED TABLE
-- Врачи с двумя и более записями (агрегация в подзапросе в блоке FROM)
-- ============================================================================
SELECT
    d.doctor_id,
    CONCAT_WS(' ', d.first_name, d.last_name) AS doctor_name,
    appointment_stats.appointment_count
FROM doctors AS d
INNER JOIN (
    SELECT
        doctor_id,
        COUNT(*) AS appointment_count
    FROM appointments
    GROUP BY doctor_id
) AS appointment_stats
    ON d.doctor_id = appointment_stats.doctor_id
WHERE appointment_stats.appointment_count >= 2
ORDER BY appointment_stats.appointment_count DESC;