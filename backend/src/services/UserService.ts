import { query } from '../config/database';
import logger from '../config/logger';
import { AppError } from '../middleware/errorHandler';
import { User, UserSkill, Transaction } from '../types';

export class UserService {
  /**
   * Get user profile
   */
  async getUserProfile(userId: string): Promise<User> {
    try {
      const result = await query(
        `SELECT id, mobile_number, first_name, last_name, is_verified, is_active,
                birth_date, gender, age_group, avatar_url, bio, neighborhood_id,
                coin_balance, average_rating, total_ratings, trust_score,
                total_swaps_given, total_swaps_received, id_verified, created_at, updated_at
         FROM users WHERE id = $1 AND deleted_at IS NULL`,
        [userId]
      );

      if (result.rows.length === 0) {
        throw new AppError(404, 'User not found');
      }

      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Get user profile error:', error);
      throw new AppError(500, 'Failed to fetch user profile');
    }
  }

  /**
   * Update user profile
   */
  async updateUserProfile(userId: string, updates: Partial<User>): Promise<User> {
    try {
      const allowedFields = ['first_name', 'last_name', 'bio', 'avatar_url', 'gender', 'neighborhood_id'];
      const updateFields: string[] = [];
      const values: any[] = [];
      let paramCount = 1;

      for (const [key, value] of Object.entries(updates)) {
        if (allowedFields.includes(key) && value !== undefined) {
          updateFields.push(`${key} = $${paramCount}`);
          values.push(value);
          paramCount++;
        }
      }

      if (updateFields.length === 0) {
        return this.getUserProfile(userId);
      }

      values.push(userId);

      const result = await query(
        `UPDATE users SET ${updateFields.join(', ')}, updated_at = NOW()
         WHERE id = $${paramCount} RETURNING *`,
        values
      );

      logger.info(`User profile updated: ${userId}`);
      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Update user profile error:', error);
      throw new AppError(500, 'Failed to update user profile');
    }
  }

  /**
   * Get user skills
   */
  async getUserSkills(userId: string): Promise<UserSkill[]> {
    try {
      const result = await query(
        `SELECT us.*, s.name_fa, s.name_en, s.base_rate_per_hour, s.tool_cost_multiplier
         FROM user_skills us
         JOIN skills s ON us.skill_id = s.id
         WHERE us.user_id = $1 AND us.is_active = TRUE
         ORDER BY us.created_at DESC`,
        [userId]
      );

      return result.rows;
    } catch (error) {
      logger.error('Get user skills error:', error);
      throw new AppError(500, 'Failed to fetch user skills');
    }
  }

  /**
   * Add skill to user
   */
  async addUserSkill(userId: string, skillId: string, proficiencyLevel: string, description?: string, portfolioUrl?: string): Promise<UserSkill> {
    try {
      const proficiencyMultipliers: Record<string, number> = {
        apprentice: 0.7,
        intermediate: 1.0,
        master: 1.3,
        grandmaster: 1.5,
      };

      const multiplier = proficiencyMultipliers[proficiencyLevel] || 1.0;

      const result = await query(
        `INSERT INTO user_skills (
          id, user_id, skill_id, proficiency_level, proficiency_multiplier,
          description, portfolio_url, is_active
        ) VALUES (gen_random_uuid(), $1, $2, $3, $4, $5, $6, TRUE)
         RETURNING *`,
        [userId, skillId, proficiencyLevel, multiplier, description, portfolioUrl]
      );

      logger.info(`Skill added to user: ${userId} - ${skillId}`);
      return result.rows[0];
    } catch (error) {
      if (error instanceof Error && error.message.includes('unique')) {
        throw new AppError(400, 'User already has this skill');
      }
      logger.error('Add user skill error:', error);
      throw new AppError(500, 'Failed to add skill');
    }
  }

