import admin from 'firebase-admin';
import { NotificationRequest, FCMNotification } from '../types';

export class NotificationService {
  private firebaseApp: admin.app.App;

  constructor() {
    // Initialize Firebase Admin SDK
    if (!admin.apps.length) {
      this.firebaseApp = admin.initializeApp({
        credential: admin.credential.cert({
          projectId: process.env.FIREBASE_PROJECT_ID,
          clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
          privateKey: process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n'),
        }),
      });
    } else {
      this.firebaseApp = admin.app();
    }
  }

  async sendNotification(notification: NotificationRequest): Promise<void> {
    try {
      // Get FCM token from database (you'll need to implement this)
      const fcmToken = await this.getFCMToken(notification.userId);
      
      if (!fcmToken) {
        console.warn(`No FCM token found for user ${notification.userId}`);
        return;
      }

      const message: FCMNotification = {
        token: fcmToken,
        notification: {
          title: notification.title,
          body: notification.body,
        },
        data: notification.data ? this.convertToStringMap(notification.data) : undefined,
      };

      const response = await admin.messaging().send(message);
      console.log('Successfully sent message:', response);
    } catch (error) {
      console.error('Error sending notification:', error);
      throw new Error('Failed to send notification');
    }
  }

  async sendBulkNotifications(notifications: NotificationRequest[]): Promise<void> {
    try {
      const messages = await Promise.all(
        notifications.map(async (notification) => {
          const fcmToken = await this.getFCMToken(notification.userId);
          
          if (!fcmToken) {
            return null;
          }

          return {
            token: fcmToken,
            notification: {
              title: notification.title,
              body: notification.body,
            },
            data: notification.data ? this.convertToStringMap(notification.data) : undefined,
          };
        })
      );

      const validMessages = messages.filter((msg): msg is FCMNotification => msg !== null);
      
      if (validMessages.length === 0) {
        console.warn('No valid FCM tokens found for bulk notification');
        return;
      }

      const response = await admin.messaging().sendAll(validMessages);
      console.log(`Successfully sent ${response.successCount} messages`);
      
      if (response.failureCount > 0) {
        console.error(`Failed to send ${response.failureCount} messages`);
      }
    } catch (error) {
      console.error('Error sending bulk notifications:', error);
      throw new Error('Failed to send bulk notifications');
    }
  }

  async sendTopicNotification(topic: string, title: string, body: string, data?: Record<string, any>): Promise<void> {
    try {
      const message = {
        topic,
        notification: {
          title,
          body,
        },
        data: data ? this.convertToStringMap(data) : undefined,
      };

      const response = await admin.messaging().send(message);
      console.log('Successfully sent topic message:', response);
    } catch (error) {
      console.error('Error sending topic notification:', error);
      throw new Error('Failed to send topic notification');
    }
  }

  private async getFCMToken(userId: string): Promise<string | null> {
    // This should query your database to get the FCM token for the user
    // For now, returning null as placeholder
    // You'll need to implement this based on your database schema
    return null;
  }

  private convertToStringMap(data: Record<string, any>): Record<string, string> {
    const stringMap: Record<string, string> = {};
    for (const [key, value] of Object.entries(data)) {
      stringMap[key] = String(value);
    }
    return stringMap;
  }
}
