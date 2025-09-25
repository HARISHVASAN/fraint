import { Request, Response } from 'express';
import { NotificationService } from '../services/notificationService';
import { ApiResponse, NotificationRequest } from '../types';

export class NotificationController {
  private notificationService: NotificationService;

  constructor() {
    this.notificationService = new NotificationService();
  }

  async sendNotification(req: Request, res: Response): Promise<void> {
    try {
      const { userId, title, body, type, data } = req.body as NotificationRequest;

      // Validate required fields
      if (!userId || !title || !body || !type) {
        res.status(400).json({
          success: false,
          error: 'Missing required fields',
          message: 'userId, title, body, and type are required',
        });
        return;
      }

      // Validate notification type
      const validTypes = ['trip_match', 'pickup_soon', 'payment_success', 'general'];
      if (!validTypes.includes(type)) {
        res.status(400).json({
          success: false,
          error: 'Invalid notification type',
          message: `Type must be one of: ${validTypes.join(', ')}`,
        });
        return;
      }

      const notification: NotificationRequest = {
        userId,
        title,
        body,
        type,
        data,
      };

      await this.notificationService.sendNotification(notification);

      const response: ApiResponse = {
        success: true,
        message: 'Notification sent successfully',
      };

      res.status(200).json(response);
    } catch (error) {
      console.error('Error sending notification:', error);
      res.status(500).json({
        success: false,
        error: 'Internal server error',
        message: 'Failed to send notification',
      });
    }
  }

  async sendBulkNotifications(req: Request, res: Response): Promise<void> {
    try {
      const { notifications } = req.body as { notifications: NotificationRequest[] };

      if (!notifications || !Array.isArray(notifications) || notifications.length === 0) {
        res.status(400).json({
          success: false,
          error: 'Invalid notifications array',
          message: 'Notifications array is required and must not be empty',
        });
        return;
      }

      // Validate each notification
      const validTypes = ['trip_match', 'pickup_soon', 'payment_success', 'general'];
      for (const notification of notifications) {
        if (!notification.userId || !notification.title || !notification.body || !notification.type) {
          res.status(400).json({
            success: false,
            error: 'Invalid notification data',
            message: 'Each notification must have userId, title, body, and type',
          });
          return;
        }

        if (!validTypes.includes(notification.type)) {
          res.status(400).json({
            success: false,
            error: 'Invalid notification type',
            message: `Type must be one of: ${validTypes.join(', ')}`,
          });
          return;
        }
      }

      await this.notificationService.sendBulkNotifications(notifications);

      const response: ApiResponse = {
        success: true,
        message: `Successfully sent ${notifications.length} notifications`,
      };

      res.status(200).json(response);
    } catch (error) {
      console.error('Error sending bulk notifications:', error);
      res.status(500).json({
        success: false,
        error: 'Internal server error',
        message: 'Failed to send bulk notifications',
      });
    }
  }

  async sendTopicNotification(req: Request, res: Response): Promise<void> {
    try {
      const { topic, title, body, data } = req.body;

      if (!topic || !title || !body) {
        res.status(400).json({
          success: false,
          error: 'Missing required fields',
          message: 'topic, title, and body are required',
        });
        return;
      }

      await this.notificationService.sendTopicNotification(topic, title, body, data);

      const response: ApiResponse = {
        success: true,
        message: 'Topic notification sent successfully',
      };

      res.status(200).json(response);
    } catch (error) {
      console.error('Error sending topic notification:', error);
      res.status(500).json({
        success: false,
        error: 'Internal server error',
        message: 'Failed to send topic notification',
      });
    }
  }
}
