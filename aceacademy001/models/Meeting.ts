import mongoose, { Document, Schema } from 'mongoose';

export interface IMeeting extends Document {
  _id: string;
  title: string;
  description?: string;
  organizerId: string;
  participants: string[];
  startTime: Date;
  endTime: Date;
  meetingLink?: string;
  meetingId?: string;
  status: 'scheduled' | 'ongoing' | 'completed' | 'cancelled';
  createdAt: Date;
  updatedAt: Date;
}

const MeetingSchema = new Schema<IMeeting>({
  title: {
    type: String,
    required: true,
    trim: true,
  },
  description: {
    type: String,
  },
  organizerId: {
    type: String,
    required: true,
  },
  participants: [{
    type: String,
  }],
  startTime: {
    type: Date,
    required: true,
  },
  endTime: {
    type: Date,
    required: true,
  },
  meetingLink: {
    type: String,
  },
  meetingId: {
    type: String,
  },
  status: {
    type: String,
    enum: ['scheduled', 'ongoing', 'completed', 'cancelled'],
    default: 'scheduled',
  },
}, {
  timestamps: true,
});

// Indexes for efficient queries
MeetingSchema.index({ organizerId: 1 });
MeetingSchema.index({ participants: 1 });
MeetingSchema.index({ startTime: 1 });
MeetingSchema.index({ status: 1 });

export default mongoose.models.Meeting || mongoose.model<IMeeting>('Meeting', MeetingSchema);

