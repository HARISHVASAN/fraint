import mongoose, { Document, Schema } from 'mongoose';

export interface IAttendance extends Document {
  _id: string;
  studentId: string;
  classSectionId: string;
  subjectId: string;
  teacherId: string;
  date: Date;
  status: 'present' | 'absent' | 'late' | 'excused';
  remarks?: string;
  createdAt: Date;
  updatedAt: Date;
}

const AttendanceSchema = new Schema<IAttendance>({
  studentId: {
    type: String,
    required: true,
  },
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
  date: {
    type: Date,
    required: true,
  },
  status: {
    type: String,
    enum: ['present', 'absent', 'late', 'excused'],
    required: true,
  },
  remarks: {
    type: String,
  },
}, {
  timestamps: true,
});

// Indexes for efficient queries
AttendanceSchema.index({ studentId: 1, date: 1 });
AttendanceSchema.index({ classSectionId: 1, date: 1 });
AttendanceSchema.index({ teacherId: 1, date: 1 });
AttendanceSchema.index({ subjectId: 1, date: 1 });

export default mongoose.models.Attendance || mongoose.model<IAttendance>('Attendance', AttendanceSchema);

