import { Request, Response } from 'express';
import { validationResult } from 'express-validator';
import RatingService from '../services/RatingService';
import { asyncHandler, AppError } from '../middleware/errorHandler';
import { ApiResponse, PaginatedResponse } from '../types';

export class RatingController {
  /**
   * Submit rating for a swap
   */
  submitRating = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, error: errors.array() });
    }

    const { swapId, ratedUserId, rating, comment, skillId } = req.body;

    // Check if user can rate this swap
    const canRate = await RatingService.canRateSwap(swapId, req.user.id);
    if (!canRate) {
      throw new AppError(403, 'Cannot rate this swap');
    }

    const ratingRecord = await RatingService.submitRating(
      swapId,
      req.user.id,
      ratedUserId,
      rating,
      comment,
      skillId
    );

    res.status(201).json({
      success: true,
      message: 'Rating submitted successfully',
      data: ratingRecord,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get ratings for a user
   */
  getUserRatings = asyncHandler(async (req: Request, res: Response) => {
    const { userId } = req.params;
    const page = parseInt(req.query.page as string) || 1;
    const limit = parseInt(req.query.limit as string) || 20;
    const offset = (page - 1) * limit;

    const ratings = await RatingService.getUserRatings(userId, limit, offset);

    res.status(200).json({
      success: true,
      data: ratings,
      pagination: {
        page,
        limit,
        total: ratings.length,
      },
      timestamp: new Date(),
    } as PaginatedResponse<any>);
  });

  /**
   * Get ratings for a specific skill
   */
  getSkillRatings = asyncHandler(async (req: Request, res: Response) => {
    const { userId, skillId } = req.params;
    const limit = parseInt(req.query.limit as string) || 10;

    const ratings = await RatingService.getSkillRatings(userId, skillId, limit);

    res.status(200).json({
      success: true,
      data: ratings,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get rating distribution for user
   */
  getRatingDistribution = asyncHandler(async (req: Request, res: Response) => {
    const { userId } = req.params;

    const distribution = await RatingService.getRatingDistribution(userId);

    res.status(200).json({
      success: true,
      data: distribution,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });
}

export default new RatingController();
