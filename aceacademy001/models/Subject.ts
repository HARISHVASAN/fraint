import mongoose, { Document, Schema } from 'mongoose';

export interface ISubject extends Document {
  _id: string;
  name: string;
  code: string;
  description?: string;
  credits: number;
  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const SubjectSchema = new Schema<ISubject>({
  name: {
    type: String,
    required: true,
    trim: true,
  },
  code: {
    type: String,
    required: true,
    unique: true,
    trim: true,
    uppercase: true,
  },
  description: {
    type: String,
  },
  credits: {
    type: Number,
    required: true,
    min: 1,
    max: 10,
  },
  isActive: {
    type: Boolean,
    default: true,
  },
}, {
  timestamps: true,
});

// Indexes for efficient queries
SubjectSchema.index({ code: 1 });
SubjectSchema.index({ isActive: 1 });

export default mongoose.models.Subject || mongoose.model<ISubject>('Subject', SubjectSchema);

