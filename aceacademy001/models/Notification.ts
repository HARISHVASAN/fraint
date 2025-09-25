import mongoose, { Document, Schema } from 'mongoose';

export interface INotification extends Document {
  _id: string;
  title: string;
  message: string;
  recipientId: string;
  type: 'assignment' | 'attendance' | 'schedule' | 'general' | 'meeting';
  isRead: boolean;
  relatedId?: string;
  createdAt: Date;
  updatedAt: Date;
}

const NotificationSchema = new Schema<INotification>({
  title: {
    type: String,
    required: true,
    trim: true,
  },
  message: {
    type: String,
    required: true,
  },
  recipientId: {
    type: String,
    required: true,
  },
  type: {
    type: String,
    enum: ['assignment', 'attendance', 'schedule', 'general', 'meeting'],
    required: true,
  },
  isRead: {
    type: Boolean,
    default: false,
  },
  relatedId: {
    type: String,
  },
}, {
  timestamps: true,
});

// Indexes for efficient queries
NotificationSchema.index({ recipientId: 1, isRead: 1 });
NotificationSchema.index({ type: 1 });
NotificationSchema.index({ createdAt: -1 });

export default mongoose.models.Notification || mongoose.model<INotification>('Notification', NotificationSchema);

