import { Router } from 'express';
import { body } from 'express-validator';
import SwapController from '../controllers/SwapController';
import { authenticate } from '../middleware/auth';

const router = Router();

// All routes require authentication
router.use(authenticate);

/**
 * POST /swaps
 * Create new swap proposal
 */
router.post(
  '/',
  [
    body('providerId').isUUID().notEmpty(),
    body('skillId').isUUID().notEmpty(),
    body('hours').isFloat({ min: 0.5 }).toFloat(),
    body('description').trim().optional(),
    body('proposedRate').isFloat({ min: 0 }).toFloat().optional(),
  ],
  SwapController.createSwapProposal
);

/**
 * POST /swaps/:swapId/accept
 * Accept swap proposal
 */
router.post('/:swapId/accept', SwapController.acceptSwap);

/**
 * POST /swaps/:swapId/reject
 * Reject swap proposal
 */
router.post(
  '/:swapId/reject',
  [body('reason').trim().optional()],
  SwapController.rejectSwap
);

/**
 * POST /swaps/:swapId/complete
 * Complete swap and settle coins
 */
router.post('/:swapId/complete', SwapController.completeSwap);

/**
 * GET /swaps/history
 * Get swap history (paginated)
 */
router.get('/history', SwapController.getSwapHistory);

/**
 * GET /swaps/pending
 * Get pending swaps
 */
router.get('/pending', SwapController.getPendingSwaps);

/**
 * POST /swaps/:swapId/rate
 * Propose alternative rate
 */
router.post(
  '/:swapId/rate',
  [body('rate').isFloat({ min: 0 }).toFloat()],
  SwapController.proposeAlternateRate
);

/**
 * GET /swaps/calculate-rate
 * Calculate rate for a skill
 */
router.get('/calculate-rate', SwapController.calculateRate);

export default router;
