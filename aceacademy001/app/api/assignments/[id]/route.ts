import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Assignment from '@/models/Assignment';
import Submission from '@/models/Submission';

export async function GET(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session) {
      return errorResponse('Unauthorized', 401);
    }

    await connectDB();

    const assignment = await Assignment.findById(params.id)
      .populate('subjectId', 'name code')
      .populate('teacherId', 'firstName lastName')
      .populate('classSectionId', 'name grade section');

    if (!assignment) {
      return errorResponse('Assignment not found', 404);
    }

    // Check if user has access to this assignment
    if (session.user.role === 'student') {
      // Students can only see published assignments
      if (!assignment.isPublished) {
        return errorResponse('Assignment not found', 404);
      }
    } else if (session.user.role === 'teacher') {
      // Teachers can only see their own assignments
      if (assignment.teacherId._id.toString() !== session.user.id) {
        return errorResponse('Unauthorized to view this assignment', 403);
      }
    }

    // Get submissions if user is teacher or admin
    let submissions = null;
    if (session.user.role === 'teacher' || session.user.role === 'admin') {
      submissions = await Submission.find({ assignmentId: params.id })
        .populate('studentId', 'firstName lastName')
        .sort({ submittedAt: -1 });
    } else if (session.user.role === 'student') {
      // Students can only see their own submission
      submissions = await Submission.find({ 
        assignmentId: params.id,
        studentId: session.user.id 
      });
    }

    return successResponse({
      assignment,
      submissions,
    });
  } catch (error) {
    console.error('Get assignment error:', error);
    return serverErrorResponse('Failed to fetch assignment');
  }
}

export async function PUT(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || (session.user.role !== 'teacher' && session.user.role !== 'admin')) {
      return errorResponse('Unauthorized', 401);
    }

    const body = await request.json();
    const { isPublished } = body;

    await connectDB();

    const assignment = await Assignment.findById(params.id);

    if (!assignment) {
      return errorResponse('Assignment not found', 404);
    }

    // Check if teacher owns this assignment
    if (session.user.role === 'teacher' && assignment.teacherId.toString() !== session.user.id) {
      return errorResponse('Unauthorized to modify this assignment', 403);
    }

    assignment.isPublished = isPublished;
    await assignment.save();

    return successResponse(assignment, 'Assignment updated successfully');
  } catch (error) {
    console.error('Update assignment error:', error);
    return serverErrorResponse('Failed to update assignment');
  }
}


