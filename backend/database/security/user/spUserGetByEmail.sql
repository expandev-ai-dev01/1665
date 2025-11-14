/**
 * @summary
 * Retrieves user information by email address for authentication purposes.
 * Returns user data including password hash and account lock status.
 *
 * @procedure spUserGetByEmail
 * @schema security
 * @type stored-procedure
 *
 * @endpoints
 * - POST /api/v1/external/security/login
 *
 * @parameters
 * @param {INT} idAccount
 *   - Required: Yes
 *   - Description: Account identifier for multi-tenancy isolation
 *
 * @param {NVARCHAR(255)} email
 *   - Required: Yes
 *   - Description: User email address
 *
 * @returns {User} User record with authentication details
 *
 * @testScenarios
 * - Valid email returns user data
 * - Non-existent email returns null
 * - Deleted user returns null
 * - Account isolation verified
 */
CREATE OR ALTER PROCEDURE [security].[spUserGetByEmail]
  @idAccount INTEGER,
  @email NVARCHAR(255)
AS
BEGIN
  SET NOCOUNT ON;

  /**
   * @validation Email parameter required
   * @throw {emailRequired}
   */
  IF (@email IS NULL OR @email = '')
  BEGIN
    ;THROW 51000, 'emailRequired', 1;
  END;

  /**
   * @validation Account parameter required
   * @throw {accountRequired}
   */
  IF (@idAccount IS NULL)
  BEGIN
    ;THROW 51000, 'accountRequired', 1;
  END;

  /**
   * @output {User, 1, n}
   * @column {INT} idUser - User identifier
   * @column {INT} idAccount - Account identifier
   * @column {NVARCHAR} email - User email
   * @column {VARCHAR} passwordHash - Hashed password
   * @column {NVARCHAR} name - User name
   * @column {INT} failedLoginAttempts - Failed login counter
   * @column {DATETIME2} accountLockedUntil - Lock expiration time
   * @column {DATETIME2} lastLoginDate - Last successful login
   * @column {VARCHAR} lastLoginIp - Last login IP address
   * @column {NVARCHAR} lastLoginUserAgent - Last login user agent
   */
  SELECT
    [usr].[idUser],
    [usr].[idAccount],
    [usr].[email],
    [usr].[passwordHash],
    [usr].[name],
    [usr].[failedLoginAttempts],
    [usr].[accountLockedUntil],
    [usr].[lastLoginDate],
    [usr].[lastLoginIp],
    [usr].[lastLoginUserAgent]
  FROM [security].[user] [usr]
  WHERE [usr].[idAccount] = @idAccount
    AND [usr].[email] = @email
    AND [usr].[deleted] = 0;
END;
GO