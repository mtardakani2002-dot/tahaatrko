import { query } from '../config/database';
import logger from '../config/logger';
import { AppError } from '../middleware/errorHandler';
import { Swap, Transaction } from '../types';

export class SwapService {
  /**
   * Calculate hourly rate based on skill, proficiency, demand, and ratings
   * Formula: (baseRate × proficiencyMultiplier × toolMultiplier) × (1 + demandFactor) × ratingMultiplier
   */
  async calculateRate(
    skillId: string,
    providerId: string,
    neighborhoodId: string,
    hours: number = 1
  ): Promise<number> {
    try {
      const result = await query(
        `SELECT 
          s.base_rate_per_hour,
          s.tool_cost_multiplier,
          us.proficiency_multiplier,
          COALESCE(nsp.demand_factor, 0) as demand_factor,
          COALESCE(u.average_rating, 0) as rating,
          us.custom_rate_per_hour
         FROM skills s
         LEFT JOIN user_skills us ON s.id = us.skill_id AND us.user_id = $1
         LEFT JOIN neighborhood_skill_pricing nsp ON s.id = nsp.skill_id AND nsp.neighborhood_id = $2
         LEFT JOIN users u ON u.id = $1
         WHERE s.id = $3`,
        [providerId, neighborhoodId, skillId]
      );

      if (result.rows.length === 0) {
        throw new AppError(404, 'Skill or provider not found');
      }

      const row = result.rows[0];

      // If custom rate is set, use it
      if (row.custom_rate_per_hour) {
        return row.custom_rate_per_hour * hours;
      }

      // Calculate based on formula
      const baseRate = row.base_rate_per_hour || 10;
      const proficiencyMultiplier = row.proficiency_multiplier || 1.0;
      const toolMultiplier = row.tool_cost_multiplier || 1.0;
      const demandFactor = row.demand_factor || 0;

      // Rating multiplier: 0.8 to 1.5 based on rating (0-5 stars)
      const ratingMultiplier = 0.8 + (row.rating / 5) * 0.7;

      const hourlyRate = Math.round(
        (baseRate * proficiencyMultiplier * toolMultiplier) * (1 + demandFactor) * ratingMultiplier
      );

      return hourlyRate * hours;
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Calculate rate error:', error);
      throw new AppError(500, 'Failed to calculate rate');
    }
  }

  /**
   * Create swap proposal
   */
  async createSwapProposal(
    requesterId: string,
    providerId: string,
    skillId: string,
    hours: number,
    description?: string,
    proposedRate?: number
  ): Promise<Swap> {
    try {
      // Get requester's neighborhood
      const requesterResult = await query(
        'SELECT neighborhood_id FROM users WHERE id = $1',
        [requesterId]
      );

      if (requesterResult.rows.length === 0) {
        throw new AppError(404, 'Requester not found');
      }

      const neighborhoodId = requesterResult.rows[0].neighborhood_id;

      // Calculate rate if not provided
      const rate = proposedRate || (await this.calculateRate(skillId, providerId, neighborhoodId, hours));

      const result = await query(
        `INSERT INTO swaps (
          id, requester_id, provider_id, skill_id, hours, proposed_rate,
          total_coins, description, status, created_at, updated_at
        ) VALUES (gen_random_uuid(), $1, $2, $3, $4, $5, $6, $7, 'pending', NOW(), NOW())
         RETURNING *`,
        [requesterId, providerId, skillId, hours, rate / hours, rate, description]
      );

      logger.info(`Swap proposal created: ${result.rows[0].id}`);
      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Create swap proposal error:', error);
      throw new AppError(500, 'Failed to create swap proposal');
    }
  }

