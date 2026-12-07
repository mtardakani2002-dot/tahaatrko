import { Request, Response } from 'express';
import { validationResult } from 'express-validator';
import SwapService from '../services/SwapService';
import { asyncHandler, AppError } from '../middleware/errorHandler';
import { ApiResponse, PaginatedResponse } from '../types';

export class SwapController {
  /**
   * Create swap proposal
   */
  createSwapProposal = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, error: errors.array() });
    }

    const { providerId, skillId, hours, description, proposedRate } = req.body;

    const swap = await SwapService.createSwapProposal(
      req.user.id,
      providerId,
      skillId,
      hours,
      description,
      proposedRate
    );

    res.status(201).json({
      success: true,
      message: 'Swap proposal created',
      data: swap,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Accept swap proposal
   */
  acceptSwap = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { swapId } = req.params;

    const swap = await SwapService.acceptSwapProposal(swapId, req.user.id);

    res.status(200).json({
      success: true,
      message: 'Swap proposal accepted',
      data: swap,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Reject swap proposal
   */
  rejectSwap = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { swapId } = req.params;
    const { reason } = req.body;

    await SwapService.rejectSwapProposal(swapId, req.user.id, reason);

    res.status(200).json({
      success: true,
      message: 'Swap proposal rejected',
      timestamp: new Date(),
    } as ApiResponse<null>);
  });

  /**
   * Complete swap
   */
  completeSwap = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { swapId } = req.params;

    const swap = await SwapService.completeSwap(swapId, req.user.id);

    res.status(200).json({
      success: true,
      message: 'Swap completed successfully',
      data: swap,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get swap history
   */
  getSwapHistory = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const page = parseInt(req.query.page as string) || 1;
    const limit = parseInt(req.query.limit as string) || 20;
    const offset = (page - 1) * limit;

    const swaps = await SwapService.getSwapHistory(req.user.id, limit, offset);

    res.status(200).json({
      success: true,
      data: swaps,
      pagination: {
        page,
        limit,
        total: swaps.length,
        pages: Math.ceil(swaps.length / limit),
      },
      timestamp: new Date(),
    } as PaginatedResponse<any>);
  });

  /**
   * Get pending swaps
   */
  getPendingSwaps = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const swaps = await SwapService.getPendingSwaps(req.user.id);

    res.status(200).json({
      success: true,
      data: swaps,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Propose alternative rate
   */
  proposeAlternateRate = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, error: errors.array() });
    }

    const { swapId } = req.params;
    const { rate } = req.body;

    const swap = await SwapService.proposeAlternateRate(swapId, req.user.id, rate);

    res.status(200).json({
      success: true,
      message: 'Alternative rate proposed',
      data: swap,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Calculate rate for a skill
   */
  calculateRate = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { skillId, providerId, hours } = req.query;

    if (!skillId || !providerId) {
      throw new AppError(400, 'skillId and providerId required');
    }

    const rate = await SwapService.calculateRate(
      skillId as string,
      providerId as string,
      req.user.neighborhood_id || '',
      parseInt(hours as string) || 1
    );

    res.status(200).json({
      success: true,
      data: { rate, hourly: rate / (parseInt(hours as string) || 1) },
      timestamp: new Date(),
    } as ApiResponse<any>);
  });
}

export default new SwapController();
