import { query } from '../config/database';
import logger from '../config/logger';
import { AppError } from '../middleware/errorHandler';
import { v4 as uuidv4 } from 'uuid';

export enum BadgeType {
  MILESTONE = 'milestone',
  SKILL = 'skill',
  RATING = 'rating',
  COMMUNITY = 'community',
  ACHIEVEMENT = 'achievement',
}

export interface Badge {
  id: string;
  name_fa: string;
  name_en: string;
  description_fa: string;
  description_en: string;
  icon_url: string;
  badge_type: BadgeType;
  requirement: string;
  rarity: 'common' | 'rare' | 'epic' | 'legendary';
  is_active: boolean;
}

export interface UserBadge {
  id: string;
  user_id: string;
  badge_id: string;
  earned_at: Date;
}

export class BadgeService {
  /**
   * Get all badges
   */
  async getAllBadges(): Promise<Badge[]> {
    try {
      const result = await query(
        `SELECT * FROM badges WHERE is_active = TRUE ORDER BY rarity DESC, name_fa ASC`
      );
      return result.rows;
    } catch (error) {
      logger.error('Get all badges error:', error);
      throw new AppError(500, 'Failed to fetch badges');
    }
  }

  /**
   * Get user's earned badges
   */
  async getUserBadges(userId: string): Promise<any[]> {
    try {
      const result = await query(
        `SELECT b.*, ub.earned_at
         FROM user_badges ub
         JOIN badges b ON ub.badge_id = b.id
         WHERE ub.user_id = $1
         ORDER BY ub.earned_at DESC`,
        [userId]
      );
      return result.rows;
    } catch (error) {
      logger.error('Get user badges error:', error);
      throw new AppError(500, 'Failed to fetch user badges');
    }
  }

  /**
   * Check and award badges for user
   */
  async checkAndAwardBadges(userId: string): Promise<UserBadge[]> {
    try {
      const awardedBadges: UserBadge[] = [];

      // Get user data
      const userResult = await query(
        `SELECT u.*, 
                COUNT(DISTINCT s.id) as total_swaps,
                AVG(r.rating) as average_rating,
                COUNT(DISTINCT us.skill_id) as skill_count
         FROM users u
         LEFT JOIN swaps s ON (u.id = s.requester_id OR u.id = s.provider_id) AND s.status = 'completed'
         LEFT JOIN ratings r ON (r.rater_id = u.id OR r.rated_user_id = u.id)
         LEFT JOIN user_skills us ON u.id = us.user_id AND us.is_verified = TRUE
         WHERE u.id = $1
         GROUP BY u.id`,
        [userId]
      );

      if (userResult.rows.length === 0) {
        throw new AppError(404, 'User not found');
      }

      const user = userResult.rows[0];

      // Define badge conditions
      const badgeConditions = [
        {
          name: 'First Swap',
          condition: user.total_swaps >= 1,
          query: "SELECT id FROM badges WHERE name_fa = 'اولین تبادل' LIMIT 1",
        },
        {
          name: 'Swap Master',
          condition: user.total_swaps >= 10,
          query: "SELECT id FROM badges WHERE name_fa = 'استاد تبادل' LIMIT 1",
        },
        {
          name: 'Swap Legend',
          condition: user.total_swaps >= 50,
          query: "SELECT id FROM badges WHERE name_fa = 'افسانه تبادل' LIMIT 1",
        },
        {
          name: 'Five Star',
          condition: user.average_rating >= 4.5,
          query: "SELECT id FROM badges WHERE name_fa = 'پنج ستاره' LIMIT 1",
        },
        {
          name: 'Skill Master',
          condition: user.skill_count >= 5,
          query: "SELECT id FROM badges WHERE name_fa = 'استاد مهارت' LIMIT 1",
        },
        {
          name: 'Community Helper',
          condition: user.total_swaps >= 20,
          query: "SELECT id FROM badges WHERE name_fa = 'یاری دهنده جامعه' LIMIT 1",
        },
      ];

      // Check each condition
      for (const badgeCondition of badgeConditions) {
        if (badgeCondition.condition) {
          const badgeResult = await query(badgeCondition.query);

          if (badgeResult.rows.length > 0) {
            const badgeId = badgeResult.rows[0].id;

            // Check if user already has this badge
            const existingBadge = await query(
              'SELECT * FROM user_badges WHERE user_id = $1 AND badge_id = $2',
              [userId, badgeId]
            );

            if (existingBadge.rows.length === 0) {
              // Award badge
              const userBadgeId = uuidv4();
              const awardResult = await query(
                `INSERT INTO user_badges (id, user_id, badge_id, earned_at)
                 VALUES ($1, $2, $3, NOW())
                 RETURNING *`,
                [userBadgeId, userId, badgeId]
              );

              awardedBadges.push(awardResult.rows[0]);
              logger.info(`Badge awarded to user ${userId}: ${badgeCondition.name}`);
            }
          }
        }
      }

      return awardedBadges;
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Check and award badges error:', error);
      throw new AppError(500, 'Failed to check and award badges');
    }
  }

