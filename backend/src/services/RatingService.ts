import { query } from '../config/database';
import logger from '../config/logger';
import { AppError } from '../middleware/errorHandler';
import { Rating } from '../types';

export class RatingService {
  /**
   * Submit rating after swap completion
   */
  async submitRating(
    swapId: string,
    raterId: string,
    ratedUserId: string,
    rating: number,
    comment?: string,
    skillId?: string
  ): Promise<Rating> {
    try {
      // Validate rating between 1-5
      if (rating < 1 || rating > 5) {
        throw new AppError(400, 'Rating must be between 1 and 5');
      }

      // Check if swap exists and is completed
      const swapResult = await query(
        'SELECT * FROM swaps WHERE id = $1 AND status = $2',
        [swapId, 'completed']
      );

      if (swapResult.rows.length === 0) {
        throw new AppError(404, 'Swap not found or not completed');
      }

      // Check if already rated
      const existingRating = await query(
        'SELECT * FROM ratings WHERE swap_id = $1 AND rater_id = $2',
        [swapId, raterId]
      );

      if (existingRating.rows.length > 0) {
        throw new AppError(400, 'Already rated this swap');
      }

      // Insert rating
      const result = await query(
        `INSERT INTO ratings (
          id, swap_id, rater_id, rated_user_id, skill_id, rating, comment, created_at
        ) VALUES (gen_random_uuid(), $1, $2, $3, $4, $5, $6, NOW())
         RETURNING *`,
        [swapId, raterId, ratedUserId, skillId, rating, comment]
      );

      const newRating = result.rows[0];

      // Update user average rating
      await this.updateUserRatingStats(ratedUserId);

      // Update skill rating if provided
      if (skillId) {
        await this.updateSkillRatingStats(ratedUserId, skillId);
      }

      logger.info(`Rating submitted: ${newRating.id}`);
      return newRating;
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Submit rating error:', error);
      throw new AppError(500, 'Failed to submit rating');
    }
  }

  /**
   * Update user average rating
   */
  private async updateUserRatingStats(userId: string): Promise<void> {
    try {
      const result = await query(
        `SELECT 
          ROUND(AVG(rating)::numeric, 2) as average_rating,
          COUNT(*) as total_ratings
         FROM ratings WHERE rated_user_id = $1`,
        [userId]
      );

      const { average_rating, total_ratings } = result.rows[0];

      await query(
        `UPDATE users 
         SET average_rating = $1, total_ratings = $2, updated_at = NOW()
         WHERE id = $3`,
        [average_rating || 0, total_ratings || 0, userId]
      );
    } catch (error) {
      logger.error('Update user rating stats error:', error);
    }
  }

  /**
   * Update skill rating stats
   */
  private async updateSkillRatingStats(userId: string, skillId: string): Promise<void> {
    try {
      const result = await query(
        `SELECT 
          ROUND(AVG(r.rating)::numeric, 2) as average_rating,
          COUNT(*) as total_ratings
         FROM ratings r
         WHERE r.rated_user_id = $1 AND r.skill_id = $2`,
        [userId, skillId]
      );

      const { average_rating, total_ratings } = result.rows[0];

      await query(
        `UPDATE user_skills 
         SET average_rating = $1, total_ratings = $2, updated_at = NOW()
         WHERE user_id = $3 AND skill_id = $4`,
        [average_rating || 0, total_ratings || 0, userId, skillId]
      );
    } catch (error) {
      logger.error('Update skill rating stats error:', error);
    }
  }

  /**
   * Get ratings for a user
   */
  async getUserRatings(userId: string, limit: number = 20, offset: number = 0): Promise<any[]> {
    try {
      const result = await query(
        `SELECT 
          r.*,
          u.first_name as rater_name,
          u.avatar_url as rater_avatar,
          s.name_fa as skill_name_fa
         FROM ratings r
         LEFT JOIN users u ON r.rater_id = u.id
         LEFT JOIN skills s ON r.skill_id = s.id
         WHERE r.rated_user_id = $1
         ORDER BY r.created_at DESC
         LIMIT $2 OFFSET $3`,
        [userId, limit, offset]
      );

      return result.rows;
    } catch (error) {
      logger.error('Get user ratings error:', error);
      throw new AppError(500, 'Failed to fetch ratings');
    }
  }

  /**
   * Get ratings for a specific skill
   */
  async getSkillRatings(userId: string, skillId: string, limit: number = 10): Promise<any[]> {
    try {
      const result = await query(
        `SELECT 
          r.*,
          u.first_name as rater_name,
          u.avatar_url as rater_avatar
         FROM ratings r
         LEFT JOIN users u ON r.rater_id = u.id
         WHERE r.rated_user_id = $1 AND r.skill_id = $2
         ORDER BY r.created_at DESC
         LIMIT $3`,
        [userId, skillId, limit]
      );

      return result.rows;
    } catch (error) {
      logger.error('Get skill ratings error:', error);
      throw new AppError(500, 'Failed to fetch skill ratings');
    }
  }

  /**
   * Get rating distribution for user
   */
  async getRatingDistribution(userId: string): Promise<any> {
    try {
      const result = await query(
        `SELECT 
          rating,
          COUNT(*) as count
         FROM ratings
         WHERE rated_user_id = $1
         GROUP BY rating
         ORDER BY rating DESC`,
        [userId]
      );

      const distribution = {
        5: 0,
        4: 0,
        3: 0,
        2: 0,
        1: 0,
      };

      result.rows.forEach((row: any) => {
        distribution[row.rating as keyof typeof distribution] = row.count;
      });

      return distribution;
    } catch (error) {
      logger.error('Get rating distribution error:', error);
      throw new AppError(500, 'Failed to fetch rating distribution');
    }
  }

  /**
   * Check if user can rate another user for a swap
   */
  async canRateSwap(swapId: string, raterId: string): Promise<boolean> {
    try {
      const result = await query(
        `SELECT * FROM swaps 
         WHERE id = $1 
         AND status = $2
         AND (requester_id = $3 OR provider_id = $3)`,
        [swapId, 'completed', raterId]
      );

      return result.rows.length > 0;
    } catch (error) {
      logger.error('Check can rate swap error:', error);
      return false;
    }
  }
}

export default new RatingService();
