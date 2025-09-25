import mongoose, { Document, Schema } from 'mongoose';

export interface ISubmission extends Document {
  _id: string;
  assignmentId: string;
  studentId: string;
  content: string;
  attachments?: string[];
  submittedAt: Date;
  marksObtained?: number;
  feedback?: string;
  status: 'submitted' | 'graded' | 'late';
  createdAt: Date;
  updatedAt: Date;
}

const SubmissionSchema = new Schema<ISubmission>({
  assignmentId: {
    type: String,
    required: true,
  },
  studentId: {
    type: String,
    required: true,
  },
  content: {
    type: String,
    required: true,
  },
  attachments: [{
    type: String,
  }],
  submittedAt: {
    type: Date,
    default: Date.now,
  },
  marksObtained: {
    type: Number,
    min: 0,
  },
  feedback: {
    type: String,
  },
  status: {
    type: String,
    enum: ['submitted', 'graded', 'late'],
    default: 'submitted',
  },
}, {
  timestamps: true,
});

// Indexes for efficient queries
SubmissionSchema.index({ assignmentId: 1, studentId: 1 }, { unique: true });
SubmissionSchema.index({ studentId: 1 });
SubmissionSchema.index({ status: 1 });

export default mongoose.models.Submission || mongoose.model<ISubmission>('Submission', SubmissionSchema);

