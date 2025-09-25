import mongoose, { Document, Schema } from 'mongoose';

export interface ISchedule extends Document {
  _id: string;
  classSectionId: string;
  subjectId: string;
  teacherId: string;
  roomId?: string;
  day: 'monday' | 'tuesday' | 'wednesday' | 'thursday' | 'friday' | 'saturday' | 'sunday';
  slot: number;
  startTime: string;
  endTime: string;
  academicYear: string;
  semester: string;
  isPublished: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const ScheduleSchema = new Schema<ISchedule>({
  classSectionId: {
    type: String,
    required: true,
  },
  subjectId: {
    type: String,
    required: true,
  },
  teacherId: {
    type: String,
    required: true,
  },
  roomId: {
    type: String,
  },
  day: {
    type: String,
    enum: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'],
    required: true,
  },
  slot: {
    type: Number,
    required: true,
    min: 1,
    max: 10,
  },
  startTime: {
    type: String,
    required: true,
  },
  endTime: {
    type: String,
    required: true,
  },
  academicYear: {
    type: String,
    required: true,
  },
  semester: {
    type: String,
    required: true,
  },
  isPublished: {
    type: Boolean,
    default: false,
  },
}, {
  timestamps: true,
});

// Indexes for efficient queries
ScheduleSchema.index({ classSectionId: 1, day: 1, slot: 1 });
ScheduleSchema.index({ teacherId: 1, day: 1, slot: 1 });
ScheduleSchema.index({ roomId: 1, day: 1, slot: 1 });
ScheduleSchema.index({ academicYear: 1, semester: 1 });
ScheduleSchema.index({ isPublished: 1 });

export default mongoose.models.Schedule || mongoose.model<ISchedule>('Schedule', ScheduleSchema);

