import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { classSectionSchema } from '@/lib/validations';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import ClassSection from '@/models/ClassSection';

export async function GET(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session) {
      return errorResponse('Unauthorized', 401);
    }

    const { searchParams } = new URL(request.url);
    const grade = searchParams.get('grade');
    const academicYear = searchParams.get('academicYear');
    const isActive = searchParams.get('isActive');

    await connectDB();

    let query: any = {};

    if (grade) {
      query.grade = parseInt(grade);
    }

    if (academicYear) {
      query.academicYear = academicYear;
    }

    if (isActive !== null) {
      query.isActive = isActive === 'true';
    }

    const classes = await ClassSection.find(query)
      .populate('classTeacherId', 'firstName lastName')
      .sort({ grade: 1, section: 1 });

    return successResponse(classes);
  } catch (error) {
    console.error('Get classes error:', error);
    return serverErrorResponse('Failed to fetch classes');
  }
}

export async function POST(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || session.user.role !== 'admin') {
      return errorResponse('Unauthorized', 401);
    }

    const body = await request.json();
    const validatedData = classSectionSchema.parse(body);

    await connectDB();

    const classSection = new ClassSection({
      ...validatedData,
      academicYear: validatedData.academicYear || '2024-2025',
    });

    await classSection.save();

    return successResponse(classSection, 'Class section created successfully');
  } catch (error: any) {
    if (error.name === 'ZodError') {
      return errorResponse('Validation error: ' + error.errors.map((e: any) => e.message).join(', '));
    }
    
    console.error('Create class section error:', error);
    return serverErrorResponse('Failed to create class section');
  }
}


