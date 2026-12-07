import { Request, Response } from 'express';
import services from '../services/ConversationService';
import { asyncHandler, AppError } from '../middleware/errorHandler';
import { ApiResponse } from '../types';

const { conversationService, messageService } = services;

export class ConversationController {
  /**
   * Get or create conversation
   */
  getOrCreateConversation = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { userId } = req.body;

    if (!userId) {
      throw new AppError(400, 'User ID required');
    }

    if (userId === req.user.id) {
      throw new AppError(400, 'Cannot create conversation with yourself');
    }

    const conversation = await conversationService.getOrCreateConversation(req.user.id, userId);

    res.status(200).json({
      success: true,
      data: conversation,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get user's conversations
   */
  getConversations = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { page, limit } = req.query;

    const conversations = await conversationService.getUserConversations(
      req.user.id,
      parseInt(page as string) || 1,
      parseInt(limit as string) || 20
    );

    res.status(200).json({
      success: true,
      data: conversations,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get specific conversation
   */
  getConversation = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { conversationId } = req.params;

    const conversation = await conversationService.getConversation(conversationId, req.user.id);

    res.status(200).json({
      success: true,
      data: conversation,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Delete conversation
   */
  deleteConversation = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { conversationId } = req.params;

    await conversationService.deleteConversation(conversationId, req.user.id);

    res.status(200).json({
      success: true,
      message: 'Conversation deleted',
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Search conversations
   */
  searchConversations = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { q } = req.query;

    if (!q) {
      throw new AppError(400, 'Search query required');
    }

    const results = await conversationService.searchConversations(req.user.id, q as string);

    res.status(200).json({
      success: true,
      data: results,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });
}

export class MessageController {
  /**
   * Send message
   */
  sendMessage = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { conversationId, content, mediaUrls } = req.body;

    if (!conversationId || !content) {
      throw new AppError(400, 'Conversation ID and content required');
    }

    if (content.trim().length === 0) {
      throw new AppError(400, 'Message cannot be empty');
    }

    // Verify user is part of conversation
    await conversationService.getConversation(conversationId, req.user.id);

    const message = await messageService.sendMessage(
      conversationId,
      req.user.id,
      content,
      mediaUrls
    );

    res.status(201).json({
      success: true,
      data: message,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get messages in conversation
   */
  getMessages = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { conversationId } = req.params;
    const { page, limit } = req.query;

    const result = await messageService.getMessages(
      conversationId,
      req.user.id,
      parseInt(page as string) || 1,
      parseInt(limit as string) || 50
    );

    res.status(200).json({
      success: true,
      data: result.messages,
      pagination: {
        total: result.total,
        page: parseInt(page as string) || 1,
        limit: parseInt(limit as string) || 50,
      },
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Mark message as read
   */
  markAsRead = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { messageId } = req.params;

    await messageService.markAsRead(messageId, req.user.id);

    res.status(200).json({
      success: true,
      message: 'Message marked as read',
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Mark all messages as read
   */
  markAllAsRead = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { conversationId } = req.params;

    await messageService.markAllAsRead(conversationId, req.user.id);

    res.status(200).json({
      success: true,
      message: 'All messages marked as read',
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Get unread count
   */
  getUnreadCount = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const count = await messageService.getUnreadCount(req.user.id);

    res.status(200).json({
      success: true,
      data: { unreadCount: count },
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Delete message
   */
  deleteMessage = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { messageId } = req.params;

    await messageService.deleteMessage(messageId, req.user.id);

    res.status(200).json({
      success: true,
      message: 'Message deleted',
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Search messages
   */
  searchMessages = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { conversationId } = req.params;
    const { q } = req.query;

    if (!q) {
      throw new AppError(400, 'Search query required');
    }

    const messages = await messageService.searchMessages(
      conversationId,
      req.user.id,
      q as string
    );

    res.status(200).json({
      success: true,
      data: messages,
      timestamp: new Date(),
    } as ApiResponse<any>);
  });
}

export default {
  conversationController: new ConversationController(),
  messageController: new MessageController(),
};
