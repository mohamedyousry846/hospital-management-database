-- Portfolio reconstruction. Run once in a new, empty user database.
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

CREATE TABLE dbo.Appointment (
    AppointmentID int          NOT NULL,
    PatientID     int          NOT NULL,
    DoctorID      int          NOT NULL,
    StartsAt      datetime2(0) NOT NULL,
    CONSTRAINT PK_Appointment PRIMARY KEY (AppointmentID),
    CONSTRAINT FK_Appointment_Patient FOREIGN KEY (PatientID)
        REFERENCES dbo.Patient (PatientID),
    CONSTRAINT FK_Appointment_Doctor FOREIGN KEY (DoctorID)
        REFERENCES dbo.Doctor (DoctorID),
    CONSTRAINT UQ_Appointment_DoctorStart UNIQUE (DoctorID, StartsAt),
    CONSTRAINT UQ_Appointment_PatientStart UNIQUE (PatientID, StartsAt)
);

COMMIT TRANSACTION;
