import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { submissionSchema } from '@/lib/validations';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Submission from '@/models/Submission';
import Assignment from '@/models/Assignment';

export async function POST(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || (session.user.role !== 'student' && session.user.role !== 'admin')) {
      return errorResponse('Unauthorized', 401);
    }

    const body = await request.json();
    const validatedData = submissionSchema.parse(body);

    await connectDB();

    // Check if assignment exists and is published
    const assignment = await Assignment.findById(validatedData.assignmentId);
    if (!assignment) {
      return errorResponse('Assignment not found', 404);
    }

    if (!assignment.isPublished) {
      return errorResponse('Assignment is not published', 400);
    }

    // Check if due date has passed
    const now = new Date();
    const dueDate = new Date(assignment.dueDate);
    const isLate = now > dueDate;

    // Check if submission already exists
    const existingSubmission = await Submission.findOne({
      assignmentId: validatedData.assignmentId,
      studentId: session.user.id,
    });

    if (existingSubmission) {
      return errorResponse('Submission already exists for this assignment', 409);
    }

    const submission = new Submission({
      ...validatedData,
      studentId: session.user.id,
      status: isLate ? 'late' : 'submitted',
    });

    await submission.save();

    return successResponse(submission, 'Submission created successfully');
  } catch (error: any) {
    if (error.name === 'ZodError') {
      return errorResponse('Validation error: ' + error.errors.map((e: any) => e.message).join(', '));
    }
    
    console.error('Create submission error:', error);
    return serverErrorResponse('Failed to create submission');
  }
}

export async function GET(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session) {
      return errorResponse('Unauthorized', 401);
    }

    const { searchParams } = new URL(request.url);
    const assignmentId = searchParams.get('assignmentId');
    const studentId = searchParams.get('studentId');

    await connectDB();

    let query: any = {};

    if (session.user.role === 'student') {
      // Students can only see their own submissions
      query.studentId = session.user.id;
    } else if (session.user.role === 'teacher') {
      // Teachers can see submissions for their assignments
      if (assignmentId) {
        const assignment = await Assignment.findById(assignmentId);
        if (!assignment || assignment.teacherId.toString() !== session.user.id) {
          return errorResponse('Unauthorized to view these submissions', 403);
        }
        query.assignmentId = assignmentId;
      }
    } else if (session.user.role === 'admin') {
      // Admins can see all submissions
      if (assignmentId) query.assignmentId = assignmentId;
      if (studentId) query.studentId = studentId;
    }

    const submissions = await Submission.find(query)
      .populate('assignmentId', 'title dueDate maxMarks')
      .populate('studentId', 'firstName lastName')
      .sort({ submittedAt: -1 });

    return successResponse(submissions);
  } catch (error) {
    console.error('Get submissions error:', error);
    return serverErrorResponse('Failed to fetch submissions');
  }
}


