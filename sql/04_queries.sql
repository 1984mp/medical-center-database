-- ============================================================================
-- File: 04_queries.sql
-- Type: optional | read-only examples
-- ============================================================================

USE medical_center_db;

-- 1. Все пациенты, врачи, услуги, специальности
SELECT * FROM patients;
SELECT * FROM doctors;
SELECT * FROM services;
SELECT * FROM specialties;

-- 2. Выбираем только необходимые столбцы
SELECT
    patient_id,
    first_name,
    last_name,
    phone
FROM patients;

-- 3. Сортируем пациентов по фамилии
SELECT
    patient_id,
    first_name,
    last_name
FROM patients
ORDER BY last_name ASC;

-- 4. Пациенты с определённой фамилией
SELECT *
FROM patients
WHERE last_name = 'Мельник';

-- 5. Пациенты без электронной почты
SELECT
    patient_id,
    first_name,
    last_name
FROM patients
WHERE email IS NULL;

-- 6. Услуги дороже 700 грн
SELECT
    name,
    duration_minutes,
    price
FROM services
WHERE price > 700
ORDER BY price DESC;

-- 7. Только активные врачи
SELECT *
FROM doctors
WHERE is_active = TRUE;

-- 8. Врачи и их специальности
SELECT
    doctors.first_name,
    doctors.last_name,
    specialties.name AS specialty
FROM doctors
INNER JOIN doctor_specialties -- связующая/промежуточная таблица
    ON doctors.doctor_id = doctor_specialties.doctor_id
INNER JOIN specialties
    ON doctor_specialties.specialty_id = specialties.specialty_id
ORDER BY doctors.last_name;

-- 8b. Врачи и их специальности (с псевдонимами AS)
SELECT
    d.first_name,
    d.last_name,
    s.name AS specialty
FROM doctors AS d
INNER JOIN doctor_specialties AS ds
    ON d.doctor_id = ds.doctor_id
INNER JOIN specialties AS s
    ON ds.specialty_id = s.specialty_id
ORDER BY d.last_name;

-- 9. Врачи и предоставляемые ими услуги
SELECT
    d.first_name,
    d.last_name,
    s.name AS service,
    s.duration_minutes,
    s.price
FROM doctors AS d
INNER JOIN doctor_services AS ds
    ON d.doctor_id = ds.doctor_id
INNER JOIN services AS s
    ON ds.service_id = s.service_id
ORDER BY d.last_name, s.name;

-- 10. Полная информация о записях на приём
SELECT
    a.appointment_id,
    CONCAT_WS(' ', p.first_name, p.last_name) AS patient,
    CONCAT_WS(' ', d.first_name, d.last_name) AS doctor,
    sp.name AS specialty,
    s.name AS service,
    r.room_number,
    st.name AS appointment_status,
    a.start_at,
    a.end_at,
    a.price_at_booking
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
    ON a.status_id = st.status_id
ORDER BY a.start_at;

-- 11. Количество записей у каждого врача
SELECT
    d.doctor_id,
    d.first_name,
    d.last_name,
    COUNT(a.appointment_id) AS total_appointments
FROM doctors AS d
LEFT JOIN appointments AS a
    ON d.doctor_id = a.doctor_id
GROUP BY
    d.doctor_id,
    d.first_name,
    d.last_name
ORDER BY total_appointments DESC;

-- 12. Врачи с количеством записей больше одной
SELECT
    d.first_name,
    d.last_name,
    COUNT(a.appointment_id) AS total_appointments
FROM doctors AS d
INNER JOIN appointments AS a
    ON d.doctor_id = a.doctor_id
GROUP BY
    d.doctor_id,
    d.first_name,
    d.last_name
HAVING COUNT(a.appointment_id) > 1;

-- 13. Поиск повторяющихся номеров телефонов
SELECT
    phone,
    COUNT(*) AS patients_count,
    GROUP_CONCAT(
        CONCAT_WS(' ', first_name, last_name)
        ORDER BY last_name
        SEPARATOR ', '
    ) AS patients
FROM patients
GROUP BY phone
HAVING COUNT(*) > 1;

-- 14. Врачи со специальностью Cardiology
SELECT
    d.doctor_id,
    d.first_name,
    d.last_name,
    s.name AS specialty
FROM doctors AS d
INNER JOIN doctor_specialties AS ds
    ON d.doctor_id = ds.doctor_id
INNER JOIN specialties AS s
    ON ds.specialty_id = s.specialty_id
WHERE s.name = 'Cardiology';

-- 15. Услуги дешевле 700 грн
SELECT *
FROM services
WHERE price < 700;

-- 16. Посчитать количество пациентов в базе
SELECT COUNT(*)
FROM patients;

-- 17. Найти все записи со статусом Completed
SELECT
    a.appointment_id,
    a.patient_id,
    a.doctor_id,
    a.start_at,
    a.end_at,
    a.price_at_booking,
    st.name AS status_name
FROM appointments AS a
INNER JOIN appointment_statuses AS st
    ON a.status_id = st.status_id
WHERE st.name = 'Completed'
ORDER BY a.start_at;

-- 18. Найти врачей, у которых ровно одна запись на приём
SELECT
    d.doctor_id,
    d.first_name,
    d.last_name,
    COUNT(a.appointment_id) AS total_appointments
FROM doctors AS d
INNER JOIN appointments AS a
    ON d.doctor_id = a.doctor_id
GROUP BY
    d.doctor_id,
    d.first_name,
    d.last_name
HAVING COUNT(a.appointment_id) = 1;

-- 19 CTE: врачи с суммой записей выше средней
WITH doctor_booking_totals AS (
    SELECT
        d.doctor_id,
        CONCAT_WS(' ', d.first_name, d.last_name) AS doctor_name,
        COALESCE(SUM(a.price_at_booking), 0) AS total_booked_amount
    FROM doctors AS d
    LEFT JOIN appointments AS a
        ON d.doctor_id = a.doctor_id
    GROUP BY
        d.doctor_id,
        d.first_name,
        d.last_name
)
SELECT
    doctor_id,
    doctor_name,
    total_booked_amount
FROM doctor_booking_totals
WHERE total_booked_amount > (
    SELECT AVG(total_booked_amount)
    FROM doctor_booking_totals
);

-- 20 CTE: активные врачи с хотя бы одной записью на приём
WITH active_doctors AS (
    SELECT
        doctor_id,
        first_name,
        last_name
    FROM doctors
    WHERE is_active = TRUE
),
doctor_counts AS (
    SELECT
        ad.doctor_id,
        ad.first_name,
        ad.last_name,
        COUNT(a.appointment_id) AS appt_count
    FROM active_doctors AS ad
    LEFT JOIN appointments AS a
        ON ad.doctor_id = a.doctor_id
    GROUP BY
        ad.doctor_id,
        ad.first_name,
        ad.last_name
)
SELECT *
FROM doctor_counts
WHERE appt_count > 0;