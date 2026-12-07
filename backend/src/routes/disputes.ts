import { Router } from 'express';
import DisputeController from '../controllers/DisputeController';
import { authenticate } from '../middleware/auth';

const router = Router();

// All routes require authentication
router.use(authenticate);

/**
 * POST /disputes
 * Create dispute
 */
router.post('/', DisputeController.createDispute);

/**
 * GET /disputes
 * Get user's disputes
 */
router.get('/', DisputeController.getUserDisputes);

/**
 * GET /disputes/:disputeId
 * Get dispute details
 */
router.get('/:disputeId', DisputeController.getDispute);

/**
 * POST /disputes/:disputeId/resolve
 * Resolve dispute (admin)
 */
router.post('/:disputeId/resolve', DisputeController.resolveDispute);

/**
 * POST /disputes/:disputeId/reject
 * Reject dispute
 */
router.post('/:disputeId/reject', DisputeController.rejectDispute);

/**
 * POST /disputes/:disputeId/evidence
 * Add evidence to dispute
 */
router.post('/:disputeId/evidence', DisputeController.addEvidence);

export default router;
