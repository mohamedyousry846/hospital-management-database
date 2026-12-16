# Hospital Management Database

Our team designed a Microsoft SQL Server database for patients, doctors, departments, and appointments. This repository is a **portfolio reconstruction of the original team project**. The T-SQL scripts, fictional records, and worked examples were created for this edition from the team's project description.

To review the SQL, start with the [table definitions](01_schema.sql) and the [three example queries](04_example_queries.sql). The examples build a full schedule, find patients with repeat visits, and use a view to list one day's appointments.

## Database design

Each appointment connects one patient to one doctor at one start time. Each doctor belongs to one department, so the schedule obtains the department through the doctor. Patients can register before they book a visit.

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
    }
```

**First Normal Form (1NF).** Each column holds one value per row. Mira Webb has three appointments, so the sample contains three appointment rows (1001, 1004, and 1007). Each references patient 101 and stores its own doctor and start time. Mira's name is stored once in `Patient`.

Two composite uniqueness constraints enforce the scheduling rule. A doctor can have only one appointment at a given start time, and the same rule applies to a patient.

## Run in SQL Server Management Studio

1. Download the repository using **Code → Download ZIP** and extract it, or clone it with Git.
2. In SSMS, connect to a SQL Server Database Engine instance (SQL Server 2016 SP1 or later). In Object Explorer, right-click **Databases → New Database**, enter `HospitalPortfolio`, and select **OK**. Start with an empty database.
3. Open each file below using **File → Open → File**. In **each** query tab, select `HospitalPortfolio` from the database dropdown, then press **F5** to execute the entire file. Wait for each script to finish before starting the next one.

| Order | Script | What to look for |
| --- | --- | --- |
| 1 | [01_schema.sql](01_schema.sql) | Four tables with primary keys, foreign keys, and scheduling constraints |
| 2 | [02_sample_data.sql](02_sample_data.sql) | Three departments, three doctors, five patients, and seven appointments |
| 3 | [03_views.sql](03_views.sql) | `dbo.AppointmentDetails`, a reusable view with one row per appointment |
| 4 | [04_example_queries.sql](04_example_queries.sql) | Three result grids with seven, two, and two rows respectively |

Run scripts 1 and 2 once per fresh database. You can rerun the view definition and example queries as you explore.

## The April 14 schedule

The view supplies the names and department, so this query only needs to select the day and sort the visits.

```sql
SELECT
    CONVERT(char(16), v.StartsAt, 120) AS StartTime,
    v.PatientName,
    v.DoctorName,
    v.DepartmentName
FROM dbo.AppointmentDetails AS v
WHERE v.StartsAt >= '2026-04-14T00:00:00'
  AND v.StartsAt <  '2026-04-15T00:00:00'
ORDER BY v.StartsAt, v.AppointmentID;
```

| StartTime | PatientName | DoctorName | DepartmentName |
| --- | --- | --- | --- |
| 2026-04-14 09:00 | Mira Webb | Imani Reed | Cardiology |
| 2026-04-14 10:30 | Leo Hart | Elias Park | Neurology |

Across the full schedule, the repeat-visit subquery returns Mira Webb (three appointments) and Leo Hart (two). The [expected output](expected-results.txt) lists all three result sets in execution order.
