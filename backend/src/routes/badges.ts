import { Router } from 'express';
import BadgeController from '../controllers/BadgeController';
import { authenticate, optionalAuth } from '../middleware/auth';

const router = Router();

/**
 * GET /badges
 * Get all badges (public)
 */
router.get('/', optionalAuth, BadgeController.getAllBadges);

/**
 * GET /badges/leaderboard
 * Get badges leaderboard (public)
 */
router.get('/leaderboard', BadgeController.getLeaderboard);

/**
 * GET /badges/type/:type
 * Get badges by type (public)
 */
router.get('/type/:type', BadgeController.getBadgesByType);

/**
 * GET /badges/:badgeId
 * Get badge details (public)
 */
router.get('/:badgeId', BadgeController.getBadgeDetails);

// All routes below require authentication
router.use(authenticate);

/**
 * GET /badges/my
 * Get authenticated user's badges
 */
router.get('/my/badges', BadgeController.getMyBadges);

/**
 * GET /badges/my/progress
 * Get authenticated user's badge progress
 */
router.get('/my/progress', BadgeController.getMyBadgeProgress);

/**
 * GET /badges/user/:userId
 * Get specific user's badges
 */
router.get('/user/:userId', BadgeController.getUserBadges);

/**
 * GET /badges/user/:userId/progress
 * Get specific user's badge progress
 */
router.get('/user/:userId/progress', BadgeController.getUserBadgeProgress);

/**
 * POST /badges/check-and-award
 * Check and award badges for authenticated user
 */
router.post('/check-and-award', BadgeController.checkAndAwardBadges);

export default router;
