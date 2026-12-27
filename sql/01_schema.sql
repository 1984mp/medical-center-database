-- ============================================================================
-- File: 01_schema.sql
-- Type: required | single-use
-- ============================================================================

USE medical_center_db;

-- Обозначения связей в комментариях схемы:
--   (1) -> (N) : родительская таблица (1) отдаёт PK в дочернюю (N)
--   (N) <- (1) : дочерняя (N) ссылается на родительскую (1) через FK
--   (M) <-> (N): связь многие-ко-многим через связующую таблицу

-- ============================================================================
-- 1. PATIENTS (Пациенты)
-- Связь: patients (1) -> appointments (N)
-- ============================================================================
CREATE TABLE patients (
    patient_id INT UNSIGNED AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100) NULL,      -- Отчество может отсутствовать
    date_of_birth DATE NOT NULL,        -- Только дата
    phone VARCHAR(20) NOT NULL,         -- Строка, т.к. могут быть '+', скобки и пробелы
    email VARCHAR(254) NULL,            -- 254 символа точный стандарт RFC для email
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (patient_id)
) ENGINE=InnoDB;

-- ============================================================================
-- 2. DOCTORS (Врачи)
-- Связи:
--   doctors (1) -> appointments (N)
--   doctors (M) <-> specialties (N) через doctor_specialties
--   doctors (M) <-> services (N) через doctor_services
-- ============================================================================
CREATE TABLE doctors (
    doctor_id INT UNSIGNED AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100) NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(254) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,    -- Мягкое отключение (в отпуске) без удаления
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (doctor_id)
) ENGINE=InnoDB;

-- ============================================================================
-- 3. ROOMS (Кабинеты)
-- Связь: rooms (1) -> appointments (N)
-- ============================================================================
CREATE TABLE rooms (
    room_id INT UNSIGNED AUTO_INCREMENT,
    room_number VARCHAR(20) NOT NULL,   -- Номера бывают с буквами и дефисами ('104-А')
    description VARCHAR(255) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (room_id),
    UNIQUE (room_number)                -- Запрет на создание двух кабинетов с одинаковым номером
) ENGINE=InnoDB;

-- ============================================================================
-- 4. SPECIALTIES (Специальности врачей)
-- Связи:
--   specialties (1) -> appointments (N)
--   specialties (M) <-> doctors (N) через doctor_specialties
-- ============================================================================
CREATE TABLE specialties (
    specialty_id INT UNSIGNED AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(500) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (specialty_id),
    UNIQUE (name)                       -- Запрет на дубли названий
) ENGINE=InnoDB;

-- ============================================================================
-- 5. SERVICES (Услуги клиники)
-- Связи:
--   services (1) -> appointments (N)
--   services (M) <-> doctors (N) через doctor_services
-- ============================================================================
CREATE TABLE services (
    service_id INT UNSIGNED AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL,
    description VARCHAR(500) NULL,
    duration_minutes SMALLINT UNSIGNED NOT NULL,    -- 2 байта (0..65535 мин)
    price DECIMAL(10,2) NOT NULL,                   -- Точный десятичный тип вместо FLOAT
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (service_id),
    UNIQUE (name),
    CONSTRAINT chk_services_duration
        CHECK (duration_minutes > 0),   -- Услуга не может длиться 0 или отрицательное число минут
    CONSTRAINT chk_services_price
        CHECK (price >= 0)              -- Цена не может быть отрицательной (0 разрешён для бесплатных услуг)
) ENGINE=InnoDB;

-- ============================================================================
-- 6. APPOINTMENT STATUSES (Статусы приёмов)
-- Связь: appointment_statuses (1) -> appointments (N)
-- ============================================================================
CREATE TABLE appointment_statuses (
    status_id TINYINT UNSIGNED AUTO_INCREMENT, -- 1 байт (0..255)
    name VARCHAR(30) NOT NULL,
    description VARCHAR(255) NULL,
    PRIMARY KEY (status_id),
    UNIQUE (name)
) ENGINE=InnoDB;

-- ============================================================================
-- 7. DOCTOR SPECIALTIES (Связующая таблица M:N)
-- Связь: doctors (M) <-> specialties (N)
-- Направление ключей: doctors -> doctor_specialties <- specialties
-- ============================================================================
CREATE TABLE doctor_specialties (
    doctor_id INT UNSIGNED NOT NULL,
    specialty_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (doctor_id, specialty_id) -- Нельзя записать одного и того же врача на одну специальность дважды
) ENGINE=InnoDB;

-- ============================================================================
-- 8. DOCTOR SERVICES (Связующая таблица M:N)
-- Связь: doctors (M) <-> services (N)
-- Направление ключей: doctors -> doctor_services <- services
-- ============================================================================
CREATE TABLE doctor_services (
    doctor_id INT UNSIGNED NOT NULL,
    service_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (doctor_id, service_id)
) ENGINE=InnoDB;

-- ============================================================================
-- 9. APPOINTMENTS (Записи на приём)
-- Связи (все 6 справочников отдают ключи сюда):
--   appointments (N) <- patients (1)
--   appointments (N) <- doctors (1)
--   appointments (N) <- specialties (1)
--   appointments (N) <- services (1)
--   appointments (N) <- rooms (1)
--   appointments (N) <- appointment_statuses (1)
-- ============================================================================
CREATE TABLE appointments (
    appointment_id INT UNSIGNED AUTO_INCREMENT,
    patient_id INT UNSIGNED NOT NULL,           -- <- patients.patient_id
    doctor_id INT UNSIGNED NOT NULL,            -- <- doctors.doctor_id
    specialty_id INT UNSIGNED NOT NULL,         -- <- specialties.specialty_id
    service_id INT UNSIGNED NOT NULL,           -- <- services.service_id
    room_id INT UNSIGNED NOT NULL,              -- <- rooms.room_id
    status_id TINYINT UNSIGNED NOT NULL,        -- <- appointment_statuses.status_id
    start_at DATETIME NOT NULL,
    end_at DATETIME NOT NULL,
    price_at_booking DECIMAL(10,2) NOT NULL,    -- Фиксация цены в момент записи
    notes VARCHAR(500) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,            -- Обновляется сама при любом изменении строки
    PRIMARY KEY (appointment_id),
    CONSTRAINT chk_appointments_time
        CHECK (end_at > start_at),              -- Защита от опечаток
    CONSTRAINT chk_appointments_price
        CHECK (price_at_booking >= 0)           -- Запретит записать отрицательную цену
) ENGINE=InnoDB;

-- ============================================================================
-- 10. APPOINTMENT STATUS HISTORY (История смены статусов записей)
-- Связи: appointments (1) -> appointment_status_history (N),
--        appointment_statuses (1) -> appointment_status_history (N)
-- ============================================================================
CREATE TABLE IF NOT EXISTS appointment_status_history (
    history_id BIGINT UNSIGNED AUTO_INCREMENT,
    appointment_id INT UNSIGNED NOT NULL,
    old_status_id TINYINT UNSIGNED NULL,
    new_status_id TINYINT UNSIGNED NOT NULL,
    changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (history_id)
) ENGINE=InnoDB;