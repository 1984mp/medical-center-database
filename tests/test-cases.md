# Test Cases

## Prerequisites

To run **TC-01 through TC-12**, execute the database creation, schema, constraints, and seed scripts (`00`–`03`) on `medical_center_db`.

- Load the seed dataset once without extra modifications so fixed IDs and sample counts match the expected results.
- If you also run `TC-02` expecting views, procedures, or triggers, execute the remaining project scripts before running the check.

---

# Part I — Database Structure Tests

## TC-01: Storage Engine Verification

**Objective:** Ensure all database tables use InnoDB.

```sql
SELECT
    TABLE_NAME,
    ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'medical_center_db'
  AND TABLE_TYPE = 'BASE TABLE'
  AND ENGINE <> 'InnoDB';
```

**Expected result:** No rows.

## TC-02: Verify Database Objects

**Objective:** Check the counts of objects created.

```sql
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
```

**Expected result:**

| Object | Expected count |
|---|---:|
| Tables | 10 |
| Views | 0-3 |
| Stored Procedures | 0-7 |
| Functions | 0-3 |
| Triggers | 0-2 |

**Expected outcome:** Tables count is 10, and the remaining counts match the scripts already applied to database.

---

# Part II — Data Integrity Tests

The following tests require the original seed dataset.

## TC-03: Primary Key Uniqueness

**Objective:** Verify that junction tables prevent duplicate relationships.

```sql
INSERT INTO doctor_specialties (
    doctor_id,
    specialty_id
)
VALUES (1, 1);
```

**Expected outcome:** Rejected because the composite primary key already contains `(1, 1)`.

## TC-04: Unique Constraint

**Objective:** Prevent duplicate reference data.

Duplicate specialty:

```sql
INSERT INTO specialties (name)
VALUES ('Cardiology');
```

Duplicate service:

```sql
INSERT INTO services (
    name,
    duration_minutes,
    price
)
VALUES (
    'ECG',
    15,
    450.00
);
```

**Expected outcome:** Both statements are rejected by their respective UNIQUE constraints.

## TC-05: Foreign Key Integrity

**Objective:** Prevent references to nonexistent records.

```sql
INSERT INTO doctor_specialties (
    doctor_id,
    specialty_id
)
VALUES (999999, 1);
```

**Expected outcome:** Rejected because the referenced doctor does not exist.

## TC-06: Composite Foreign Key — Doctor Specialty

**Objective:** Ensure that an appointment cannot reference a specialty that is not associated with the selected doctor.

Doctor 2 is associated with specialty 3, not specialty 1.

```sql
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
    1, 2, 1, 4, 3, 1,
    '2099-01-15 10:00:00',
    '2099-01-15 10:30:00',
    750.00
);
```

**Expected outcome:** Rejected by `fk_appointments_doctor_specialty`.

## TC-07: Composite Foreign Key — Doctor Service

**Objective:** Ensure that an appointment cannot reference a service that the selected doctor does not provide.

Doctor 1 is associated with service 1, not service 4.

```sql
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
    1, 1, 1, 4, 1, 1,
    '2099-01-15 10:00:00',
    '2099-01-15 10:30:00',
    750.00
);
```

**Expected outcome:** Rejected by `fk_appointments_doctor_service`.

## TC-08: CHECK Constraint Enforcement

**Objective:** Prevent invalid numerical and temporal values.

### Test A — Invalid service duration

```sql
INSERT INTO services (
    name,
    duration_minutes,
    price
)
VALUES (
    'Invalid duration test',
    0,
    100.00
);
```

Expected: Rejected by `chk_services_duration`.

### Test B — Negative service price

```sql
INSERT INTO services (
    name,
    duration_minutes,
    price
)
VALUES (
    'Invalid price test',
    15,
    -100.00
);
```

Expected: Rejected by `chk_services_price`.

### Test C — Invalid appointment time

```sql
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
    '2099-01-15 09:30:00',
    800.00
);
```

Expected: Rejected by `chk_appointments_time`.

### Test D — Negative appointment price

```sql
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
    -100.00
);
```

Expected: Rejected by `chk_appointments_price`.

## TC-9: NOT NULL Enforcement

**Objective:** Prevent records from being created without required values.

```sql
INSERT INTO services (
    name,
    duration_minutes,
    price
)
VALUES (
    NULL,
    15,
    100.00
);
```

**Expected outcome:** Rejected because `services.name` is NOT NULL.

## TC-10: Referential Integrity — DELETE RESTRICT

**Objective:** Prevent deletion of a patient referenced by existing appointments.

```sql
DELETE FROM patients
WHERE patient_id = 1;
```

**Expected outcome:** Rejected because the patient is referenced by appointments.

## TC-11: Referential Integrity — DELETE CASCADE

**Objective:** Verify that deleting a doctor removes associated junction records.

```sql
START TRANSACTION;

INSERT INTO doctors (
    first_name,
    last_name,
    phone
)
VALUES (
    'Cascade',
    'Test',
    '+380000009999'
);

SET @test_doctor_id = LAST_INSERT_ID();


INSERT INTO doctor_specialties (
    doctor_id,
    specialty_id
)
VALUES (
    @test_doctor_id,
    1
);


INSERT INTO doctor_services (
    doctor_id,
    service_id
)
VALUES (
    @test_doctor_id,
    1
);


DELETE FROM doctors
WHERE doctor_id = @test_doctor_id;


SELECT
    (SELECT COUNT(*)
     FROM doctor_specialties
     WHERE doctor_id = @test_doctor_id) AS specialty_links,

    (SELECT COUNT(*)
     FROM doctor_services
     WHERE doctor_id = @test_doctor_id) AS service_links;


ROLLBACK;
```

**Expected result:**

| specialty_links | service_links |
|---:|---:|
| 0 | 0 |

Both junction records should be removed automatically through `ON DELETE CASCADE`.

## TC-12: Referential Integrity — UPDATE CASCADE

**Objective:** Verify that updating a referenced patient identifier propagates to related appointments.

Run this test in a transaction.

```sql
START TRANSACTION;

SET @old_patient_id = 1;

SELECT COALESCE(MAX(patient_id), 0) + 1
INTO @new_patient_id
FROM patients;

SELECT COUNT(*)
INTO @before_count
FROM appointments
WHERE patient_id = @old_patient_id;


UPDATE patients
SET patient_id = @new_patient_id
WHERE patient_id = @old_patient_id;


SELECT
    @before_count AS expected_references,
    (
        SELECT COUNT(*)
        FROM appointments
        WHERE patient_id = @new_patient_id
    ) AS actual_references;


ROLLBACK;
```

**Expected outcome:** The number of appointment references after the update matches the number before the update.

| expected_references | actual_references |
|---:|---:|
| 2 | 2 |

`ON UPDATE CASCADE` propagates the changed patient identifier to related appointment records.