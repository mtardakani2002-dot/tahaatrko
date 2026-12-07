import { query } from '../config/database';
import logger from '../config/logger';
import { AppError } from '../middleware/errorHandler';
import { v4 as uuidv4 } from 'uuid';

export enum NotificationType {
  SWAP_PROPOSAL = 'swap_proposal',
  SWAP_ACCEPTED = 'swap_accepted',
  SWAP_REJECTED = 'swap_rejected',
  SWAP_COMPLETED = 'swap_completed',
  RATING_RECEIVED = 'rating_received',
  MESSAGE_RECEIVED = 'message_received',
  DISPUTE_OPENED = 'dispute_opened',
  DISPUTE_RESOLVED = 'dispute_resolved',
  BADGE_EARNED = 'badge_earned',
  SKILL_VERIFIED = 'skill_verified',
  NEW_MATCH = 'new_match',
  GENERAL = 'general',
}

export interface Notification {
  id: string;
  user_id: string;
  type: NotificationType;
  title_fa: string;
  title_en: string;
  body_fa: string;
  body_en: string;
  related_id?: string;
  related_type?: string;
  is_read: boolean;
  created_at: Date;
}

export class NotificationService {
  /**
   * Create notification
   */
  async createNotification(
    userId: string,
    type: NotificationType,
    titleFa: string,
    titleEn: string,
    bodyFa: string,
    bodyEn: string,
    relatedId?: string,
    relatedType?: string
  ): Promise<Notification> {
    try {
      const id = uuidv4();
      const result = await query(
        `INSERT INTO notifications 
         (id, user_id, type, title_fa, title_en, body_fa, body_en, related_id, related_type, is_read, created_at)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, FALSE, NOW())
         RETURNING *`,
        [id, userId, type, titleFa, titleEn, bodyFa, bodyEn, relatedId, relatedType]
      );

      return result.rows[0];
    } catch (error) {
      logger.error('Create notification error:', error);
      throw new AppError(500, 'Failed to create notification');
    }
  }

  /**
   * Get user notifications
   */
  async getUserNotifications(
    userId: string,
    page: number = 1,
    limit: number = 20,
    unreadOnly: boolean = false
  ): Promise<any> {
    try {
      const offset = (page - 1) * limit;
      const whereClause = unreadOnly ? 'WHERE user_id = $1 AND is_read = FALSE' : 'WHERE user_id = $1';

      const result = await query(
        `SELECT * FROM notifications
         ${whereClause}
         ORDER BY created_at DESC
         LIMIT $${unreadOnly ? 2 : 2} OFFSET $${unreadOnly ? 3 : 3}`,
        unreadOnly ? [userId, limit, offset] : [userId, limit, offset]
      );

      const countResult = await query(
        `SELECT COUNT(*) as count FROM notifications ${whereClause}`,
        [userId]
      );

      return {
        notifications: result.rows,
        pagination: {
          page,
          limit,
          total: parseInt(countResult.rows[0].count),
          pages: Math.ceil(parseInt(countResult.rows[0].count) / limit),
        },
      };
    } catch (error) {
      logger.error('Get user notifications error:', error);
      throw new AppError(500, 'Failed to fetch notifications');
    }
  }

  /**
   * Get unread count
   */
  async getUnreadCount(userId: string): Promise<number> {
    try {
      const result = await query(
        'SELECT COUNT(*) as count FROM notifications WHERE user_id = $1 AND is_read = FALSE',
        [userId]
      );

      return parseInt(result.rows[0].count);
    } catch (error) {
      logger.error('Get unread count error:', error);
      throw new AppError(500, 'Failed to fetch unread count');
    }
  }

  /**
   * Mark notification as read
   */
  async markAsRead(notificationId: string): Promise<Notification> {
    try {
      const result = await query(
        'UPDATE notifications SET is_read = TRUE WHERE id = $1 RETURNING *',
        [notificationId]
      );

      if (result.rows.length === 0) {
        throw new AppError(404, 'Notification not found');
      }

      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Mark as read error:', error);
      throw new AppError(500, 'Failed to mark notification as read');
    }
  }

  /**
   * Mark all notifications as read
   */
  async markAllAsRead(userId: string): Promise<number> {
    try {
      const result = await query(
        'UPDATE notifications SET is_read = TRUE WHERE user_id = $1 AND is_read = FALSE',
        [userId]
      );

      return result.rowCount || 0;
    } catch (error) {
      logger.error('Mark all as read error:', error);
      throw new AppError(500, 'Failed to mark notifications as read');
    }
  }

  /**
   * Delete notification
   */
  async deleteNotification(notificationId: string): Promise<void> {
    try {
      const result = await query(
        'DELETE FROM notifications WHERE id = $1',
        [notificationId]
      );

      if (result.rowCount === 0) {
        throw new AppError(404, 'Notification not found');
      }
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Delete notification error:', error);
      throw new AppError(500, 'Failed to delete notification');
    }
  }

