import mongoose, { Document, Schema } from 'mongoose';

export interface IClassSection extends Document {
  _id: string;
  name: string;
  grade: number;
  section: string;
  academicYear: string;
  capacity: number;
  roomId?: string;
  classTeacherId: string;
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const ClassSectionSchema = new Schema<IClassSection>({
  name: {
    type: String,
    required: true,
    trim: true,
  },
  grade: {
    type: Number,
    required: true,
    min: 1,
    max: 12,
  },
  section: {
    type: String,
    required: true,
    trim: true,
  },
  academicYear: {
    type: String,
    required: true,
  },
  capacity: {
    type: Number,
    required: true,
    min: 1,
    max: 50,
  },
  roomId: {
    type: String,
  },
  classTeacherId: {
    type: String,
    required: true,
  },
  isActive: {
    type: Boolean,
    default: true,
  },
}, {
  timestamps: true,
});

// Indexes for efficient queries
ClassSectionSchema.index({ grade: 1, section: 1, academicYear: 1 }, { unique: true });
ClassSectionSchema.index({ classTeacherId: 1 });
ClassSectionSchema.index({ isActive: 1 });

export default mongoose.models.ClassSection || mongoose.model<IClassSection>('ClassSection', ClassSectionSchema);

