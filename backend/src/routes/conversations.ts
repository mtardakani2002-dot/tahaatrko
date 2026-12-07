import { Router } from 'express';
import services from '../controllers/ConversationController';
import { authenticate } from '../middleware/auth';

const { conversationController, messageController } = services;

const router = Router();

// All routes require authentication
router.use(authenticate);

/**
 * Conversation Routes
 */

/**
 * GET /conversations
 * Get user's conversations
 */
router.get('/', conversationController.getConversations);

/**
 * POST /conversations
 * Get or create conversation with another user
 */
router.post('/', conversationController.getOrCreateConversation);

/**
 * GET /conversations/search?q=name
 * Search conversations
 */
router.get('/search', conversationController.searchConversations);

/**
 * GET /conversations/:conversationId
 * Get specific conversation
 */
router.get('/:conversationId', conversationController.getConversation);

/**
 * DELETE /conversations/:conversationId
 * Delete conversation
 */
router.delete('/:conversationId', conversationController.deleteConversation);

/**
 * Message Routes
 */

/**
 * GET /conversations/:conversationId/messages
 * Get messages in conversation
 */
router.get('/:conversationId/messages', messageController.getMessages);

/**
 * POST /conversations/:conversationId/messages
 * Send message
 */
router.post('/:conversationId/messages', messageController.sendMessage);

/**
 * GET /conversations/:conversationId/messages/search?q=text
 * Search messages
 */
router.get('/:conversationId/messages/search', messageController.searchMessages);

/**
 * PUT /conversations/:conversationId/messages/:messageId/read
 * Mark message as read
 */
router.put('/:conversationId/messages/:messageId/read', messageController.markAsRead);

/**
 * PUT /conversations/:conversationId/read
 * Mark all messages as read
 */
router.put('/:conversationId/read', messageController.markAllAsRead);

/**
 * DELETE /conversations/:conversationId/messages/:messageId
 * Delete message
 */
router.delete('/:conversationId/messages/:messageId', messageController.deleteMessage);

/**
 * GET /conversations/unread/count
 * Get unread message count
 */
router.get('/unread/count', messageController.getUnreadCount);

export default router;
