import { Request, Response } from 'express';
import BadgeService from '../services/BadgeService';
import { asyncHandler, AppError } from '../middleware/errorHandler';
import { ApiResponse } from '../types';

export class BadgeController {
  /**
   * Get all badges
   */
  getAllBadges = asyncHandler(async (req: Request, res: Response) => {
    const badges = await BadgeService.getAllBadges();

    res.status(200).json({
      success: true,
      data: badges,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get user's badges
   */
  getUserBadges = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { userId } = req.params;

    // Users can only see their own badges or any user's badges if they provide userId
    // For security, we might want to check permissions here
    const badges = await BadgeService.getUserBadges(userId || req.user.id);

    res.status(200).json({
      success: true,
      data: badges,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get authenticated user's badges
   */
  getMyBadges = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const badges = await BadgeService.getUserBadges(req.user.id);

    res.status(200).json({
      success: true,
      data: badges,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get badge details
   */
  getBadgeDetails = asyncHandler(async (req: Request, res: Response) => {
    const { badgeId } = req.params;

    const badge = await BadgeService.getBadgeDetails(badgeId);

    res.status(200).json({
      success: true,
      data: badge,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get badges by type
   */
  getBadgesByType = asyncHandler(async (req: Request, res: Response) => {
    const { type } = req.params;

    const badges = await BadgeService.getBadgesByType(type);

    res.status(200).json({
      success: true,
      data: badges,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get leaderboard
   */
  getLeaderboard = asyncHandler(async (req: Request, res: Response) => {
    const { limit } = req.query;

    const leaderboard = await BadgeService.getLeaderboard(
      parseInt(limit as string) || 20
    );

    res.status(200).json({
      success: true,
      data: leaderboard,
      count: leaderboard.length,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get user's badge progress
   */
  getUserBadgeProgress = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { userId } = req.params;

    const progress = await BadgeService.getUserBadgeProgress(
      userId || req.user.id
    );

    res.status(200).json({
      success: true,
      data: progress,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get authenticated user's badge progress
   */
  getMyBadgeProgress = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const progress = await BadgeService.getUserBadgeProgress(req.user.id);

    res.status(200).json({
      success: true,
      data: progress,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Check and award badges (called after swap completion or rating submission)
   */
  checkAndAwardBadges = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const awardedBadges = await BadgeService.checkAndAwardBadges(req.user.id);

    res.status(200).json({
      success: true,
      data: awardedBadges,
      message: `${awardedBadges.length} badge(s) awarded`,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });
}

export default new BadgeController();
