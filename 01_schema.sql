-- Portfolio reconstruction. Run once in a new, empty user database.
-- Required session settings for filtered indexes.
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT,
    CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

CREATE TABLE dbo.Department (
    DepartmentID   int          NOT NULL,
    DepartmentName nvarchar(80) NOT NULL,
    CONSTRAINT PK_Department PRIMARY KEY (DepartmentID),
    CONSTRAINT UQ_Department_Name UNIQUE (DepartmentName)
);

CREATE TABLE dbo.Doctor (
    DoctorID     int          NOT NULL,
    DepartmentID int          NOT NULL,
    GivenName    nvarchar(60) NOT NULL,
    FamilyName   nvarchar(60) NOT NULL,
    CONSTRAINT PK_Doctor PRIMARY KEY (DoctorID),
    CONSTRAINT FK_Doctor_Department FOREIGN KEY (DepartmentID)
        REFERENCES dbo.Department (DepartmentID)
);

CREATE TABLE dbo.Patient (
    PatientID  int          NOT NULL,
    GivenName  nvarchar(60) NOT NULL,
    FamilyName nvarchar(60) NOT NULL,
    CONSTRAINT PK_Patient PRIMARY KEY (PatientID)
);

-- Explicit fixture IDs occupy the 1000 range. New bookings use a sequence.
CREATE SEQUENCE dbo.BookingNumber AS int START WITH 2001 INCREMENT BY 1;

CREATE TABLE dbo.Appointment (
    AppointmentID int          NOT NULL
        CONSTRAINT DF_Appointment_ID DEFAULT (NEXT VALUE FOR dbo.BookingNumber),
    PatientID     int          NOT NULL,
    DoctorID      int          NOT NULL,
    StartsAt      datetime2(0) NOT NULL,
    CancelledAt   datetime2(0) NULL,
    CONSTRAINT CK_Slot_QuarterHour CHECK (
        DATEPART(minute, StartsAt) % 15 = 0 AND DATEPART(second, StartsAt) = 0
    ),
    CONSTRAINT CK_Cancel_BeforeStart CHECK (CancelledAt IS NULL OR CancelledAt <= StartsAt),
    CONSTRAINT PK_Appointment PRIMARY KEY (AppointmentID),
    CONSTRAINT FK_Appointment_Patient FOREIGN KEY (PatientID)
        REFERENCES dbo.Patient (PatientID),
    CONSTRAINT FK_Appointment_Doctor FOREIGN KEY (DoctorID)
        REFERENCES dbo.Doctor (DoctorID)
);

-- One active 15-minute booking per resource. Keep the cancelled row for review.
CREATE UNIQUE INDEX UX_Active_DoctorSlot ON dbo.Appointment (DoctorID, StartsAt)
    WHERE CancelledAt IS NULL;
CREATE UNIQUE INDEX UX_Active_PatientSlot ON dbo.Appointment (PatientID, StartsAt)
    WHERE CancelledAt IS NULL;
CREATE INDEX IX_Active_Schedule ON dbo.Appointment (StartsAt, AppointmentID)
    INCLUDE (DoctorID, PatientID, CancelledAt) WHERE CancelledAt IS NULL;

COMMIT TRANSACTION;