  /**
   * Delete all notifications for user
   */
  async deleteAllNotifications(userId: string): Promise<number> {
    try {
      const result = await query(
        'DELETE FROM notifications WHERE user_id = $1',
        [userId]
      );

      return result.rowCount || 0;
    } catch (error) {
      logger.error('Delete all notifications error:', error);
      throw new AppError(500, 'Failed to delete notifications');
    }
  }

  /**
   * Notify swap proposal
   */
  async notifySwapProposal(
    providerId: string,
    requesterId: string,
    skillName: string,
    swapId: string
  ): Promise<Notification> {
    return this.createNotification(
      providerId,
      NotificationType.SWAP_PROPOSAL,
      'پیشنهاد تبادل جدید',
      'New Swap Proposal',
      `کاربری برای تبادل مهارت "${skillName}" پیشنهاد داده است`,
      `A user proposed a swap for the skill "${skillName}"`,
      swapId,
      'swap'
    );
  }

  /**
   * Notify swap accepted
   */
  async notifySwapAccepted(
    requesterId: string,
    skillName: string,
    swapId: string
  ): Promise<Notification> {
    return this.createNotification(
      requesterId,
      NotificationType.SWAP_ACCEPTED,
      'تبادل پذیرفته شد',
      'Swap Accepted',
      `پیشنهاد تبادل برای "${skillName}" پذیرفته شد`,
      `Your swap proposal for "${skillName}" was accepted`,
      swapId,
      'swap'
    );
  }

  /**
   * Notify swap rejected
   */
  async notifySwapRejected(
    requesterId: string,
    skillName: string,
    swapId: string
  ): Promise<Notification> {
    return this.createNotification(
      requesterId,
      NotificationType.SWAP_REJECTED,
      'تبادل رد شد',
      'Swap Rejected',
      `پیشنهاد تبادل برای "${skillName}" رد شد`,
      `Your swap proposal for "${skillName}" was rejected`,
      swapId,
      'swap'
    );
  }

  /**
   * Notify swap completed
   */
  async notifySwapCompleted(
    userId: string,
    skillName: string,
    swapId: string
  ): Promise<Notification> {
    return this.createNotification(
      userId,
      NotificationType.SWAP_COMPLETED,
      'تبادل تکمیل شد',
      'Swap Completed',
      `تبادل مهارت "${skillName}" تکمیل شد. لطفاً داور بدهید`,
      `The swap for "${skillName}" is complete. Please leave a rating`,
      swapId,
      'swap'
    );
  }

  /**
   * Notify rating received
   */
  async notifyRatingReceived(
    userId: string,
    raterName: string,
    rating: number,
    ratingId: string
  ): Promise<Notification> {
    return this.createNotification(
      userId,
      NotificationType.RATING_RECEIVED,
      'داوری جدید دریافت شد',
      'New Rating Received',
      `${raterName} شما را ${rating} ستاره ارزیابی کرد`,
      `${raterName} gave you a ${rating} star rating`,
      ratingId,
      'rating'
    );
  }

  /**
   * Notify message received
   */
  async notifyMessageReceived(
    userId: string,
    senderName: string,
    messagePreview: string,
    conversationId: string
  ): Promise<Notification> {
    return this.createNotification(
      userId,
      NotificationType.MESSAGE_RECEIVED,
      'پیام جدید',
      'New Message',
      `${senderName}: ${messagePreview}`,
      `${senderName}: ${messagePreview}`,
      conversationId,
      'conversation'
    );
  }

  /**
   * Notify badge earned
   */
  async notifyBadgeEarned(
    userId: string,
    badgeName: string,
    badgeId: string
  ): Promise<Notification> {
    return this.createNotification(
      userId,
      NotificationType.BADGE_EARNED,
      'نشان جدید کسب شد',
      'Badge Earned',
      `شما نشان "${badgeName}" را کسب کردید`,
      `You earned the "${badgeName}" badge`,
      badgeId,
      'badge'
    );
  }

  /**
   * Notify dispute opened
   */
  async notifyDisputeOpened(
    userId: string,
    swapId: string,
    disputeId: string
  ): Promise<Notification> {
    return this.createNotification(
      userId,
      NotificationType.DISPUTE_OPENED,
      'شکایت باز شد',
      'Dispute Opened',
      'یک شکایت برای تبادل شما باز شده است',
      'A dispute has been opened for your swap',
      disputeId,
      'dispute'
    );
  }

  /**
   * Notify dispute resolved
   */
  async notifyDisputeResolved(
    userId: string,
    resolution: string,
    disputeId: string
  ): Promise<Notification> {
    return this.createNotification(
      userId,
      NotificationType.DISPUTE_RESOLVED,
      'شکایت حل شد',
      'Dispute Resolved',
      `شکایت شما با نتیجه "${resolution}" حل شد`,
      `Your dispute was resolved with outcome: ${resolution}`,
      disputeId,
      'dispute'
    );
  }
}

export default new NotificationService();
