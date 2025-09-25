import mongoose, { Document, Schema } from 'mongoose';

export interface IAnalyticsSnapshot extends Document {
  date: Date;
  totalStudents: number;
  totalTeachers: number;
  totalClasses: number;
  attendanceRate: number;
  assignmentCompletionRate: number;
  averageGrade: number;
  createdAt: Date;
  updatedAt: Date;
}

const AnalyticsSnapshotSchema = new Schema<IAnalyticsSnapshot>({
  date: {
    type: Date,
    required: true,
    default: Date.now,
  },
  totalStudents: {
    type: Number,
    required: true,
    min: 0,
  },
  totalTeachers: {
    type: Number,
    required: true,
    min: 0,
  },
  totalClasses: {
    type: Number,
    required: true,
    min: 0,
  },
  attendanceRate: {
    type: Number,
    required: true,
    min: 0,
    max: 100,
  },
  assignmentCompletionRate: {
    type: Number,
    required: true,
    min: 0,
    max: 100,
  },
  averageGrade: {
    type: Number,
    required: true,
    min: 0,
    max: 100,
  },
}, {
  timestamps: true,
});

// Create indexes for efficient querying
AnalyticsSnapshotSchema.index({ date: -1 });
AnalyticsSnapshotSchema.index({ createdAt: -1 });

export default mongoose.model<IAnalyticsSnapshot>('AnalyticsSnapshot', AnalyticsSnapshotSchema);