  /**
   * Get user coin balance
   */
  async getCoinBalance(userId: string): Promise<number> {
    try {
      const result = await query(
        'SELECT coin_balance FROM users WHERE id = $1',
        [userId]
      );

      if (result.rows.length === 0) {
        throw new AppError(404, 'User not found');
      }

      return result.rows[0].coin_balance;
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Get coin balance error:', error);
      throw new AppError(500, 'Failed to fetch coin balance');
    }
  }

  /**
   * Get transaction history
   */
  async getTransactionHistory(userId: string, limit: number = 50, offset: number = 0): Promise<{ transactions: Transaction[]; total: number }> {
    try {
      // Get total count
      const countResult = await query(
        `SELECT COUNT(*) as total FROM transactions
         WHERE (from_user_id = $1 OR to_user_id = $1)`,
        [userId]
      );

      const total = countResult.rows[0].total;

      // Get transactions
      const result = await query(
        `SELECT * FROM transactions
         WHERE (from_user_id = $1 OR to_user_id = $1)
         ORDER BY created_at DESC
         LIMIT $2 OFFSET $3`,
        [userId, limit, offset]
      );

      return {
        transactions: result.rows,
        total,
      };
    } catch (error) {
      logger.error('Get transaction history error:', error);
      throw new AppError(500, 'Failed to fetch transaction history');
    }
  }

  /**
   * Search nearby users with a skill
   */
  async findNearbyProviders(skillId: string, userId: string, maxDistanceKm: number = 5, limit: number = 20): Promise<any[]> {
    try {
      // First get user's location
      const userResult = await query(
        'SELECT location FROM users WHERE id = $1',
        [userId]
      );

      if (userResult.rows.length === 0) {
        throw new AppError(404, 'User not found');
      }

      const userLocation = userResult.rows[0].location;

      // Find nearby providers
      const result = await query(
        `SELECT 
          u.id, u.first_name, u.last_name, u.avatar_url,
          u.average_rating, u.total_ratings,
          us.proficiency_level, us.average_rating as skill_rating,
          s.base_rate_per_hour, s.tool_cost_multiplier,
          COALESCE(us.custom_rate_per_hour, (s.base_rate_per_hour * us.proficiency_multiplier * s.tool_cost_multiplier)::INTEGER) as hourly_rate,
          ST_Distance(u.location, $3) / 1000 as distance_km
         FROM users u
         INNER JOIN user_skills us ON u.id = us.user_id
         INNER JOIN skills s ON us.skill_id = s.id
         WHERE us.skill_id = $1
           AND u.id != $2
           AND us.is_active = TRUE
           AND us.is_verified = TRUE
           AND u.is_active = TRUE
           AND u.deleted_at IS NULL
           AND ST_DWithin(u.location, $3, $4 * 1000)
         ORDER BY distance_km ASC, u.average_rating DESC
         LIMIT $5`,
        [skillId, userId, userLocation, maxDistanceKm, limit]
      );

      return result.rows;
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Find nearby providers error:', error);
      throw new AppError(500, 'Failed to find nearby providers');
    }
  }

  /**
   * Get user neighborhoods (for filtering)
   */
  async getNeighborhoodUsers(neighborhoodId: string, limit: number = 100, offset: number = 0): Promise<any[]> {
    try {
      const result = await query(
        `SELECT u.id, u.first_name, u.last_name, u.avatar_url,
                u.average_rating, u.total_ratings, u.coin_balance,
                COUNT(us.id) as skill_count
         FROM users u
         LEFT JOIN user_skills us ON u.id = us.user_id AND us.is_active = TRUE
         WHERE u.neighborhood_id = $1
           AND u.is_active = TRUE
           AND u.deleted_at IS NULL
         GROUP BY u.id
         ORDER BY u.average_rating DESC
         LIMIT $2 OFFSET $3`,
        [neighborhoodId, limit, offset]
      );

      return result.rows;
    } catch (error) {
      logger.error('Get neighborhood users error:', error);
      throw new AppError(500, 'Failed to fetch neighborhood users');
    }
  }
}

export default new UserService();
