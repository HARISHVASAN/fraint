import { Router } from 'express';
import { NotificationController } from '../controllers/notificationController';

const router = Router();
const notificationController = new NotificationController();

// Send single notification
router.post('/send', notificationController.sendNotification.bind(notificationController));

// Send bulk notifications
router.post('/send-bulk', notificationController.sendBulkNotifications.bind(notificationController));

// Send topic notification
router.post('/send-topic', notificationController.sendTopicNotification.bind(notificationController));

export default router;
