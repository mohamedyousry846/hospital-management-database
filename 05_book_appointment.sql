-- Submit one insert. Unique indexes arbitrate simultaneous requests atomically.
CREATE OR ALTER PROCEDURE dbo.BookAppointment
    @PatientID int,
    @DoctorID int,
    @StartsAt datetime2(0)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        INSERT INTO dbo.Appointment (PatientID, DoctorID, StartsAt)
        OUTPUT inserted.AppointmentID
        VALUES (@PatientID, @DoctorID, @StartsAt);
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() IN (2601, 2627)
            THROW 51001, 'This doctor or patient already has an active booking in that slot.', 1;
        THROW;
    END CATCH;
END;
