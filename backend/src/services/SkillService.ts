import { query } from '../config/database';
import logger from '../config/logger';
import { AppError } from '../middleware/errorHandler';
import { Skill, SkillCategory } from '../types';

export class SkillService {
  /**
   * Get all skill categories
   */
  async getCategories(): Promise<SkillCategory[]> {
    try {
      const result = await query(
        `SELECT id, name_fa, name_en, description_fa, description_en, icon_url
         FROM skill_categories
         WHERE is_active = TRUE
         ORDER BY name_fa ASC`
      );

      return result.rows;
    } catch (error) {
      logger.error('Get categories error:', error);
      throw new AppError(500, 'Failed to fetch categories');
    }
  }

  /**
   * Get all skills
   */
  async getSkills(categoryId?: string): Promise<Skill[]> {
    try {
      let query_str = `SELECT id, category_id, name_fa, name_en, description_fa, description_en,
                        base_rate_per_hour, tool_cost_multiplier, requires_verification,
                        min_age, max_age, is_active
                 FROM skills
                 WHERE is_active = TRUE`;
      const params: any[] = [];

      if (categoryId) {
        query_str += ` AND category_id = $${params.length + 1}`;
        params.push(categoryId);
      }

      query_str += ` ORDER BY name_fa ASC`;

      const result = await query(query_str, params);
      return result.rows;
    } catch (error) {
      logger.error('Get skills error:', error);
      throw new AppError(500, 'Failed to fetch skills');
    }
  }

  /**
   * Search skills
   */
  async searchSkills(searchTerm: string, limit: number = 20): Promise<Skill[]> {
    try {
      const result = await query(
        `SELECT id, category_id, name_fa, name_en, description_fa, description_en,
                base_rate_per_hour, tool_cost_multiplier, requires_verification,
                min_age, max_age, is_active
         FROM skills
         WHERE is_active = TRUE
           AND (name_fa ILIKE $1 OR name_en ILIKE $1 OR description_fa ILIKE $1)
         LIMIT $2`,
        [`%${searchTerm}%`, limit]
      );

      return result.rows;
    } catch (error) {
      logger.error('Search skills error:', error);
      throw new AppError(500, 'Failed to search skills');
    }
  }

  /**
   * Get skill details
   */
  async getSkillDetails(skillId: string): Promise<any> {
    try {
      const result = await query(
        `SELECT s.*, c.name_fa as category_name_fa, c.name_en as category_name_en
         FROM skills s
         LEFT JOIN skill_categories c ON s.category_id = c.id
         WHERE s.id = $1 AND s.is_active = TRUE`,
        [skillId]
      );

      if (result.rows.length === 0) {
        throw new AppError(404, 'Skill not found');
      }

      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Get skill details error:', error);
      throw new AppError(500, 'Failed to fetch skill details');
    }
  }

  /**
   * Get top providers for a skill in neighborhood
   */
  async getTopProviders(skillId: string, neighborhoodId: string, limit: number = 10): Promise<any[]> {
    try {
      const result = await query(
        `SELECT 
          u.id, u.first_name, u.last_name, u.avatar_url,
          u.average_rating, u.total_ratings,
          us.proficiency_level, us.average_rating as skill_rating,
          COALESCE(us.custom_rate_per_hour, (s.base_rate_per_hour * us.proficiency_multiplier * s.tool_cost_multiplier)::INTEGER) as hourly_rate,
          us.total_swaps as completed_swaps
         FROM users u
         INNER JOIN user_skills us ON u.id = us.user_id
         INNER JOIN skills s ON us.skill_id = s.id
         WHERE s.id = $1
           AND u.neighborhood_id = $2
           AND us.is_active = TRUE
           AND us.is_verified = TRUE
           AND u.is_active = TRUE
         ORDER BY u.average_rating DESC, us.total_swaps DESC
         LIMIT $3`,
        [skillId, neighborhoodId, limit]
      );

      return result.rows;
    } catch (error) {
      logger.error('Get top providers error:', error);
      throw new AppError(500, 'Failed to fetch top providers');
    }
  }

  /**
   * Get neighborhood skill pricing
   */
  async getNeighborhoodPricing(neighborhoodId: string): Promise<any[]> {
    try {
      const result = await query(
        `SELECT nsp.*, s.name_fa, s.name_en, s.base_rate_per_hour
         FROM neighborhood_skill_pricing nsp
         JOIN skills s ON nsp.skill_id = s.id
         WHERE nsp.neighborhood_id = $1
         ORDER BY s.name_fa ASC`,
        [neighborhoodId]
      );

      return result.rows;
    } catch (error) {
      logger.error('Get neighborhood pricing error:', error);
      throw new AppError(500, 'Failed to fetch neighborhood pricing');
    }
  }

  /**
   * Get skill recommendations for user
   */
  async getRecommendedSkills(userId: string, limit: number = 10): Promise<any[]> {
    try {
      // Get user's neighborhood and existing skills
      const userResult = await query(
        'SELECT neighborhood_id FROM users WHERE id = $1',
        [userId]
      );

      if (userResult.rows.length === 0) {
        throw new AppError(404, 'User not found');
      }

      const neighborhoodId = userResult.rows[0].neighborhood_id;

      // Get user's existing skills
      const userSkillsResult = await query(
        'SELECT skill_id FROM user_skills WHERE user_id = $1',
        [userId]
      );

      const userSkillIds = userSkillsResult.rows.map((r: any) => r.skill_id);

      // Get top demanded skills in neighborhood that user doesn't have
      const result = await query(
        `SELECT s.*, COUNT(us.id) as provider_count
         FROM skills s
         LEFT JOIN user_skills us ON s.id = us.skill_id AND us.is_verified = TRUE
         WHERE s.id NOT IN (${userSkillIds.length > 0 ? userSkillIds.map(() => '$1').join(',') : 'NULL'})
           AND s.is_active = TRUE
         GROUP BY s.id
         ORDER BY provider_count DESC
         LIMIT $${userSkillIds.length + 1}`,
        [...userSkillIds, limit]
      );

      return result.rows;
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Get recommended skills error:', error);
      throw new AppError(500, 'Failed to fetch recommended skills');
    }
  }

  /**
   * Get skills by age group suitability
   */
  async getSkillsByAgeGroup(ageGroup: string): Promise<Skill[]> {
    try {
      const ageRanges: Record<string, [number, number]> = {
        child: [6, 12],
        teen: [13, 17],
        adult: [18, 65],
        elderly: [65, 120],
      };

      const [minAge, maxAge] = ageRanges[ageGroup] || [0, 120];

      const result = await query(
        `SELECT id, category_id, name_fa, name_en, description_fa, description_en,
                base_rate_per_hour, tool_cost_multiplier, requires_verification,
                min_age, max_age, is_active
         FROM skills
         WHERE is_active = TRUE
           AND (min_age IS NULL OR min_age <= $1)
           AND (max_age IS NULL OR max_age >= $2)
         ORDER BY name_fa ASC`,
        [minAge, maxAge]
      );

      return result.rows;
    } catch (error) {
      logger.error('Get skills by age group error:', error);
      throw new AppError(500, 'Failed to fetch skills by age group');
    }
  }
}

export default new SkillService();
