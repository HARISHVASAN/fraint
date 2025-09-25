import mongoose, { Document, Schema } from 'mongoose';

export interface IAssignment extends Document {
  _id: string;
  title: string;
  description: string;
  subjectId: string;
  teacherId: string;
  classSectionId: string;
  dueDate: Date;
  maxMarks: number;
  instructions?: string;
  attachments?: string[];
  isPublished: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const AssignmentSchema = new Schema<IAssignment>({
  title: {
    type: String,
    required: true,
    trim: true,
  },
  description: {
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
  classSectionId: {
    type: String,
    required: true,
  },
  dueDate: {
    type: Date,
    required: true,
  },
  maxMarks: {
    type: Number,
    required: true,
    min: 1,
    max: 100,
  },
  instructions: {
    type: String,
  },
  attachments: [{
    type: String,
  }],
  isPublished: {
    type: Boolean,
    default: false,
  },
}, {
  timestamps: true,
});

// Indexes for efficient queries
AssignmentSchema.index({ teacherId: 1 });
AssignmentSchema.index({ classSectionId: 1 });
AssignmentSchema.index({ subjectId: 1 });
AssignmentSchema.index({ dueDate: 1 });
AssignmentSchema.index({ isPublished: 1 });

export default mongoose.models.Assignment || mongoose.model<IAssignment>('Assignment', AssignmentSchema);

