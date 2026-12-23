-- Portfolio view. Each result row describes one active booking.
CREATE OR ALTER VIEW dbo.AppointmentDetails
AS
SELECT
    a.AppointmentID,
    a.StartsAt,
    p.PatientID,
    CONCAT(p.GivenName, N' ', p.FamilyName) AS PatientName,
    d.DoctorID,
    CONCAT(d.GivenName, N' ', d.FamilyName) AS DoctorName,
    dep.DepartmentID,
    dep.DepartmentName
FROM dbo.Appointment AS a
JOIN dbo.Patient AS p ON p.PatientID = a.PatientID
JOIN dbo.Doctor AS d ON d.DoctorID = a.DoctorID
JOIN dbo.Department AS dep ON dep.DepartmentID = d.DepartmentID
WHERE a.CancelledAt IS NULL;
