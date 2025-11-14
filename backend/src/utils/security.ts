import crypto from 'crypto';

/**
 * @summary
 * Generates a secure session token for user authentication
 *
 * @function generateSessionToken
 * @module security
 *
 * @param {number} idUser - User identifier
 * @param {string} email - User email
 *
 * @returns {string} Generated session token
 */
export function generateSessionToken(idUser: number, email: string): string {
  const timestamp = Date.now();
  const randomBytes = crypto.randomBytes(32).toString('hex');
  const payload = `${idUser}:${email}:${timestamp}:${randomBytes}`;

  return Buffer.from(payload).toString('base64');
}

/**
 * @summary
 * Validates session token format
 *
 * @function validateSessionToken
 * @module security
 *
 * @param {string} token - Session token to validate
 *
 * @returns {boolean} True if token format is valid
 */
export function validateSessionToken(token: string): boolean {
  try {
    const decoded = Buffer.from(token, 'base64').toString('utf-8');
    const parts = decoded.split(':');
    return parts.length === 4;
  } catch {
    return false;
  }
}
