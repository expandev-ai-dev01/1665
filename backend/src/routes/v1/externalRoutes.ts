import { Router } from 'express';
import * as loginController from '@/api/v1/external/security/login/controller';
import * as logoutController from '@/api/v1/external/security/logout/controller';

const router = Router();

// Security routes
router.post('/security/login', loginController.postHandler);
router.post('/security/logout', logoutController.postHandler);

export default router;
