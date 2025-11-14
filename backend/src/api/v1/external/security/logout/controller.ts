import { Request, Response, NextFunction } from 'express';
import { z } from 'zod';
import {
  CrudController,
  errorResponse,
  StatusGeneralError,
  successResponse,
} from '@/middleware/crud';
import { logoutUser } from '@/services/security/logoutRules';

const securable = 'USER_LOGOUT';

const bodySchema = z.object({
  sessionToken: z.string().min(1),
  revocationType: z.number().int().min(0).max(3).optional().default(0),
});

/**
 * @api {post} /api/v1/external/security/logout User Logout
 * @apiName UserLogout
 * @apiGroup Security
 * @apiVersion 1.0.0
 *
 * @apiDescription Revokes user session and logs out
 *
 * @apiParam {String} sessionToken JWT session token to revoke
 * @apiParam {Number} [revocationType=0] Revocation type (0=manual, 1=expired, 2=admin, 3=inactivity)
 *
 * @apiSuccess {Boolean} success Logout success status
 *
 * @apiError {String} sessionTokenRequired Session token is required
 * @apiError {String} invalidRevocationType Invalid revocation type
 */
export async function postHandler(req: Request, res: Response, next: NextFunction): Promise<void> {
  const operation = new CrudController([{ securable, permission: 'CREATE' }]);

  const [validated, error] = await operation.create(req, bodySchema);

  if (!validated) {
    return next(error);
  }

  try {
    await logoutUser({
      idAccount: validated.credential.idAccount,
      idUser: validated.credential.idUser,
      sessionToken: validated.body!.sessionToken,
      revocationType: validated.body!.revocationType,
    });

    res.json(successResponse({ success: true }));
  } catch (error: any) {
    if (error.number === 51000) {
      res.status(400).json(errorResponse(error.message));
    } else {
      next(StatusGeneralError);
    }
  }
}
