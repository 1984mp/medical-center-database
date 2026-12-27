# Medical Center Database

**Medical Center Database** is an relational database project designed to model the core data management operations of a small, single-branch medical center.

The database supports patient records, doctors, medical specialties, services, rooms, appointments, and appointment status tracking.

The project demonstrates relational database design and practical SQL development: normalization, table relationships, constraints, indexes, views, stored procedures, and triggers.

## ER Diagram

![Entity-Relationship Diagram](docs/er-diagram.png)

## Database Structure

The database contains 10 tables.

| Table | Category | Description |
|---|---|---|
| `patients` | Core | Patient information |
| `doctors` | Core | Doctor information |
| `rooms` | Core | Medical rooms |
| `appointments` | Core | Patient appointment records |
| `specialties` | Reference | Medical specialties |
| `services` | Reference | Medical services and their prices |
| `appointment_statuses` | Reference | Appointment status dictionary |
| `doctor_specialties` | Junction | Many-to-many relationship between doctors and specialties |
| `doctor_services` | Junction | Many-to-many relationship between doctors and services |
| `appointment_status_history` | Audit | Records initial appointment statuses and subsequent status changes |

## Project Structure

```text
medical-center-database/
├── LICENSE
├── README.md
├── docs/
│   └── er-diagram.png
│
├── sql/
│   ├── 00_create_database.sql
│   ├── 01_schema.sql
│   ├── 02_constraints.sql
│   ├── 03_seed_data.sql
│   ├── 04_queries.sql
│   ├── 05_subqueries.sql
│   ├── 06_indexes.sql
│   ├── 07_views.sql
│   ├── 08_procedures.sql
│   ├── 09_triggers.sql
│   ├── 10_transactions.sql
│   ├── 11_functions.sql
│   ├── 12_programming_fundamentals.sql
│   └── XX_cleanup_seed_data.sql
│
└── tests/
    └── test-cases.md
```

## Installation and Setup

### Requirements

- MySQL 8.4.3+ or compatible MySQL version.

### Setup

1. Clone or download this repository.
2. Connect to your MySQL server.
3. Execute the SQL files in the following order:

| Order | File | Deployment | Purpose |
|---:|---|---|---|
| 1 | `00_create_database.sql` | `required` | Creates the database |
| 2 | `01_schema.sql` | `required` | Creates the tables |
| 3 | `02_constraints.sql` | `required` | Adds foreign keys and relationships |
| 4 | `03_seed_data.sql` | `optional` | Inserts seed data |
| 5 | `04_queries.sql` | `optional` | Provides example SELECT queries |
| 6 | `05_subqueries.sql` | `optional` | Provides subquery examples |
| 7 | `06_indexes.sql` | `optional` | Creates additional indexes |
| 8 | `07_views.sql` | `optional` | Creates database views |
| 9 | `08_procedures.sql` | `optional` | Creates stored procedures |
| 10 | `09_triggers.sql` | `optional` | Creates the status history table and triggers |
| 11 | `10_transactions.sql` | `optional` | Demonstrates transaction control |
| 12 | `11_functions.sql` | `optional` | Creates or updates user-defined functions. |
| 13 | `12_programming_fundamentals.sql` | `optional` | Demo procedures |
| 14 | `XX_cleanup_seed_data.sql` | `optional` | Cleans seed data |

- Run `00`–`02` first to create the database structure.  
- Run `03_seed_data.sql` if you want to populate the database with sample data. The seed data is fictional.  
- The remaining optional scripts can be executed when needed, following the order in the table.  
- Run `XX_cleanup_seed_data.sql` only when you want to remove the sample data.  

Test scenarios: [tests/test-cases.md](tests/test-cases.md)

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.