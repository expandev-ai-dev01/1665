/**
 * @summary
 * Updates user record after failed login attempt, incrementing counter
 * and locking account if threshold reached.
 *
 * @procedure spUserUpdateLoginFailure
 * @schema security
 * @type stored-procedure
 *
 * @endpoints
 * - POST /api/v1/external/security/login
 *
 * @parameters
 * @param {INT} idAccount
 *   - Required: Yes
 *   - Description: Account identifier
 *
 * @param {INT} idUser
 *   - Required: Yes
 *   - Description: User identifier
 *
 * @testScenarios
 * - Failed attempt counter incremented
 * - Account locked after 5 failures
 * - Lock duration set to 15 minutes
 */
CREATE OR ALTER PROCEDURE [security].[spUserUpdateLoginFailure]
  @idAccount INTEGER,
  @idUser INTEGER
AS
BEGIN
  SET NOCOUNT ON;

  DECLARE @failedAttempts INTEGER;
  DECLARE @lockUntil DATETIME2;

  /**
   * @validation Required parameters
   * @throw {parameterRequired}
   */
  IF (@idAccount IS NULL OR @idUser IS NULL)
  BEGIN
    ;THROW 51000, 'parameterRequired', 1;
  END;

  BEGIN TRY
    BEGIN TRAN;

      /**
       * @rule {fn-order-processing} Get current failed attempts
       */
      SELECT @failedAttempts = [failedLoginAttempts]
      FROM [security].[user]
      WHERE [idAccount] = @idAccount
        AND [idUser] = @idUser;

      SET @failedAttempts = @failedAttempts + 1;

      /**
       * @rule {fn-order-processing} Lock account after 5 failed attempts
       */
      IF (@failedAttempts >= 5)
      BEGIN
        SET @lockUntil = DATEADD(MINUTE, 15, GETUTCDATE());
      END;

      /**
       * @rule {db-access-check} Update user failure information
       */
      UPDATE [security].[user]
      SET
        [failedLoginAttempts] = @failedAttempts,
        [accountLockedUntil] = @lockUntil,
        [dateModified] = GETUTCDATE()
      WHERE [idAccount] = @idAccount
        AND [idUser] = @idUser;

    COMMIT TRAN;
  END TRY
  BEGIN CATCH
    ROLLBACK TRAN;
    THROW;
  END CATCH;
END;
GO