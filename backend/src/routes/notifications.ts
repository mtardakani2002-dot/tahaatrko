import { Router } from 'express';
import NotificationController from '../controllers/NotificationController';
import { authenticate } from '../middleware/auth';

const router = Router();

// All routes require authentication
router.use(authenticate);

/**
 * GET /notifications
 * Get user notifications
 */
router.get('/', NotificationController.getNotifications);

/**
 * GET /notifications/unread/count
 * Get unread count
 */
router.get('/unread/count', NotificationController.getUnreadCount);

/**
 * PUT /notifications/:notificationId/read
 * Mark notification as read
 */
router.put('/:notificationId/read', NotificationController.markAsRead);

/**
 * PUT /notifications/read-all
 * Mark all notifications as read
 */
router.put('/read-all', NotificationController.markAllAsRead);

/**
 * DELETE /notifications/:notificationId
 * Delete notification
 */
router.delete('/:notificationId', NotificationController.deleteNotification);

/**
 * DELETE /notifications
 * Delete all notifications
 */
router.delete('/', NotificationController.deleteAllNotifications);

export default router;
