/**
 * @summary
 * Revokes a user session by deleting it and recording the revocation.
 *
 * @procedure spUserSessionRevoke
 * @schema security
 * @type stored-procedure
 *
 * @endpoints
 * - POST /api/v1/external/security/logout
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
 *   - Description: Session token to revoke
 *
 * @param {INT} revocationType
 *   - Required: Yes
 *   - Description: Revocation type (0=manual, 1=expired, 2=admin, 3=inactivity)
 *
 * @testScenarios
 * - Valid session revocation
 * - Revocation recorded in history
 * - Session removed from active sessions
 */
CREATE OR ALTER PROCEDURE [security].[spUserSessionRevoke]
  @idAccount INTEGER,
  @idUser INTEGER,
  @sessionToken VARCHAR(500),
  @revocationType INTEGER
AS
BEGIN
  SET NOCOUNT ON;

  /**
   * @validation Required parameters
   * @throw {parameterRequired}
   */
  IF (@idAccount IS NULL OR @idUser IS NULL OR @sessionToken IS NULL OR @revocationType IS NULL)
  BEGIN
    ;THROW 51000, 'parameterRequired', 1;
  END;

  /**
   * @validation Revocation type range
   * @throw {invalidRevocationType}
   */
  IF (@revocationType < 0 OR @revocationType > 3)
  BEGIN
    ;THROW 51000, 'invalidRevocationType', 1;
  END;

  BEGIN TRY
    BEGIN TRAN;

      /**
       * @rule {db-access-check} Record session revocation
       */
      INSERT INTO [security].[sessionRevocation]
      ([idAccount], [idUser], [sessionToken], [revocationType])
      VALUES
      (@idAccount, @idUser, @sessionToken, @revocationType);

      /**
       * @rule {db-access-check} Delete active session
       */
      DELETE FROM [security].[userSession]
      WHERE [idAccount] = @idAccount
        AND [idUser] = @idUser
        AND [sessionToken] = @sessionToken;

    COMMIT TRAN;
  END TRY
  BEGIN CATCH
    ROLLBACK TRAN;
    THROW;
  END CATCH;
END;
GO