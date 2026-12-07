import { query } from '../config/database';
import logger from '../config/logger';
import { AppError } from '../middleware/errorHandler';
import { v4 as uuidv4 } from 'uuid';

export enum DisputeStatus {
  OPEN = 'open',
  IN_REVIEW = 'in_review',
  RESOLVED = 'resolved',
  REJECTED = 'rejected',
}

export enum DisputeResolution {
  REQUESTER_REFUND = 'requester_refund',
  PROVIDER_REFUND = 'provider_refund',
  SPLIT = 'split',
  NO_ACTION = 'no_action',
}

export interface Dispute {
  id: string;
  swap_id: string;
  initiator_id: string;
  reason: string;
  description: string;
  evidence_urls?: string[];
  status: DisputeStatus;
  resolution?: DisputeResolution;
  resolution_notes?: string;
  created_at: Date;
  updated_at: Date;
}

export class DisputeService {
  /**
   * Create dispute
   */
  async createDispute(
    swapId: string,
    initiatorId: string,
    reason: string,
    description: string,
    evidenceUrls?: string[]
  ): Promise<Dispute> {
    try {
      // Check if swap exists
      const swapResult = await query(
        'SELECT * FROM swaps WHERE id = $1',
        [swapId]
      );

      if (swapResult.rows.length === 0) {
        throw new AppError(404, 'Swap not found');
      }

      const swap = swapResult.rows[0];

      // Verify initiator is part of the swap
      if (swap.requester_id !== initiatorId && swap.provider_id !== initiatorId) {
        throw new AppError(403, 'You are not part of this swap');
      }

      // Check if dispute already exists for this swap
      const existingDispute = await query(
        'SELECT * FROM disputes WHERE swap_id = $1 AND status != $2',
        [swapId, DisputeStatus.REJECTED]
      );

      if (existingDispute.rows.length > 0) {
        throw new AppError(409, 'A dispute already exists for this swap');
      }

      // Create dispute
      const disputeId = uuidv4();
      const result = await query(
        `INSERT INTO disputes (id, swap_id, initiator_id, reason, description, evidence_urls, status, created_at, updated_at)
         VALUES ($1, $2, $3, $4, $5, $6, $7, NOW(), NOW())
         RETURNING *`,
        [
          disputeId,
          swapId,
          initiatorId,
          reason,
          description,
          evidenceUrls ? JSON.stringify(evidenceUrls) : null,
          DisputeStatus.OPEN,
        ]
      );

      logger.info(`Dispute created: ${disputeId} for swap ${swapId}`);
      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Create dispute error:', error);
      throw new AppError(500, 'Failed to create dispute');
    }
  }

  /**
   * Get dispute details
   */
  async getDispute(disputeId: string, userId: string): Promise<any> {
    try {
      const result = await query(
        `SELECT d.*, 
                s.requester_id, s.provider_id, s.skill_id, s.total_coins, s.status as swap_status,
                u1.first_name as initiator_first_name, u1.last_name as initiator_last_name,
                u2.first_name as requester_first_name, u2.last_name as requester_last_name,
                u3.first_name as provider_first_name, u3.last_name as provider_last_name
         FROM disputes d
         JOIN swaps s ON d.swap_id = s.id
         JOIN users u1 ON d.initiator_id = u1.id
         JOIN users u2 ON s.requester_id = u2.id
         JOIN users u3 ON s.provider_id = u3.id
         WHERE d.id = $1`,
        [disputeId]
      );

      if (result.rows.length === 0) {
        throw new AppError(404, 'Dispute not found');
      }

      const dispute = result.rows[0];

      // Check if user has access
      if (
        userId !== dispute.requester_id &&
        userId !== dispute.provider_id &&
        userId !== dispute.initiator_id
      ) {
        throw new AppError(403, 'Access denied');
      }

      return dispute;
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Get dispute error:', error);
      throw new AppError(500, 'Failed to fetch dispute');
    }
  }

  /**
   * Get user's disputes
   */
  async getUserDisputes(userId: string, status?: DisputeStatus, page: number = 1, limit: number = 20): Promise<any[]> {
    try {
      const offset = (page - 1) * limit;
      let query_str = `SELECT d.*, s.requester_id, s.provider_id, s.total_coins, s.status as swap_status
                       FROM disputes d
                       JOIN swaps s ON d.swap_id = s.id
                       WHERE (d.initiator_id = $1 OR s.requester_id = $1 OR s.provider_id = $1)`;
      const params: any[] = [userId];

      if (status) {
        query_str += ` AND d.status = $${params.length + 1}`;
        params.push(status);
      }

      query_str += ` ORDER BY d.created_at DESC
                     LIMIT $${params.length + 1} OFFSET $${params.length + 2}`;
      params.push(limit, offset);

      const result = await query(query_str, params);
      return result.rows;
    } catch (error) {
      logger.error('Get user disputes error:', error);
      throw new AppError(500, 'Failed to fetch disputes');
    }
  }

