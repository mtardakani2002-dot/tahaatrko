import { Request, Response } from 'express';
import SkillService from '../services/SkillService';
import { asyncHandler, AppError } from '../middleware/errorHandler';
import { ApiResponse } from '../types';

export class SkillController {
  /**
   * Get all skill categories
   */
  getCategories = asyncHandler(async (req: Request, res: Response) => {
    const categories = await SkillService.getCategories();

    res.status(200).json({
      success: true,
      data: categories,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get all skills or by category
   */
  getSkills = asyncHandler(async (req: Request, res: Response) => {
    const { categoryId } = req.query;

    const skills = await SkillService.getSkills(categoryId as string);

    res.status(200).json({
      success: true,
      data: skills,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Search skills
   */
  searchSkills = asyncHandler(async (req: Request, res: Response) => {
    const { q, limit } = req.query;

    if (!q) {
      throw new AppError(400, 'Search query required');
    }

    const skills = await SkillService.searchSkills(
      q as string,
      parseInt(limit as string) || 20
    );

    res.status(200).json({
      success: true,
      data: skills,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get skill details
   */
  getSkillDetails = asyncHandler(async (req: Request, res: Response) => {
    const { skillId } = req.params;

    const skill = await SkillService.getSkillDetails(skillId);

    res.status(200).json({
      success: true,
      data: skill,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get top providers for a skill
   */
  getTopProviders = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user || !req.user.neighborhood_id) {
      throw new AppError(400, 'User neighborhood not set');
    }

    const { skillId, limit } = req.query;

    if (!skillId) {
      throw new AppError(400, 'Skill ID required');
    }

    const providers = await SkillService.getTopProviders(
      skillId as string,
      req.user.neighborhood_id,
      parseInt(limit as string) || 10
    );

    res.status(200).json({
      success: true,
      data: providers,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get neighborhood skill pricing
   */
  getNeighborhoodPricing = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user || !req.user.neighborhood_id) {
      throw new AppError(400, 'User neighborhood not set');
    }

    const pricing = await SkillService.getNeighborhoodPricing(req.user.neighborhood_id);

    res.status(200).json({
      success: true,
      data: pricing,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get skill recommendations for user
   */
  getRecommendations = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { limit } = req.query;

    const skills = await SkillService.getRecommendedSkills(
      req.user.id,
      parseInt(limit as string) || 10
    );

    res.status(200).json({
      success: true,
      data: skills,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get skills by age group
   */
  getByAgeGroup = asyncHandler(async (req: Request, res: Response) => {
    const { ageGroup } = req.query;

    if (!ageGroup) {
      throw new AppError(400, 'Age group required');
    }

    const skills = await SkillService.getSkillsByAgeGroup(ageGroup as string);

    res.status(200).json({
      success: true,
      data: skills,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });
}

export default new SkillController();
