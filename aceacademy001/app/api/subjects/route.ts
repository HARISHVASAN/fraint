import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { subjectSchema } from '@/lib/validations';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Subject from '@/models/Subject';

export async function GET(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session) {
      return errorResponse('Unauthorized', 401);
    }

    const { searchParams } = new URL(request.url);
    const isActive = searchParams.get('isActive');

    await connectDB();

    let query: any = {};

    if (isActive !== null) {
      query.isActive = isActive === 'true';
    }

    const subjects = await Subject.find(query).sort({ name: 1 });

    return successResponse(subjects);
  } catch (error) {
    console.error('Get subjects error:', error);
    return serverErrorResponse('Failed to fetch subjects');
  }
}

export async function POST(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || (session.user.role !== 'admin' && session.user.role !== 'teacher')) {
      return errorResponse('Unauthorized', 401);
    }

    const body = await request.json();
    const validatedData = subjectSchema.parse(body);

    await connectDB();

    const subject = new Subject(validatedData);
    await subject.save();

    return successResponse(subject, 'Subject created successfully');
  } catch (error: any) {
    if (error.name === 'ZodError') {
      return errorResponse('Validation error: ' + error.errors.map((e: any) => e.message).join(', '));
    }
    
    console.error('Create subject error:', error);
    return serverErrorResponse('Failed to create subject');
  }
}