  /**
   * Resolve dispute
   */
  async resolveDispute(
    disputeId: string,
    adminId: string,
    resolution: DisputeResolution,
    notes: string
  ): Promise<Dispute> {
    try {
      // Get dispute
      const disputeResult = await query(
        'SELECT * FROM disputes WHERE id = $1',
        [disputeId]
      );

      if (disputeResult.rows.length === 0) {
        throw new AppError(404, 'Dispute not found');
      }

      const dispute = disputeResult.rows[0];

      // Get swap details
      const swapResult = await query(
        'SELECT * FROM swaps WHERE id = $1',
        [dispute.swap_id]
      );

      const swap = swapResult.rows[0];

      // Update dispute status
      const result = await query(
        `UPDATE disputes 
         SET status = $1, resolution = $2, resolution_notes = $3, updated_at = NOW()
         WHERE id = $4
         RETURNING *`,
        [DisputeStatus.RESOLVED, resolution, notes, disputeId]
      );

      // Handle resolution
      await this.handleResolution(swap, resolution);

      logger.info(`Dispute ${disputeId} resolved by admin ${adminId} with resolution: ${resolution}`);
      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Resolve dispute error:', error);
      throw new AppError(500, 'Failed to resolve dispute');
    }
  }

  /**
   * Reject dispute
   */
  async rejectDispute(disputeId: string, reason: string): Promise<Dispute> {
    try {
      const result = await query(
        `UPDATE disputes 
         SET status = $1, resolution_notes = $2, updated_at = NOW()
         WHERE id = $3
         RETURNING *`,
        [DisputeStatus.REJECTED, reason, disputeId]
      );

      if (result.rows.length === 0) {
        throw new AppError(404, 'Dispute not found');
      }

      logger.info(`Dispute ${disputeId} rejected`);
      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Reject dispute error:', error);
      throw new AppError(500, 'Failed to reject dispute');
    }
  }

  /**
   * Handle dispute resolution (refund logic)
   */
  private async handleResolution(swap: any, resolution: DisputeResolution): Promise<void> {
    try {
      const { requester_id, provider_id, total_coins } = swap;

      switch (resolution) {
        case DisputeResolution.REQUESTER_REFUND:
          // Refund coins to requester
          await query(
            `UPDATE users SET coin_balance = coin_balance + $1 WHERE id = $2`,
            [total_coins, requester_id]
          );
          await query(
            `UPDATE users SET coin_balance = coin_balance - $1 WHERE id = $2`,
            [total_coins, provider_id]
          );
          break;

        case DisputeResolution.PROVIDER_REFUND:
          // Refund coins to provider (reverse transaction)
          await query(
            `UPDATE users SET coin_balance = coin_balance - $1 WHERE id = $2`,
            [total_coins, requester_id]
          );
          await query(
            `UPDATE users SET coin_balance = coin_balance + $1 WHERE id = $2`,
            [total_coins, provider_id]
          );
          break;

        case DisputeResolution.SPLIT:
          // Split coins 50-50
          const halfCoins = Math.floor(total_coins / 2);
          await query(
            `UPDATE users SET coin_balance = coin_balance + $1 WHERE id = $2`,
            [halfCoins, requester_id]
          );
          await query(
            `UPDATE users SET coin_balance = coin_balance - $1 WHERE id = $2`,
            [halfCoins, provider_id]
          );
          break;

        case DisputeResolution.NO_ACTION:
          // No refund needed
          break;
      }

      logger.info(`Resolution ${resolution} applied to swap ${swap.id}`);
    } catch (error) {
      logger.error('Handle resolution error:', error);
      throw new AppError(500, 'Failed to process resolution');
    }
  }

  /**
   * Add evidence to dispute
   */
  async addEvidence(disputeId: string, userId: string, evidenceUrls: string[]): Promise<void> {
    try {
      // Get dispute
      const disputeResult = await query(
        `SELECT d.*, s.requester_id, s.provider_id FROM disputes d
         JOIN swaps s ON d.swap_id = s.id
         WHERE d.id = $1`,
        [disputeId]
      );

      if (disputeResult.rows.length === 0) {
        throw new AppError(404, 'Dispute not found');
      }

      const dispute = disputeResult.rows[0];

      // Verify user is part of dispute
      if (
        userId !== dispute.initiator_id &&
        userId !== dispute.requester_id &&
        userId !== dispute.provider_id
      ) {
        throw new AppError(403, 'Access denied');
      }

      // Update evidence
      const currentEvidence = dispute.evidence_urls ? JSON.parse(dispute.evidence_urls) : [];
      const updatedEvidence = [...currentEvidence, ...evidenceUrls];

      await query(
        `UPDATE disputes SET evidence_urls = $1 WHERE id = $2`,
        [JSON.stringify(updatedEvidence), disputeId]
      );

      logger.info(`Evidence added to dispute ${disputeId}`);
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Add evidence error:', error);
      throw new AppError(500, 'Failed to add evidence');
    }
  }
}

export default new DisputeService();
