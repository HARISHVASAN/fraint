import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Schedule from '@/models/Schedule';

export async function POST(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || session.user.role !== 'admin') {
      return errorResponse('Unauthorized', 401);
    }

    const body = await request.json();
    const { academicYear, semester } = body;

    if (!academicYear || !semester) {
      return errorResponse('Academic year and semester are required');
    }

    await connectDB();

    // Publish schedules for the specified academic year and semester
    const result = await Schedule.updateMany(
      { academicYear, semester },
      { isPublished: true }
    );

    if (result.modifiedCount === 0) {
      return errorResponse('No schedules found to publish', 404);
    }

    return successResponse({
      publishedCount: result.modifiedCount,
    }, 'Schedule published successfully');
  } catch (error) {
    console.error('Schedule publish error:', error);
    return serverErrorResponse('Failed to publish schedule');
  }
}