  /**
   * Accept swap proposal
   */
  async acceptSwapProposal(swapId: string, providerId: string): Promise<Swap> {
    try {
      const swapResult = await query(
        'SELECT * FROM swaps WHERE id = $1 AND provider_id = $2 AND status = $3',
        [swapId, providerId, 'pending']
      );

      if (swapResult.rows.length === 0) {
        throw new AppError(404, 'Swap not found or already processed');
      }

      const swap = swapResult.rows[0];

      // Check requester's balance (can go negative up to limit)
      const userResult = await query(
        'SELECT coin_balance FROM users WHERE id = $1',
        [swap.requester_id]
      );

      const balance = userResult.rows[0].coin_balance;
      const newBalance = balance - swap.total_coins;

      // Default limit is -100
      if (newBalance < -100) {
        throw new AppError(400, 'Insufficient coin balance');
      }

      // Update swap status
      const result = await query(
        `UPDATE swaps SET status = $1, started_at = NOW(), updated_at = NOW()
         WHERE id = $2 RETURNING *`,
        ['active', swapId]
      );

      logger.info(`Swap accepted: ${swapId}`);
      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Accept swap proposal error:', error);
      throw new AppError(500, 'Failed to accept swap proposal');
    }
  }

  /**
   * Reject swap proposal
   */
  async rejectSwapProposal(swapId: string, userId: string, reason?: string): Promise<void> {
    try {
      const swapResult = await query(
        'SELECT * FROM swaps WHERE id = $1 AND (provider_id = $2 OR requester_id = $2)',
        [swapId, userId]
      );

      if (swapResult.rows.length === 0) {
        throw new AppError(404, 'Swap not found');
      }

      await query(
        `UPDATE swaps SET status = $1, rejection_reason = $2, updated_at = NOW()
         WHERE id = $3`,
        ['rejected', reason, swapId]
      );

      logger.info(`Swap rejected: ${swapId}`);
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Reject swap proposal error:', error);
      throw new AppError(500, 'Failed to reject swap proposal');
    }
  }

  /**
   * Complete swap and settle coins
   */
  async completeSwap(swapId: string, providerId: string): Promise<Swap> {
    try {
      const swapResult = await query(
        'SELECT * FROM swaps WHERE id = $1 AND provider_id = $2 AND status = $3',
        [swapId, providerId, 'active']
      );

      if (swapResult.rows.length === 0) {
        throw new AppError(404, 'Swap not found or not active');
      }

      const swap = swapResult.rows[0];

      // Start transaction
      await query('BEGIN');

      try {
        // Calculate app fee (5% of total coins, minimum 1 coin)
        const appFee = Math.max(Math.round(swap.total_coins * 0.05), 1);
        const providerReceives = swap.total_coins - appFee;

        // Deduct coins from requester
        await query(
          `UPDATE users SET coin_balance = coin_balance - $1
           WHERE id = $2`,
          [swap.total_coins, swap.requester_id]
        );

        // Add coins to provider (after deducting app fee)
        await query(
          `UPDATE users SET coin_balance = coin_balance + $1
           WHERE id = $2`,
          [providerReceives, swap.provider_id]
        );

        // Add app fee to creator (system account)
        // System user ID: 'app-creator' - must exist in database
        await query(
          `UPDATE users SET coin_balance = coin_balance + $1
           WHERE id = 'app-creator'`,
          [appFee]
        );

        // Record transaction for provider
        await query(
          `INSERT INTO transactions (
            id, from_user_id, to_user_id, swap_id, amount, transaction_type,
            description, created_at
          ) VALUES (gen_random_uuid(), $1, $2, $3, $4, $5, $6, NOW())`,
          [
            swap.requester_id,
            swap.provider_id,
            swap.id,
            providerReceives,
            'swap_completion',
            `Completed swap for skill: ${swap.skill_id}`
          ]
        );

        // Record transaction for app fee
        await query(
          `INSERT INTO transactions (
            id, from_user_id, to_user_id, swap_id, amount, transaction_type,
            description, created_at
          ) VALUES (gen_random_uuid(), $1, $2, $3, $4, $5, $6, NOW())`,
          [
            swap.requester_id,
            'app-creator',
            swap.id,
            appFee,
            'app_fee',
            `App fee for completed swap`
          ]
        );

        // Update swap status
        const result = await query(
          `UPDATE swaps SET status = $1, completed_at = NOW(), updated_at = NOW()
           WHERE id = $2 RETURNING *`,
          ['completed', swapId]
        );

        // Update user stats
        await query(
          `UPDATE users SET total_swaps_given = total_swaps_given + 1
           WHERE id = $1`,
          [swap.requester_id]
        );

        await query(
          `UPDATE users SET total_swaps_received = total_swaps_received + 1
           WHERE id = $1`,
          [swap.provider_id]
        );

        await query('COMMIT');
        logger.info(`Swap completed: ${swapId}`);
        return result.rows[0];
      } catch (error) {
        await query('ROLLBACK');
        throw error;
      }
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Complete swap error:', error);
      throw new AppError(500, 'Failed to complete swap');
    }
  }

