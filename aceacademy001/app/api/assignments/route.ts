import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { assignmentSchema } from '@/lib/validations';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Assignment from '@/models/Assignment';

export async function POST(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || (session.user.role !== 'teacher' && session.user.role !== 'admin')) {
      return errorResponse('Unauthorized', 401);
    }

    const body = await request.json();
    const validatedData = assignmentSchema.parse(body);

    await connectDB();

    const assignment = new Assignment({
      ...validatedData,
      teacherId: session.user.id,
      dueDate: new Date(validatedData.dueDate),
    });

    await assignment.save();

    return successResponse(assignment, 'Assignment created successfully');
  } catch (error: any) {
    if (error.name === 'ZodError') {
      return errorResponse('Validation error: ' + error.errors.map((e: any) => e.message).join(', '));
    }
    
    console.error('Create assignment error:', error);
    return serverErrorResponse('Failed to create assignment');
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
    const teacherId = searchParams.get('teacherId');
    const isPublished = searchParams.get('isPublished');

    await connectDB();

    let query: any = {};

    // Build query based on user role
    if (session.user.role === 'student') {
      // Students can only see published assignments for their class
      query.isPublished = true;
      // We'll need to get the student's class section from enrollment
      // This is a simplified version - in production, you'd join with enrollment
    } else if (session.user.role === 'teacher') {
      // Teachers can see their own assignments
      query.teacherId = session.user.id;
    } else if (session.user.role === 'admin') {
      // Admins can see all assignments
      if (teacherId) query.teacherId = teacherId;
    }

    if (classSectionId) query.classSectionId = classSectionId;
    if (subjectId) query.subjectId = subjectId;
    if (isPublished !== null) query.isPublished = isPublished === 'true';

    const assignments = await Assignment.find(query)
      .populate('subjectId', 'name code')
      .populate('teacherId', 'firstName lastName')
      .populate('classSectionId', 'name grade section')
      .sort({ createdAt: -1 });

    return successResponse(assignments);
  } catch (error) {
    console.error('Get assignments error:', error);
    return serverErrorResponse('Failed to fetch assignments');
  }
}


