import { Request, Response } from 'express';
import NotificationService from '../services/NotificationService';
import { asyncHandler, AppError } from '../middleware/errorHandler';
import { ApiResponse } from '../types';

export class NotificationController {
  /**
   * Get user notifications
   */
  getNotifications = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { page, limit, unreadOnly } = req.query;

    const result = await NotificationService.getUserNotifications(
      req.user.id,
      parseInt(page as string) || 1,
      parseInt(limit as string) || 20,
      unreadOnly === 'true'
    );

    res.status(200).json({
      success: true,
      data: result.notifications,
      pagination: result.pagination,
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

    const count = await NotificationService.getUnreadCount(req.user.id);

    res.status(200).json({
      success: true,
      data: { unread_count: count },
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Mark notification as read
   */
  markAsRead = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { notificationId } = req.params;

    await NotificationService.markAsRead(notificationId);

    res.status(200).json({
      success: true,
      message: 'Notification marked as read',
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Mark all notifications as read
   */
  markAllAsRead = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const count = await NotificationService.markAllAsRead(req.user.id);

    res.status(200).json({
      success: true,
      data: { marked_count: count },
      message: 'All notifications marked as read',
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Delete notification
   */
  deleteNotification = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const { notificationId } = req.params;

    await NotificationService.deleteNotification(notificationId);

    res.status(200).json({
      success: true,
      message: 'Notification deleted',
      timestamp: new Date(),
    } as ApiResponse<any>);
  });

  /**
   * Delete all notifications
   */
  deleteAllNotifications = asyncHandler(async (req: Request, res: Response) => {
    if (!req.user) {
      throw new AppError(401, 'Unauthorized');
    }

    const count = await NotificationService.deleteAllNotifications(req.user.id);

    res.status(200).json({
      success: true,
      data: { deleted_count: count },
      message: 'All notifications deleted',
      timestamp: new Date(),
    } as ApiResponse<any>);
  });
}

export default new NotificationController();
