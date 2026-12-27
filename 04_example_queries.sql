SET NOCOUNT ON;

-- 1. Active schedule. Keep the identifiers in the view to distinguish namesakes.
SELECT AppointmentID, CONVERT(char(16), StartsAt, 120) AS StartTime,
       PatientName, DoctorName, DepartmentName
FROM dbo.AppointmentDetails
ORDER BY StartsAt, AppointmentID;

-- 2. Repeat bookings, counted by identity and excluding cancellations.
SELECT p.PatientID, CONCAT(p.GivenName, N' ', p.FamilyName) AS PatientName,
       visits.AppointmentCount
FROM dbo.Patient AS p
JOIN (
    SELECT PatientID, COUNT(*) AS AppointmentCount
    FROM dbo.Appointment
    WHERE CancelledAt IS NULL
    GROUP BY PatientID
    HAVING COUNT(*) > 1
) AS visits ON visits.PatientID = p.PatientID
ORDER BY visits.AppointmentCount DESC, p.PatientID;

-- 3. Include all of 14 April and exclude midnight at the start of 15 April.
SELECT CONVERT(char(16), StartsAt, 120) AS StartTime,
       PatientName, DoctorName, DepartmentName
FROM dbo.AppointmentDetails
WHERE StartsAt >= '2026-04-14T00:00:00'
  AND StartsAt <  '2026-04-15T00:00:00'
ORDER BY StartsAt, AppointmentID;

-- 4. Count active bookings and distinct patient IDs before adding empty departments.
WITH AprilVisits AS (
    SELECT DepartmentID, COUNT(*) AS Bookings, COUNT(DISTINCT PatientID) AS UniquePatients
    FROM dbo.AppointmentDetails
    WHERE StartsAt >= '2026-04-01T00:00:00'
      AND StartsAt <  '2026-05-01T00:00:00'
    GROUP BY DepartmentID
)
SELECT d.DepartmentName, COALESCE(v.Bookings, 0) AS Bookings,
       COALESCE(v.UniquePatients, 0) AS UniquePatients
FROM dbo.Department AS d
LEFT JOIN AprilVisits AS v ON v.DepartmentID = d.DepartmentID
ORDER BY d.DepartmentID;

-- 5. Count both states explicitly, including an empty appointment table.
SELECT COUNT(*) AS AllBookings,
       COALESCE(SUM(CASE WHEN CancelledAt IS NOT NULL THEN 1 ELSE 0 END), 0) AS Cancelled,
       COALESCE(SUM(CASE WHEN CancelledAt IS NULL THEN 1 ELSE 0 END), 0) AS Active
FROM dbo.Appointment;
