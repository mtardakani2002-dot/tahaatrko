import { Request, Response } from 'express';
import DisputeService, { DisputeStatus, DisputeResolution } from '../services/DisputeService';
import { asyncHandler, AppError } from '../middleware/errorHandler';
import { ApiResponse } from '../types';

export class DisputeController {
  /**
   * Create dispute
   */
  createDispute = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { swapId, reason, description, evidenceUrls } = req.body;

    if (!swapId || !reason || !description) {
      throw new AppError(400, 'Swap ID, reason, and description required');
    }

    const dispute = await DisputeService.createDispute(
      swapId,
      req.user.id,
      reason,
      description,
      evidenceUrls
    );

    res.status(201).json({
      success: true,
      data: dispute,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get dispute details
   */
  getDispute = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { disputeId } = req.params;

    const dispute = await DisputeService.getDispute(disputeId, req.user.id);

    res.status(200).json({
      success: true,
      data: dispute,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get user's disputes
   */
  getUserDisputes = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { status, page, limit } = req.query;

    const disputes = await DisputeService.getUserDisputes(
      req.user.id,
      status as DisputeStatus,
      parseInt(page as string) || 1,
      parseInt(limit as string) || 20
    );

    res.status(200).json({
      success: true,
      data: disputes,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Resolve dispute (admin only)
   */
  resolveDispute = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    // Check if user is admin (can be extended with role-based auth)
    // For now, we'll assume any authenticated user can resolve if they have permission
    const { disputeId } = req.params;
    const { resolution, notes } = req.body;

    if (!resolution || !notes) {
      throw new AppError(400, 'Resolution and notes required');
    }

    if (!Object.values(DisputeResolution).includes(resolution)) {
      throw new AppError(400, 'Invalid resolution type');
    }

    const dispute = await DisputeService.resolveDispute(
      disputeId,
      req.user.id,
      resolution,
      notes
    );

    res.status(200).json({
      success: true,
      data: dispute,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Reject dispute
   */
  rejectDispute = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { disputeId } = req.params;
    const { reason } = req.body;

    if (!reason) {
      throw new AppError(400, 'Reason required');
    }

    const dispute = await DisputeService.rejectDispute(disputeId, reason);

    res.status(200).json({
      success: true,
      data: dispute,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Add evidence to dispute
   */
  addEvidence = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { disputeId } = req.params;
    const { evidenceUrls } = req.body;

    if (!evidenceUrls || !Array.isArray(evidenceUrls)) {
      throw new AppError(400, 'Evidence URLs array required');
    }

    await DisputeService.addEvidence(disputeId, req.user.id, evidenceUrls);

    res.status(200).json({
      success: true,
      message: 'Evidence added successfully',
      timestamp: new Date(),
    } as ApiResponse<any>);
  });
}

export default new DisputeController();
