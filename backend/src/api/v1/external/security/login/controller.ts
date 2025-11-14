import { Request, Response, NextFunction } from 'express';
import { z } from 'zod';
import {
  CrudController,
  errorResponse,
  StatusGeneralError,
  successResponse,
} from '@/middleware/crud';
import { loginUser } from '@/services/security/loginRules';
import { zEmail } from '@/utils/zodValidation';

const securable = 'USER_LOGIN';

const bodySchema = z.object({
  email: zEmail,
  password: z.string().min(1),
  rememberMe: z.boolean().optional().default(false),
});

/**
 * @api {post} /api/v1/external/security/login User Login
 * @apiName UserLogin
 * @apiGroup Security
 * @apiVersion 1.0.0
 *
 * @apiDescription Authenticates user with email and password credentials
 *
 * @apiParam {String} email User email address
 * @apiParam {String} password User password
 * @apiParam {Boolean} [rememberMe=false] Remember login for 30 days
 *
 * @apiSuccess {String} sessionToken JWT authentication token
 * @apiSuccess {Number} idUser User identifier
 * @apiSuccess {String} name User name
 * @apiSuccess {String} email User email
 * @apiSuccess {String} expiresAt Token expiration timestamp
 *
 * @apiError {String} emailRequired Email is required
 * @apiError {String} passwordRequired Password is required
 * @apiError {String} emailNotFound Email not registered
 * @apiError {String} incorrectPassword Incorrect password
 * @apiError {String} accountLocked Account temporarily locked
 */
export async function postHandler(req: Request, res: Response, next: NextFunction): Promise<void> {
  const operation = new CrudController([{ securable, permission: 'CREATE' }]);

  const [validated, error] = await operation.create(req, bodySchema);

  if (!validated) {
    return next(error);
  }

  try {
    const ipAddress = (req.headers['x-forwarded-for'] as string) || req.socket.remoteAddress || '';
    const userAgent = req.headers['user-agent'] || '';

    const data = await loginUser({
      idAccount: validated.credential.idAccount,
      email: validated.body!.email,
      password: validated.body!.password,
      rememberMe: validated.body!.rememberMe,
      ipAddress,
      userAgent,
    });

    res.json(successResponse(data));
  } catch (error: any) {
    if (error.number === 51000) {
      res.status(400).json(errorResponse(error.message));
    } else {
      next(StatusGeneralError);
    }
  }
}
