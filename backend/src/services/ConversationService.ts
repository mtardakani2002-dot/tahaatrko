import { query } from '../config/database';
import logger from '../config/logger';
import { AppError } from '../middleware/errorHandler';
import { v4 as uuidv4 } from 'uuid';

export interface Conversation {
  id: string;
  participant_1_id: string;
  participant_2_id: string;
  last_message_at: Date;
  created_at: Date;
  updated_at: Date;
}

export interface Message {
  id: string;
  conversation_id: string;
  sender_id: string;
  content: string;
  media_urls?: string[];
  is_read: boolean;
  created_at: Date;
}

export class ConversationService {
  /**
   * Get or create conversation between two users
   */
  async getOrCreateConversation(userId1: string, userId2: string): Promise<Conversation> {
    try {
      // Normalize user IDs (smaller first)
      const [p1, p2] = userId1 < userId2 ? [userId1, userId2] : [userId2, userId1];

      // Check if conversation exists
      let result = await query(
        `SELECT * FROM conversations
         WHERE participant_1_id = $1 AND participant_2_id = $2`,
        [p1, p2]
      );

      if (result.rows.length > 0) {
        return result.rows[0];
      }

      // Create new conversation
      const conversationId = uuidv4();
      result = await query(
        `INSERT INTO conversations (id, participant_1_id, participant_2_id, last_message_at)
         VALUES ($1, $2, $3, NOW())
         RETURNING *`,
        [conversationId, p1, p2]
      );

      return result.rows[0];
    } catch (error) {
      logger.error('Get or create conversation error:', error);
      throw new AppError(500, 'Failed to get or create conversation');
    }
  }

  /**
   * Get user's conversations
   */
  async getUserConversations(userId: string, page: number = 1, limit: number = 20): Promise<any[]> {
    try {
      const offset = (page - 1) * limit;

      const result = await query(
        `SELECT 
          c.id, c.participant_1_id, c.participant_2_id, c.last_message_at,
          CASE 
            WHEN c.participant_1_id = $1 THEN u2.id
            ELSE u1.id
          END as other_user_id,
          CASE 
            WHEN c.participant_1_id = $1 THEN CONCAT(u2.first_name, ' ', u2.last_name)
            ELSE CONCAT(u1.first_name, ' ', u1.last_name)
          END as other_user_name,
          CASE 
            WHEN c.participant_1_id = $1 THEN u2.avatar_url
            ELSE u1.avatar_url
          END as other_user_avatar,
          m.content as last_message,
          m.sender_id as last_message_sender_id,
          COUNT(CASE WHEN m.is_read = FALSE AND m.sender_id != $1 THEN 1 END) as unread_count
         FROM conversations c
         LEFT JOIN users u1 ON c.participant_1_id = u1.id
         LEFT JOIN users u2 ON c.participant_2_id = u2.id
         LEFT JOIN messages m ON c.id = m.conversation_id AND m.id = (
           SELECT id FROM messages WHERE conversation_id = c.id ORDER BY created_at DESC LIMIT 1
         )
         WHERE c.participant_1_id = $1 OR c.participant_2_id = $1
         GROUP BY c.id, u1.id, u2.id, m.content, m.sender_id
         ORDER BY c.last_message_at DESC NULLS LAST
         LIMIT $2 OFFSET $3`,
        [userId, limit, offset]
      );

      return result.rows;
    } catch (error) {
      logger.error('Get user conversations error:', error);
      throw new AppError(500, 'Failed to fetch conversations');
    }
  }

  /**
   * Get conversation details
   */
  async getConversation(conversationId: string, userId: string): Promise<any> {
    try {
      const result = await query(
        `SELECT * FROM conversations
         WHERE id = $1 AND (participant_1_id = $2 OR participant_2_id = $2)`,
        [conversationId, userId]
      );

      if (result.rows.length === 0) {
        throw new AppError(404, 'Conversation not found');
      }

      return result.rows[0];
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Get conversation error:', error);
      throw new AppError(500, 'Failed to fetch conversation');
    }
  }

  /**
   * Delete conversation (soft delete by user preference)
   */
  async deleteConversation(conversationId: string, userId: string): Promise<void> {
    try {
      // For now, we'll keep conversations but can implement soft delete if needed
      await this.getConversation(conversationId, userId); // Verify access
      logger.info(`Conversation ${conversationId} marked for deletion by user ${userId}`);
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Delete conversation error:', error);
      throw new AppError(500, 'Failed to delete conversation');
    }
  }

  /**
   * Search conversations
   */
  async searchConversations(userId: string, searchTerm: string): Promise<any[]> {
    try {
      const result = await query(
        `SELECT 
          c.id, c.participant_1_id, c.participant_2_id,
          CASE 
            WHEN c.participant_1_id = $1 THEN CONCAT(u2.first_name, ' ', u2.last_name)
            ELSE CONCAT(u1.first_name, ' ', u1.last_name)
          END as other_user_name
         FROM conversations c
         LEFT JOIN users u1 ON c.participant_1_id = u1.id
         LEFT JOIN users u2 ON c.participant_2_id = u2.id
         WHERE (c.participant_1_id = $1 OR c.participant_2_id = $1)
           AND (
             CONCAT(u1.first_name, ' ', u1.last_name) ILIKE $2 OR
             CONCAT(u2.first_name, ' ', u2.last_name) ILIKE $2
           )
         ORDER BY c.last_message_at DESC`,
        [userId, `%${searchTerm}%`]
      );

      return result.rows;
    } catch (error) {
      logger.error('Search conversations error:', error);
      throw new AppError(500, 'Failed to search conversations');
    }
  }
}

