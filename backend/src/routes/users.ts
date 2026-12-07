import { Router } from 'express';
import { body } from 'express-validator';
import UserController from '../controllers/UserController';
import { authenticate } from '../middleware/auth';

const router = Router();

// All routes require authentication
router.use(authenticate);

/**
 * GET /users/profile
 * Get current user profile
 */
router.get('/profile', UserController.getProfile);

/**
 * PUT /users/profile
 * Update current user profile
 */
router.put(
  '/profile',
  [
    body('firstName').notEmpty().trim().optional(),
    body('lastName').notEmpty().trim().optional(),
    body('bio').trim().optional(),
    body('gender').isIn(['male', 'female', 'other']).optional(),
    body('neighborhoodId').isUUID().optional(),
  ],
  UserController.updateProfile
);

/**
 * GET /users/skills
 * Get user's skills
 */
router.get('/skills', UserController.getUserSkills);

/**
 * POST /users/skills
 * Add skill to user
 */
router.post(
  '/skills',
  [
    body('skillId').isUUID().notEmpty(),
    body('proficiencyLevel').isIn(['apprentice', 'intermediate', 'master', 'grandmaster']),
    body('description').trim().optional(),
    body('portfolioUrl').isURL().optional(),
  ],
  UserController.addSkill
);

/**
 * GET /users/balance
 * Get coin balance
 */
router.get('/balance', UserController.getCoinBalance);

/**
 * GET /users/transactions
 * Get transaction history (paginated)
 */
router.get('/transactions', UserController.getTransactionHistory);

/**
 * GET /users/nearby-providers
 * Find nearby providers for a skill
 */
router.get('/nearby-providers', UserController.findNearbyProviders);

/**
 * GET /users/neighborhood
 * Get users in same neighborhood
 */
router.get('/neighborhood', UserController.getNeighborhoodUsers);

export default router;
