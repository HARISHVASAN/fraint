import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { noteSchema } from '@/lib/validations';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Note from '@/models/Note';

export async function POST(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session) {
      return errorResponse('Unauthorized', 401);
    }

    const body = await request.json();
    const validatedData = noteSchema.parse(body);

    await connectDB();

    const note = new Note({
      ...validatedData,
      authorId: session.user.id,
    });

    await note.save();

    return successResponse(note, 'Note created successfully');
  } catch (error: any) {
    if (error.name === 'ZodError') {
      return errorResponse('Validation error: ' + error.errors.map((e: any) => e.message).join(', '));
    }
    
    console.error('Create note error:', error);
    return serverErrorResponse('Failed to create note');
  }
}

export async function GET(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session) {
      return errorResponse('Unauthorized', 401);
    }

    const { searchParams } = new URL(request.url);
    const classSectionId = searchParams.get('classSectionId');
    const subjectId = searchParams.get('subjectId');
    const authorId = searchParams.get('authorId');
    const isPublic = searchParams.get('isPublic');
    const tags = searchParams.get('tags');

    await connectDB();

    let query: any = {};

    // Build query based on user role and filters
    if (session.user.role === 'student') {
      // Students can see public notes and notes for their class/subject
      query.$or = [
        { isPublic: true },
        { classSectionId: { $exists: true } }, // Notes for their class
      ];
    } else if (session.user.role === 'teacher') {
      // Teachers can see their own notes, public notes, and notes for their subjects
      query.$or = [
        { authorId: session.user.id },
        { isPublic: true },
        { subjectId: { $exists: true } },
      ];
    } else if (session.user.role === 'admin') {
      // Admins can see all notes
      if (authorId) query.authorId = authorId;
    }

    if (classSectionId) query.classSectionId = classSectionId;
    if (subjectId) query.subjectId = subjectId;
    if (isPublic !== null) query.isPublic = isPublic === 'true';
    if (tags) {
      const tagArray = tags.split(',');
      query.tags = { $in: tagArray };
    }

    const notes = await Note.find(query)
      .populate('authorId', 'firstName lastName')
      .populate('classSectionId', 'name grade section')
      .populate('subjectId', 'name code')
      .sort({ createdAt: -1 });

    return successResponse(notes);
  } catch (error) {
    console.error('Get notes error:', error);
    return serverErrorResponse('Failed to fetch notes');
  }
}


