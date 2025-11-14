import { dbRequest, ExpectedReturn } from '@/services/database';

export interface LogoutUserParams {
  idAccount: number;
  idUser: number;
  sessionToken: string;
  revocationType: number;
}

/**
 * @summary
 * Revokes user session and logs out
 *
 * @function logoutUser
 * @module security
 *
 * @param {LogoutUserParams} params - Logout parameters
 * @param {number} params.idAccount - Account identifier
 * @param {number} params.idUser - User identifier
 * @param {string} params.sessionToken - Session token to revoke
 * @param {number} params.revocationType - Revocation type (0=manual, 1=expired, 2=admin, 3=inactivity)
 *
 * @returns {Promise<void>}
 *
 * @throws {Error} sessionTokenRequired - Session token is required
 * @throws {Error} invalidRevocationType - Invalid revocation type
 */
export async function logoutUser(params: LogoutUserParams): Promise<void> {
  const { idAccount, idUser, sessionToken, revocationType } = params;

  /**
   * @validation Session token required
   */
  if (!sessionToken) {
    throw new Error('sessionTokenRequired');
  }

  /**
   * @validation Revocation type range
   */
  if (revocationType < 0 || revocationType > 3) {
    throw new Error('invalidRevocationType');
  }

  /**
   * @rule {db-access-check} Revoke user session
   */
  await dbRequest(
    '[security].[spUserSessionRevoke]',
    {
      idAccount,
      idUser,
      sessionToken,
      revocationType,
    },
    ExpectedReturn.None
  );
}