export class MessageService {
  /**
   * Send message
   */
  async sendMessage(
    conversationId: string,
    senderId: string,
    content: string,
    mediaUrls?: string[]
  ): Promise<Message> {
    try {
      const messageId = uuidv4();

      const result = await query(
        `INSERT INTO messages (id, conversation_id, sender_id, content, media_urls, is_read, created_at)
         VALUES ($1, $2, $3, $4, $5, FALSE, NOW())
         RETURNING *`,
        [messageId, conversationId, senderId, content, mediaUrls ? JSON.stringify(mediaUrls) : null]
      );

      // Update conversation last_message_at
      await query(
        'UPDATE conversations SET last_message_at = NOW() WHERE id = $1',
        [conversationId]
      );

      return result.rows[0];
    } catch (error) {
      logger.error('Send message error:', error);
      throw new AppError(500, 'Failed to send message');
    }
  }

  /**
   * Get conversation messages
   */
  async getMessages(
    conversationId: string,
    userId: string,
    page: number = 1,
    limit: number = 50
  ): Promise<any> {
    try {
      // Verify user has access
      const convResult = await query(
        `SELECT * FROM conversations
         WHERE id = $1 AND (participant_1_id = $2 OR participant_2_id = $2)`,
        [conversationId, userId]
      );

      if (convResult.rows.length === 0) {
        throw new AppError(403, 'Access denied');
      }

      const offset = (page - 1) * limit;

      // Get messages
      const messagesResult = await query(
        `SELECT id, conversation_id, sender_id, content, media_urls, is_read, created_at
         FROM messages
         WHERE conversation_id = $1
         ORDER BY created_at DESC
         LIMIT $2 OFFSET $3`,
        [conversationId, limit, offset]
      );

      // Mark messages as read
      await query(
        `UPDATE messages
         SET is_read = TRUE
         WHERE conversation_id = $1 AND sender_id != $2 AND is_read = FALSE`,
        [conversationId, userId]
      );

      return {
        messages: messagesResult.rows.reverse(), // Reverse to get chronological order
        total: (await query('SELECT COUNT(*) as count FROM messages WHERE conversation_id = $1', [conversationId])).rows[0].count,
      };
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Get messages error:', error);
      throw new AppError(500, 'Failed to fetch messages');
    }
  }

  /**
   * Mark message as read
   */
  async markAsRead(messageId: string, userId: string): Promise<void> {
    try {
      const result = await query(
        `UPDATE messages SET is_read = TRUE
         WHERE id = $1 AND conversation_id IN (
           SELECT id FROM conversations WHERE participant_1_id = $2 OR participant_2_id = $2
         )`,
        [messageId, userId]
      );

      if (result.rowCount === 0) {
        throw new AppError(404, 'Message not found or access denied');
      }
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Mark message as read error:', error);
      throw new AppError(500, 'Failed to update message');
    }
  }

  /**
   * Mark all messages in conversation as read
   */
  async markAllAsRead(conversationId: string, userId: string): Promise<void> {
    try {
      await query(
        `UPDATE messages SET is_read = TRUE
         WHERE conversation_id = $1 AND sender_id != $2 AND is_read = FALSE`,
        [conversationId, userId]
      );
    } catch (error) {
      logger.error('Mark all as read error:', error);
      throw new AppError(500, 'Failed to update messages');
    }
  }

  /**
   * Get unread message count
   */
  async getUnreadCount(userId: string): Promise<number> {
    try {
      const result = await query(
        `SELECT COUNT(*) as count FROM messages m
         WHERE m.is_read = FALSE AND m.sender_id != $1
           AND m.conversation_id IN (
             SELECT id FROM conversations
             WHERE participant_1_id = $1 OR participant_2_id = $1
           )`,
        [userId]
      );

      return parseInt(result.rows[0].count);
    } catch (error) {
      logger.error('Get unread count error:', error);
      return 0;
    }
  }

  /**
   * Delete message (soft delete)
   */
  async deleteMessage(messageId: string, userId: string): Promise<void> {
    try {
      const result = await query(
        `UPDATE messages SET content = '[حذف شده]', media_urls = NULL
         WHERE id = $1 AND sender_id = $2`,
        [messageId, userId]
      );

      if (result.rowCount === 0) {
        throw new AppError(403, 'Cannot delete this message');
      }
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Delete message error:', error);
      throw new AppError(500, 'Failed to delete message');
    }
  }

  /**
   * Search messages in conversation
   */
  async searchMessages(
    conversationId: string,
    userId: string,
    searchTerm: string
  ): Promise<Message[]> {
    try {
      // Verify access
      const convResult = await query(
        `SELECT * FROM conversations
         WHERE id = $1 AND (participant_1_id = $2 OR participant_2_id = $2)`,
        [conversationId, userId]
      );

      if (convResult.rows.length === 0) {
        throw new AppError(403, 'Access denied');
      }

      const result = await query(
        `SELECT * FROM messages
         WHERE conversation_id = $1 AND content ILIKE $2
         ORDER BY created_at DESC`,
        [conversationId, `%${searchTerm}%`]
      );

      return result.rows;
    } catch (error) {
      if (error instanceof AppError) throw error;
      logger.error('Search messages error:', error);
      throw new AppError(500, 'Failed to search messages');
    }
  }
}

export default {
  conversationService: new ConversationService(),
  messageService: new MessageService(),
};
