/**
 * @summary
 * Updates user record after successful login, resetting failed attempts
 * and recording login details.
 *
 * @procedure spUserUpdateLoginSuccess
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
 * @param {VARCHAR(45)} ipAddress
 *   - Required: Yes
 *   - Description: Login IP address
 *
 * @param {NVARCHAR(500)} userAgent
 *   - Required: Yes
 *   - Description: Login user agent
 *
 * @testScenarios
 * - Successful update resets failed attempts
 * - Login details recorded correctly
 * - Account lock cleared if present
 */
CREATE OR ALTER PROCEDURE [security].[spUserUpdateLoginSuccess]
  @idAccount INTEGER,
  @idUser INTEGER,
  @ipAddress VARCHAR(45),
  @userAgent NVARCHAR(500)
AS
BEGIN
  SET NOCOUNT ON;

  /**
   * @validation Required parameters
   * @throw {parameterRequired}
   */
  IF (@idAccount IS NULL OR @idUser IS NULL OR @ipAddress IS NULL OR @userAgent IS NULL)
  BEGIN
    ;THROW 51000, 'parameterRequired', 1;
  END;

  BEGIN TRY
    BEGIN TRAN;

      /**
       * @rule {db-access-check} Update user login information
       */
      UPDATE [security].[user]
      SET
        [failedLoginAttempts] = 0,
        [accountLockedUntil] = NULL,
        [lastLoginDate] = GETUTCDATE(),
        [lastLoginIp] = @ipAddress,
        [lastLoginUserAgent] = @userAgent,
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