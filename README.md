# Hospital appointment scheduling in SQL Server

In the April example, Cardiology has five active bookings for four patients. One patient booked twice. The report therefore counts bookings and distinct patient IDs separately.

This SQL Server reconstruction uses fictional records. It also shows how to reuse a cancelled slot while retaining the original booking.

[Schema](01_schema.sql) · [Scheduling view](03_views.sql) · [Booking procedure](05_book_appointment.sql) · [Test cases](tests/constraints.sql)

## Scope and contribution

I helped design the patient, doctor, department and appointment relationships in a university team project. We used joins, subqueries and views to answer scheduling questions. This repository reconstructs the project. Its sample records, cancellation history, fixed slots, booking procedure and automated checks are portfolio additions. No real patient records are included.

## Data model

```mermaid
erDiagram
    Department ||--o{ Doctor : includes
    Doctor ||--o{ Appointment : handles
    Patient ||--o{ Appointment : books
    Department {
        int DepartmentID PK
        nvarchar DepartmentName UK
    }
    Doctor {
        int DoctorID PK
        int DepartmentID FK
        nvarchar GivenName
        nvarchar FamilyName
    }
    Patient {
        int PatientID PK
        nvarchar GivenName
        nvarchar FamilyName
    }
    Appointment {
        int AppointmentID PK
        int PatientID FK
        int DoctorID FK
        datetime2 StartsAt
        datetime2 CancelledAt "nullable"
    }
```

The design keeps names with the people they describe, one department per doctor and one booking per appointment. These dependencies avoid repeating department names or patient details in the booking table. Each relationship is mandatory on the child side. A patient may have no appointments.

An active row has a null `CancelledAt`. Two filtered unique indexes protect **(DoctorID, StartsAt)** and **(PatientID, StartsAt)** for active rows only. A 15-minute grid and fixed 15-minute appointments make different slot starts disjoint. A cancellation must be at or before the scheduled start. The model assumes a single local clock.

## Set up a fresh database

Use an empty, disposable database on SQL Server 2022 and SQL Server Management Studio. Connect, create a database named `HospitalPortfolio`, and select it for each query window. Execute the following files individually, in order. The schema is a fresh installation and does not migrate an earlier version.

| File | Purpose |
|---|---|
| [01_schema.sql](01_schema.sql) | Create four tables, the booking-number sequence and indexes |
| [02_sample_data.sql](02_sample_data.sql) | Load four departments, five doctors, seven patients and twelve bookings |
| [03_views.sql](03_views.sql) | Expose the active schedule, including IDs for people with identical names |
| [04_example_queries.sql](04_example_queries.sql) | Produce five result sets in deterministic order |
| [05_book_appointment.sql](05_book_appointment.sql) | Create the booking procedure |
| [tests/constraints.sql](tests/constraints.sql) | Exercise collisions, invalid writes, rebooking and adjacent slots on the untouched fixture |

Run the first two files once. Scripts that create or alter the view and procedure must each start a new batch. Use the standard ANSI session settings shown in the schema. The [GitHub Actions workflow](.github/workflows/verify-sql.yml) starts a disposable SQL Server 2022 instance, compares every output line and runs the native tests.

## Try a booking

The procedure returns the generated appointment ID. It attempts one insert so two callers cannot both pass a separate availability check. A doctor or patient collision raises application error `51001`. Other database errors are rethrown.

```sql
BEGIN TRANSACTION;
EXEC dbo.BookAppointment
    @PatientID = 105, @DoctorID = 11, @StartsAt = '2026-04-14T09:15:00';
SELECT * FROM dbo.AppointmentDetails WHERE PatientID = 105;
ROLLBACK TRANSACTION;
```

The rollback removes the example booking. SQL Server can still advance the sequence, so gaps in booking numbers tell us little about the number of records.

## Read the sample results

[Five queries](04_example_queries.sql) return 10 active bookings, three patients with multiple bookings, two April 14 appointments, four department rows and one status summary. [Expected results](expected-results.txt) contains 20 rows. These totals were cross-checked against the fixture using an equivalent SQLite query set. Native SQL Server verification runs in the workflow.

| April department | Active bookings | Distinct patients |
|---|---:|---:|
| Cardiology | 5 | 4 |
| Neurology | 2 | 1 |
| Family Medicine | 3 | 3 |
| Dermatology | 0 | 0 |

In Cardiology, patient `101` has bookings `1001` and `1007`. Patient `106` has booking `1008` and shares the same name as patient `101`. Counting rows would count one patient twice. Counting distinct names would merge two people. The query uses `COUNT(DISTINCT PatientID)`. An active booking says nothing about whether the patient attended.

The April query applies a half-open date range and counts bookings before joining the totals to all departments. A left join keeps Dermatology in the report, and COALESCE displays zero for its missing totals.

## Performance and limits

The active schedule index starts with time and includes the IDs used for joins. Examine actual execution plans and logical reads with larger synthetic data before claiming a speedup. More indexes add write cost.

This teaching database has no patient authentication, clinical records or time-zone rules. A doctor changing departments would also change historical reporting. Effective-dated assignments and interval conflict handling would be needed for department transfers and variable-length appointments.
