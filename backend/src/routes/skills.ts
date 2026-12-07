import { Router } from 'express';
import SkillController from '../controllers/SkillController';
import { authenticate } from '../middleware/auth';

const router = Router();

/**
 * GET /skills/categories
 * Get all skill categories
 */
router.get('/categories', SkillController.getCategories);

/**
 * GET /skills/search
 * Search skills
 */
router.get('/search', SkillController.searchSkills);

/**
 * GET /skills
 * Get all skills or by category
 */
router.get('/', SkillController.getSkills);

/**
 * GET /skills/:skillId
 * Get skill details
 */
router.get('/:skillId', SkillController.getSkillDetails);

/**
 * GET /skills/:skillId/providers
 * Get top providers for a skill (requires auth)
 */
router.get('/:skillId/providers', authenticate, SkillController.getTopProviders);

/**
 * GET /skills/neighborhood/pricing
 * Get neighborhood skill pricing (requires auth)
 */
router.get('/neighborhood/pricing', authenticate, SkillController.getNeighborhoodPricing);

/**
 * GET /skills/recommendations/for-user
 * Get skill recommendations (requires auth)
 */
router.get('/recommendations/for-user', authenticate, SkillController.getRecommendations);

/**
 * GET /skills/age-group/:ageGroup
 * Get skills by age group
 */
router.get('/age-group/:ageGroup', SkillController.getByAgeGroup);

export default router;