  /**
   * Get badge details
   */
  async getBadgeDetails(badgeId: string): Promise<Badge> {
    try {
      const result = await query(
        'SELECT * FROM badges WHERE id = $1',
        [badgeId]
      );

      if (result.rows.length === 0) {
        throw new AppError(404, 'Badge not found');
      }

      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Get badge details error:', error);
      throw new AppError(500, 'Failed to fetch badge details');
    }
  }

  /**
   * Get badges by type
   */
  async getBadgesByType(badgeType: BadgeType): Promise<Badge[]> {
    try {
      const result = await query(
        `SELECT * FROM badges WHERE badge_type = $1 AND is_active = TRUE
         ORDER BY rarity DESC, name_fa ASC`,
        [badgeType]
      );
      return result.rows;
    } catch (error) {
      logger.error('Get badges by type error:', error);
      throw new AppError(500, 'Failed to fetch badges by type');
    }
  }

  /**
   * Get leaderboard by badges
   */
  async getLeaderboard(limit: number = 20): Promise<any[]> {
    try {
      const result = await query(
        `SELECT u.id, u.first_name, u.last_name, u.avatar_url, u.average_rating,
                COUNT(ub.badge_id) as badge_count,
                COUNT(DISTINCT s.id) as swap_count
         FROM users u
         LEFT JOIN user_badges ub ON u.id = ub.user_id
         LEFT JOIN swaps s ON (u.id = s.requester_id OR u.id = s.provider_id) AND s.status = 'completed'
         WHERE u.is_active = TRUE
         GROUP BY u.id
         ORDER BY badge_count DESC, swap_count DESC, u.average_rating DESC
         LIMIT $1`,
        [limit]
      );
      return result.rows;
    } catch (error) {
      logger.error('Get leaderboard error:', error);
      throw new AppError(500, 'Failed to fetch leaderboard');
    }
  }

  /**
   * Get user's progress towards badges
   */
  async getUserBadgeProgress(userId: string): Promise<any[]> {
    try {
      const userResult = await query(
        `SELECT u.*, 
                COUNT(DISTINCT CASE WHEN s.status = 'completed' THEN s.id END) as total_swaps,
                AVG(r.rating) as average_rating,
                COUNT(DISTINCT us.skill_id) as skill_count
         FROM users u
         LEFT JOIN swaps s ON (u.id = s.requester_id OR u.id = s.provider_id)
         LEFT JOIN ratings r ON (r.rater_id = u.id OR r.rated_user_id = u.id)
         LEFT JOIN user_skills us ON u.id = us.user_id AND us.is_verified = TRUE
         WHERE u.id = $1
         GROUP BY u.id`,
        [userId]
      );

      if (userResult.rows.length === 0) {
        throw new AppError(404, 'User not found');
      }

      const user = userResult.rows[0];

      // Get all badges and check progress
      const badgesResult = await query(
        'SELECT * FROM badges WHERE is_active = TRUE ORDER BY rarity DESC'
      );

      const progress = badgesResult.rows.map((badge: any) => {
        let progress = 0;
        let requirement = 0;
        let earned = false;

        // Parse requirement and calculate progress
        if (badge.name_fa.includes('اولین')) {
          requirement = 1;
          progress = user.total_swaps;
        } else if (badge.name_fa.includes('استاد تبادل')) {
          requirement = 10;
          progress = user.total_swaps;
        } else if (badge.name_fa.includes('افسانه')) {
          requirement = 50;
          progress = user.total_swaps;
        } else if (badge.name_fa.includes('ستاره')) {
          requirement = 4.5;
          progress = user.average_rating || 0;
        } else if (badge.name_fa.includes('استاد مهارت')) {
          requirement = 5;
          progress = user.skill_count;
        }

        const percentage = Math.min(100, Math.round((progress / requirement) * 100));

        return {
          badge_id: badge.id,
          badge_name_fa: badge.name_fa,
          badge_name_en: badge.name_en,
          progress,
          requirement,
          percentage,
          earned: progress >= requirement,
        };
      });

      return progress;
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Get user badge progress error:', error);
      throw new AppError(500, 'Failed to fetch badge progress');
    }
  }
}

export default new BadgeService();
