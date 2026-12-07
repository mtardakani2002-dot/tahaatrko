import { Request, Response } from 'express';
import { validationResult } from 'express-validator';
import UserService from '../services/UserService';
import { asyncHandler, AppError } from '../middleware/errorHandler';
import { ApiResponse, PaginatedResponse } from '../types';

export class UserController {
  /**
   * Get user profile
   */
  getProfile = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const user = await UserService.getUserProfile(req.user.id);

    res.status(200).json({
      success: true,
      data: user,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Update user profile
   */
  updateProfile = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, error: errors.array() });
    }

    const { firstName, lastName, bio, gender, neighborhoodId } = req.body;

    const updatedUser = await UserService.updateUserProfile(req.user.id, {
      first_name: firstName,
      last_name: lastName,
      bio,
      gender,
      neighborhood_id: neighborhoodId,
    });

    res.status(200).json({
      success: true,
      message: 'Profile updated successfully',
      data: updatedUser,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get user skills
   */
  getUserSkills = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const skills = await UserService.getUserSkills(req.user.id);

    res.status(200).json({
      success: true,
      data: skills,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Add skill to user
   */
  addSkill = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, error: errors.array() });
    }

    const { skillId, proficiencyLevel, description, portfolioUrl } = req.body;

    const skill = await UserService.addUserSkill(req.user.id, skillId, proficiencyLevel, description, portfolioUrl);

    res.status(201).json({
      success: true,
      message: 'Skill added successfully',
      data: skill,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get coin balance
   */
  getCoinBalance = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const balance = await UserService.getCoinBalance(req.user.id);

    res.status(200).json({
      success: true,
      data: { balance },
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get transaction history
   */
  getTransactionHistory = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const page = parseInt(req.query.page as string) || 1;
    const limit = parseInt(req.query.limit as string) || 20;
    const offset = (page - 1) * limit;

    const { transactions, total } = await UserService.getTransactionHistory(req.user.id, limit, offset);

    res.status(200).json({
      success: true,
      data: transactions,
      pagination: {
        page,
        limit,
        total,
        pages: Math.ceil(total / limit),
      },
      timestamp: new Date(),
    } as PaginatedResponse<any>);
  });

  /**
   * Find nearby providers for a skill
   */
  findNearbyProviders = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { skillId, maxDistance, limit } = req.query;

    if (!skillId) {
      throw new AppError(400, 'Skill ID is required');
    }

    const providers = await UserService.findNearbyProviders(
      skillId as string,
      req.user.id,
      parseInt(maxDistance as string) || 5,
      parseInt(limit as string) || 20
    );

    res.status(200).json({
      success: true,
      data: providers,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get neighborhood users
   */
  getNeighborhoodUsers = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user || !req.user.neighborhood_id) {
      throw new AppError(400, 'User neighborhood not set');
    }

    const page = parseInt(req.query.page as string) || 1;
    const limit = parseInt(req.query.limit as string) || 20;
    const offset = (page - 1) * limit;

    const users = await UserService.getNeighborhoodUsers(req.user.neighborhood_id, limit, offset);

    res.status(200).json({
      success: true,
      data: users,
      pagination: {
        page,
        limit,
        total: users.length,
        pages: 1,
      },
      timestamp: new Date(),
    } as PaginatedResponse<any>);
  });
}

export default new UserController();
