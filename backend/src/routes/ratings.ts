import { Router } from 'express';
import { body } from 'express-validator';
import RatingController from '../controllers/RatingController';
import { authenticate } from '../middleware/auth';

const router = Router();

/**
 * POST /ratings
 * Submit rating for a swap
 */
router.post(
  '/',
  [
    authenticate,
    body('swapId').isUUID().notEmpty(),
    body('ratedUserId').isUUID().notEmpty(),
    body('rating').isInt({ min: 1, max: 5 }),
    body('comment').trim().optional(),
    body('skillId').isUUID().optional(),
  ],
  RatingController.submitRating
);

/**
 * GET /ratings/user/:userId
 * Get ratings for a user
 */
router.get('/user/:userId', RatingController.getUserRatings);

/**
 * GET /ratings/skill/:userId/:skillId
 * Get ratings for a specific skill
 */
router.get('/skill/:userId/:skillId', RatingController.getSkillRatings);

/**
 * GET /ratings/distribution/:userId
 * Get rating distribution for user
 */
router.get('/distribution/:userId', RatingController.getRatingDistribution);

export default router;
