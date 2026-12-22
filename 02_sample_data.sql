-- Fictional portfolio data. Run once after 01_schema.sql.
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

INSERT INTO dbo.Department (DepartmentID, DepartmentName)
VALUES
    (1, N'Cardiology'),
    (2, N'Neurology'),
    (3, N'Family Medicine'),
    (4, N'Dermatology');

INSERT INTO dbo.Doctor (DoctorID, DepartmentID, GivenName, FamilyName)
VALUES
    (11, 1, N'Imani', N'Reed'),
    (12, 2, N'Elias', N'Park'),
    (13, 3, N'Rosa',  N'Vale'),
    (14, 1, N'Anika', N'Berg'),
    (15, 4, N'Kai',   N'Stein');

INSERT INTO dbo.Patient (PatientID, GivenName, FamilyName)
VALUES
    (101, N'Mira', N'Webb'),
    (102, N'Leo',  N'Hart'),
    (103, N'Nora', N'Lin'),
    (104, N'Theo', N'Bell'),
    (105, N'Ada',  N'Moss'),
    (106, N'Mira', N'Webb'),
    (107, N'Sam',  N'Chen');

-- Two different patients share a name. Patient 105 has no bookings.
INSERT INTO dbo.Appointment (AppointmentID, PatientID, DoctorID, StartsAt)
VALUES
    (1001, 101, 11, '2026-04-14T09:00:00'),
    (1002, 102, 12, '2026-04-14T10:30:00'),
    (1003, 103, 13, '2026-04-15T08:30:00'),
    (1004, 101, 13, '2026-04-16T11:00:00'),
    (1005, 104, 11, '2026-04-16T13:15:00'),
    (1006, 102, 12, '2026-04-20T14:00:00'),
    (1007, 101, 11, '2026-04-21T09:00:00'),
    (1008, 106, 14, '2026-04-15T08:30:00'),
    (1009, 107, 13, '2026-04-17T10:00:00'),
    (1010, 103, 14, '2026-04-17T10:15:00');

-- Booking 1002 reuses the doctor's slot released by 1011.
INSERT INTO dbo.Appointment (AppointmentID, PatientID, DoctorID, StartsAt, CancelledAt)
VALUES
    (1011, 107, 12, '2026-04-14T10:30:00', '2026-04-13T15:15:00'),
    (1012, 106, 15, '2026-04-20T08:30:00', '2026-04-18T11:00:00');

COMMIT TRANSACTION;
