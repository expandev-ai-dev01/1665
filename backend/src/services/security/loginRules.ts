import bcrypt from 'bcrypt';
import { dbRequest, ExpectedReturn } from '@/services/database';
import { config } from '@/config';
import { generateSessionToken } from '@/utils/security';

export interface LoginUserParams {
  idAccount: number;
  email: string;
  password: string;
  rememberMe: boolean;
  ipAddress: string;
  userAgent: string;
}

export interface LoginUserResult {
  sessionToken: string;
  idUser: number;
  name: string;
  email: string;
  expiresAt: string;
}

/**
 * @summary
 * Authenticates user with email and password, creates session on success
 *
 * @function loginUser
 * @module security
 *
 * @param {LoginUserParams} params - Login parameters
 * @param {number} params.idAccount - Account identifier
 * @param {string} params.email - User email
 * @param {string} params.password - User password (plain text)
 * @param {boolean} params.rememberMe - Remember me flag
 * @param {string} params.ipAddress - Client IP address
 * @param {string} params.userAgent - Client user agent
 *
 * @returns {Promise<LoginUserResult>} Session information
 *
 * @throws {Error} emailNotFound - Email not registered
 * @throws {Error} accountLocked - Account temporarily locked
 * @throws {Error} incorrectPassword - Password does not match
 */
export async function loginUser(params: LoginUserParams): Promise<LoginUserResult> {
  const { idAccount, email, password, rememberMe, ipAddress, userAgent } = params;

  /**
   * @rule {db-access-check} Retrieve user by email
   */
  const user = await dbRequest(
    '[security].[spUserGetByEmail]',
    { idAccount, email },
    ExpectedReturn.Single
  );

  if (!user) {
    /**
     * @rule {fn-order-processing} Record failed attempt - email not found
     */
    await dbRequest(
      '[security].[spLoginAttemptCreate]',
      {
        idAccount,
        idUser: null,
        email,
        ipAddress,
        userAgent,
        attemptStatus: 1,
      },
      ExpectedReturn.None
    );

    throw new Error('emailNotFound');
  }

  /**
   * @rule {fn-order-processing} Check if account is locked
   */
  if (user.accountLockedUntil && new Date(user.accountLockedUntil) > new Date()) {
    /**
     * @rule {fn-order-processing} Record failed attempt - account locked
     */
    await dbRequest(
      '[security].[spLoginAttemptCreate]',
      {
        idAccount,
        idUser: user.idUser,
        email,
        ipAddress,
        userAgent,
        attemptStatus: 3,
      },
      ExpectedReturn.None
    );

    throw new Error('accountLocked');
  }

  /**
   * @rule {fn-order-processing} Verify password with bcrypt
   */
  const passwordMatch = await bcrypt.compare(password, user.passwordHash);

  if (!passwordMatch) {
    /**
     * @rule {fn-order-processing} Update failed login attempts
     */
    await dbRequest(
      '[security].[spUserUpdateLoginFailure]',
      { idAccount, idUser: user.idUser },
      ExpectedReturn.None
    );

    /**
     * @rule {fn-order-processing} Record failed attempt - incorrect password
     */
    await dbRequest(
      '[security].[spLoginAttemptCreate]',
      {
        idAccount,
        idUser: user.idUser,
        email,
        ipAddress,
        userAgent,
        attemptStatus: 2,
      },
      ExpectedReturn.None
    );

    throw new Error('incorrectPassword');
  }

  /**
   * @rule {fn-order-processing} Generate session token and expiration
   */
  const sessionToken = generateSessionToken(user.idUser, user.email);
  const expirationHours = rememberMe ? 720 : 2;
  const expiresAt = new Date();
  expiresAt.setHours(expiresAt.getHours() + expirationHours);

  /**
   * @rule {db-access-check} Create user session
   */
  await dbRequest(
    '[security].[spUserSessionCreate]',
    {
      idAccount,
      idUser: user.idUser,
      sessionToken,
      ipAddress,
      userAgent,
      rememberMe: rememberMe ? 1 : 0,
      expiresAt: expiresAt.toISOString(),
    },
    ExpectedReturn.Single
  );

  /**
   * @rule {db-access-check} Update user login success
   */
  await dbRequest(
    '[security].[spUserUpdateLoginSuccess]',
    { idAccount, idUser: user.idUser, ipAddress, userAgent },
    ExpectedReturn.None
  );

  /**
   * @rule {fn-order-processing} Record successful login attempt
   */
  await dbRequest(
    '[security].[spLoginAttemptCreate]',
    {
      idAccount,
      idUser: user.idUser,
      email,
      ipAddress,
      userAgent,
      attemptStatus: 0,
    },
    ExpectedReturn.None
  );

  return {
    sessionToken,
    idUser: user.idUser,
    name: user.name,
    email: user.email,
    expiresAt: expiresAt.toISOString(),
  };
}
