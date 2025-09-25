import mongoose, { Document, Schema } from 'mongoose';

export interface IEnrollment extends Document {
  _id: string;
  studentId: string;
  classSectionId: string;
  academicYear: string;
  enrollmentDate: Date;
  status: 'active' | 'inactive' | 'graduated' | 'transferred';
  createdAt: Date;
  updatedAt: Date;
}

const EnrollmentSchema = new Schema<IEnrollment>({
  studentId: {
    type: String,
    required: true,
  },
  classSectionId: {
    type: String,
    required: true,
  },
  academicYear: {
    type: String,
    required: true,
  },
  enrollmentDate: {
    type: Date,
    default: Date.now,
  },
  status: {
    type: String,
    enum: ['active', 'inactive', 'graduated', 'transferred'],
    default: 'active',
  },
}, {
  timestamps: true,
});

// Indexes for efficient queries
EnrollmentSchema.index({ studentId: 1, academicYear: 1 });
EnrollmentSchema.index({ classSectionId: 1, academicYear: 1 });
EnrollmentSchema.index({ status: 1 });

export default mongoose.models.Enrollment || mongoose.model<IEnrollment>('Enrollment', EnrollmentSchema);

