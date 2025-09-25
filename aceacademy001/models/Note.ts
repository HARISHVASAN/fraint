import mongoose, { Document, Schema } from 'mongoose';

export interface INote extends Document {
  _id: string;
  title: string;
  content: string;
  authorId: string;
  classSectionId?: string;
  subjectId?: string;
  tags: string[];
  isPublic: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const NoteSchema = new Schema<INote>({
  title: {
    type: String,
    required: true,
    trim: true,
  },
  content: {
    type: String,
    required: true,
  },
  authorId: {
    type: String,
    required: true,
  },
  classSectionId: {
    type: String,
  },
  subjectId: {
    type: String,
  },
  tags: [{
    type: String,
  }],
  isPublic: {
    type: Boolean,
    default: false,
  },
}, {
  timestamps: true,
});

// Indexes for efficient queries
NoteSchema.index({ authorId: 1 });
NoteSchema.index({ classSectionId: 1 });
NoteSchema.index({ subjectId: 1 });
NoteSchema.index({ tags: 1 });
NoteSchema.index({ isPublic: 1 });

export default mongoose.models.Note || mongoose.model<INote>('Note', NoteSchema);