  /**
   * Get swap history for user
   */
  async getSwapHistory(userId: string, limit: number = 20, offset: number = 0): Promise<any[]> {
    try {
      const result = await query(
        `SELECT s.*, 
          r.first_name as requester_name, r.avatar_url as requester_avatar,
          p.first_name as provider_name, p.avatar_url as provider_avatar,
          sk.name_fa as skill_name_fa, sk.name_en as skill_name_en
         FROM swaps s
         LEFT JOIN users r ON s.requester_id = r.id
         LEFT JOIN users p ON s.provider_id = p.id
         LEFT JOIN skills sk ON s.skill_id = sk.id
         WHERE s.requester_id = $1 OR s.provider_id = $1
         ORDER BY s.created_at DESC
         LIMIT $2 OFFSET $3`,
        [userId, limit, offset]
      );

      return result.rows;
    } catch (error) {
      logger.error('Get swap history error:', error);
      throw new AppError(500, 'Failed to fetch swap history');
    }
  }

  /**
   * Get pending swaps for a user
   */
  async getPendingSwaps(userId: string): Promise<any[]> {
    try {
      const result = await query(
        `SELECT s.*, 
          r.first_name as requester_name, r.avatar_url as requester_avatar,
          p.first_name as provider_name, p.avatar_url as provider_avatar,
          sk.name_fa as skill_name_fa
         FROM swaps s
         LEFT JOIN users r ON s.requester_id = r.id
         LEFT JOIN users p ON s.provider_id = p.id
         LEFT JOIN skills sk ON s.skill_id = sk.id
         WHERE (s.provider_id = $1 OR s.requester_id = $1)
           AND s.status IN ('pending', 'active')
         ORDER BY s.created_at DESC`,
        [userId]
      );

      return result.rows;
    } catch (error) {
      logger.error('Get pending swaps error:', error);
      throw new AppError(500, 'Failed to fetch pending swaps');
    }
  }

  /**
   * Propose alternative rate
   */
  async proposeAlternateRate(swapId: string, userId: string, newRate: number): Promise<Swap> {
    try {
      const swapResult = await query(
        'SELECT * FROM swaps WHERE id = $1 AND status = $2',
        [swapId, 'pending']
      );

      if (swapResult.rows.length === 0) {
        throw new AppError(404, 'Swap not found or not pending');
      }

      const swap = swapResult.rows[0];

      // Only requester or provider can propose alternative rate
      if (userId !== swap.requester_id && userId !== swap.provider_id) {
        throw new AppError(403, 'Not authorized');
      }

      const totalCoins = newRate * swap.hours;

      const result = await query(
        `UPDATE swaps SET proposed_rate = $1, total_coins = $2, updated_at = NOW()
         WHERE id = $3 RETURNING *`,
        [newRate, totalCoins, swapId]
      );

      logger.info(`Alternative rate proposed for swap: ${swapId}`);
      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Propose alternative rate error:', error);
      throw new AppError(500, 'Failed to propose alternative rate');
    }
  }
}

export default new SwapService();
