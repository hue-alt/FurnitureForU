CREATE OR ALTER PROCEDURE dbo.usp_RegisterPayment
    @orderId int,
    @paidAmount decimal(10,2),
    @paymentMethodName nvarchar(100) = NULL,
    @paymentStatusCode varchar(10) = 'ZAKS',
    @paymentMethodId int = NULL
AS 
BEGIN
   
    SET NOCOUNT ON; --turns off sending by sql 
    SET XACT_ABORT ON; --killing  the proedure in case of any error
    
    IF @paymentMethodId IS NULL
        SELECT @paymentMethodId = Id
        FROM dbo.paymentMethods
        WHERE methodName = @paymentMethodName;
   
    DECLARE @paymentStatusId int;
        SELECT @paymentStatusId = Id
        FROM dbo.paymentStatuses
        WHERE code = @paymentStatusCode;

    IF NOT EXISTS (SELECT 1 FROM dbo.paymentMethods WHERE Id = @paymentMethodId)
        THROW 50002, N'Niepoprawna metoda płatności.', 1;
    IF @paymentStatusId IS NULL
        THROW 50003, N'Nieznany status płatności.', 1;
    IF @paidAmount <= 0 
        THROW 50001, N'Kwota platnosci mniejsza niz zero',1;
    IF @paymentMethodName iS NULL AND @paymentMethodId IS NULL
        THROW 50002, N'niepoprawna metoda platnosci',1;

    BEGIN TRY
        BEGIN TRANSACTION;
            INSERT INTO dbo.payments (orderId, paidAmount, paymentStatusId, paymentMethodId)
            VALUES (@orderId, @paidAmount, @paymentStatusId, @paymentMethodId);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW
    END CATCH; 

    END;

