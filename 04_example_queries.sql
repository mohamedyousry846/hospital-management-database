-- Portfolio examples. Run after the schema, sample data, and view.
SET NOCOUNT ON;

-- 1. What is the full schedule, and which department handles each visit?
SELECT
    a.AppointmentID,
    CONVERT(char(16), a.StartsAt, 120) AS StartTime,
    CONCAT(p.GivenName, N' ', p.FamilyName) AS PatientName,
    CONCAT(d.GivenName, N' ', d.FamilyName) AS DoctorName,
    dep.DepartmentName
FROM dbo.Appointment AS a
JOIN dbo.Patient AS p ON p.PatientID = a.PatientID
JOIN dbo.Doctor AS d ON d.DoctorID = a.DoctorID
JOIN dbo.Department AS dep ON dep.DepartmentID = d.DepartmentID
ORDER BY a.StartsAt, a.AppointmentID;

-- 2. Which patients have booked more than one visit?
-- Count by PatientID so two people sharing a name remain separate.
SELECT
    p.PatientID,
    CONCAT(p.GivenName, N' ', p.FamilyName) AS PatientName,
    visits.AppointmentCount
FROM dbo.Patient AS p
JOIN (
    SELECT PatientID, COUNT(*) AS AppointmentCount
    FROM dbo.Appointment
    GROUP BY PatientID
    HAVING COUNT(*) > 1
) AS visits ON visits.PatientID = p.PatientID
ORDER BY visits.AppointmentCount DESC, p.PatientID;

-- 3. What is the schedule for April 14? Reuse the view for a single day.
SELECT
    CONVERT(char(16), v.StartsAt, 120) AS StartTime,
    v.PatientName,
    v.DoctorName,
    v.DepartmentName
FROM dbo.AppointmentDetails AS v
WHERE v.StartsAt >= '2026-04-14T00:00:00'
  AND v.StartsAt <  '2026-04-15T00:00:00'
ORDER BY v.StartsAt, v.AppointmentID;
