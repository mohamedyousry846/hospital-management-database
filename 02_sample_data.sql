-- Fictional portfolio data. Run once after 01_schema.sql.
SET XACT_ABORT ON;
BEGIN TRANSACTION;

INSERT INTO dbo.Department (DepartmentID, DepartmentName)
VALUES
    (1, N'Cardiology'),
    (2, N'Neurology'),
    (3, N'Family Medicine');

INSERT INTO dbo.Doctor (DoctorID, DepartmentID, GivenName, FamilyName)
VALUES
    (11, 1, N'Imani', N'Reed'),
    (12, 2, N'Elias', N'Park'),
    (13, 3, N'Rosa',  N'Vale');

INSERT INTO dbo.Patient (PatientID, GivenName, FamilyName)
VALUES
    (101, N'Mira', N'Webb'),
    (102, N'Leo',  N'Hart'),
    (103, N'Nora', N'Lin'),
    (104, N'Theo', N'Bell'),
    (105, N'Ada',  N'Moss');

-- Patients 101 and 102 have repeat visits. Patient 105 has yet to book.
INSERT INTO dbo.Appointment (AppointmentID, PatientID, DoctorID, StartsAt)
VALUES
    (1001, 101, 11, '2026-04-14T09:00:00'),
    (1002, 102, 12, '2026-04-14T10:30:00'),
    (1003, 103, 13, '2026-04-15T08:30:00'),
    (1004, 101, 13, '2026-04-16T11:00:00'),
    (1005, 104, 11, '2026-04-16T13:15:00'),
    (1006, 102, 12, '2026-04-20T14:00:00'),
    (1007, 101, 11, '2026-04-21T09:00:00');

COMMIT TRANSACTION;
