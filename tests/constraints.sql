-- Dedicated disposable database only. Every successful test write rolls back.
SET NOCOUNT ON;
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;

IF (SELECT COUNT(*) FROM dbo.AppointmentDetails) <> 10
    THROW 51100, 'Unexpected active schedule size.', 1;
IF EXISTS (SELECT 1 FROM dbo.AppointmentDetails WHERE AppointmentID IN (1011, 1012))
    THROW 51101, 'Cancelled appointment appeared on schedule.', 1;
IF (SELECT COUNT(*) FROM dbo.AppointmentDetails WHERE PatientID = 101) <> 3
    THROW 51102, 'Two patients with the same name were combined.', 1;

-- An insert must fail for each collision, even with a different second resource.
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.BookAppointment 105, 11, '2026-04-14T09:00:00';
    THROW 51103, 'Doctor double-booked.', 1;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 51001 THROW;
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.BookAppointment 101, 12, '2026-04-14T09:00:00';
    THROW 51104, 'Patient double-booked.', 1;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 51001 THROW;
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.BookAppointment 999, 13, '2026-04-17T12:00:00';
    THROW 51105, 'Accepted an unknown patient.', 1;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 547 THROW;
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.BookAppointment 105, 13, '2026-04-17T10:05:00';
    THROW 51106, 'Accepted an off-grid time.', 1;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 547 THROW;
END CATCH;

BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Appointment SET CancelledAt = '2026-04-15T11:00:00' WHERE AppointmentID = 1001;
    THROW 51107, 'Accepted a cancellation after the visit.', 1;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 547 THROW;
END CATCH;

BEGIN TRANSACTION;
UPDATE dbo.Appointment SET CancelledAt = '2026-04-13T10:00:00' WHERE AppointmentID = 1001;
EXEC dbo.BookAppointment 105, 11, '2026-04-14T09:00:00';
EXEC dbo.BookAppointment 105, 11, '2026-04-14T09:15:00';
IF (SELECT COUNT(*) FROM dbo.AppointmentDetails WHERE PatientID = 105) <> 2
    THROW 51108, 'Rebooking or adjacent slot failed.', 1;
ROLLBACK TRANSACTION;
IF (SELECT COUNT(*) FROM dbo.Appointment) <> 12
    THROW 51109, 'Fixture was changed.', 1;
PRINT 'Booking and cancellation checks passed.';
