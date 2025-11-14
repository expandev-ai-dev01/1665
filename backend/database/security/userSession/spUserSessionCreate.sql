/**
 * @summary
 * Creates a new user session record with token and expiration details.
 *
 * @procedure spUserSessionCreate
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
 * @param {VARCHAR(500)} sessionToken
 *   - Required: Yes
 *   - Description: JWT session token
 *
 * @param {VARCHAR(45)} ipAddress
 *   - Required: Yes
 *   - Description: Client IP address
 *
 * @param {NVARCHAR(500)} userAgent
 *   - Required: Yes
 *   - Description: Client user agent
 *
 * @param {BIT} rememberMe
 *   - Required: Yes
 *   - Description: Remember me flag (0 or 1)
 *
 * @param {DATETIME2} expiresAt
 *   - Required: Yes
 *   - Description: Session expiration timestamp
 *
 * @returns {Session} Created session record
 *
 * @testScenarios
 * - Valid session creation
 * - Session limit enforcement
 * - Token uniqueness validation
 */
CREATE OR ALTER PROCEDURE [security].[spUserSessionCreate]
  @idAccount INTEGER,
  @idUser INTEGER,
  @sessionToken VARCHAR(500),
  @ipAddress VARCHAR(45),
  @userAgent NVARCHAR(500),
  @rememberMe BIT,
  @expiresAt DATETIME2
AS
BEGIN
  SET NOCOUNT ON;

  DECLARE @idSession INTEGER;
  DECLARE @activeSessions INTEGER;

  /**
   * @validation Required parameters
   * @throw {parameterRequired}
   */
  IF (@idAccount IS NULL OR @idUser IS NULL OR @sessionToken IS NULL OR @ipAddress IS NULL OR @userAgent IS NULL OR @rememberMe IS NULL OR @expiresAt IS NULL)
  BEGIN
    ;THROW 51000, 'parameterRequired', 1;
  END;

  BEGIN TRY
    BEGIN TRAN;

      /**
       * @rule {fn-order-processing} Check active session limit (max 5)
       */
      SELECT @activeSessions = COUNT(*)
      FROM [security].[userSession]
      WHERE [idAccount] = @idAccount
        AND [idUser] = @idUser
        AND [expiresAt] > GETUTCDATE();

      IF (@activeSessions >= 5)
      BEGIN
        ;THROW 51000, 'sessionLimitReached', 1;
      END;

      /**
       * @rule {db-access-check} Create new session
       */
      INSERT INTO [security].[userSession]
      ([idAccount], [idUser], [sessionToken], [ipAddress], [userAgent], [rememberMe], [expiresAt], [lastActivity])
      VALUES
      (@idAccount, @idUser, @sessionToken, @ipAddress, @userAgent, @rememberMe, @expiresAt, GETUTCDATE());

      SET @idSession = SCOPE_IDENTITY();

      /**
       * @output {Session, 1, n}
       * @column {INT} idSession - Session identifier
       * @column {INT} idAccount - Account identifier
       * @column {INT} idUser - User identifier
       * @column {VARCHAR} sessionToken - JWT token
       * @column {DATETIME2} expiresAt - Expiration timestamp
       */
      SELECT
        [usrSes].[idSession],
        [usrSes].[idAccount],
        [usrSes].[idUser],
        [usrSes].[sessionToken],
        [usrSes].[expiresAt]
      FROM [security].[userSession] [usrSes]
      WHERE [usrSes].[idSession] = @idSession;

    COMMIT TRAN;
  END TRY
  BEGIN CATCH
    ROLLBACK TRAN;
    THROW;
  END CATCH;
END;
GO