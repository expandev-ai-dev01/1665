/**
 * @summary
 * Records a login attempt with status and details for security monitoring.
 *
 * @procedure spLoginAttemptCreate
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
 *   - Required: No
 *   - Description: User identifier (null if email not found)
 *
 * @param {NVARCHAR(255)} email
 *   - Required: Yes
 *   - Description: Email used in attempt
 *
 * @param {VARCHAR(45)} ipAddress
 *   - Required: Yes
 *   - Description: Client IP address
 *
 * @param {NVARCHAR(500)} userAgent
 *   - Required: Yes
 *   - Description: Client user agent
 *
 * @param {INT} attemptStatus
 *   - Required: Yes
 *   - Description: Attempt status (0=success, 1=email_not_found, 2=incorrect_password, 3=account_locked)
 *
 * @testScenarios
 * - Successful login recorded
 * - Failed attempts tracked
 * - Account lock attempts logged
 */
CREATE OR ALTER PROCEDURE [security].[spLoginAttemptCreate]
  @idAccount INTEGER,
  @idUser INTEGER,
  @email NVARCHAR(255),
  @ipAddress VARCHAR(45),
  @userAgent NVARCHAR(500),
  @attemptStatus INTEGER
AS
BEGIN
  SET NOCOUNT ON;

  /**
   * @validation Required parameters
   * @throw {parameterRequired}
   */
  IF (@idAccount IS NULL OR @email IS NULL OR @ipAddress IS NULL OR @userAgent IS NULL OR @attemptStatus IS NULL)
  BEGIN
    ;THROW 51000, 'parameterRequired', 1;
  END;

  /**
   * @validation Attempt status range
   * @throw {invalidAttemptStatus}
   */
  IF (@attemptStatus < 0 OR @attemptStatus > 3)
  BEGIN
    ;THROW 51000, 'invalidAttemptStatus', 1;
  END;

  BEGIN TRY
    BEGIN TRAN;

      /**
       * @rule {db-access-check} Record login attempt
       */
      INSERT INTO [security].[loginAttempt]
      ([idAccount], [idUser], [email], [ipAddress], [userAgent], [attemptStatus])
      VALUES
      (@idAccount, @idUser, @email, @ipAddress, @userAgent, @attemptStatus);

    COMMIT TRAN;
  END TRY
  BEGIN CATCH
    ROLLBACK TRAN;
    THROW;
  END CATCH;
END;
GO