import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Schedule from '@/models/Schedule';

export async function GET(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session) {
      return errorResponse('Unauthorized', 401);
    }

    const { searchParams } = new URL(request.url);
    const classSectionId = searchParams.get('classSectionId');
    const academicYear = searchParams.get('academicYear');
    const semester = searchParams.get('semester');

    if (!classSectionId) {
      return errorResponse('Class section ID is required');
    }

    await connectDB();

    let query: any = {
      classSectionId,
      isPublished: true,
    };

    if (academicYear) {
      query.academicYear = academicYear;
    }

    if (semester) {
      query.semester = semester;
    }

    const schedules = await Schedule.find(query)
      .populate('subjectId', 'name code')
      .populate('teacherId', 'firstName lastName')
      .populate('roomId', 'name')
      .sort({ day: 1, slot: 1 });

    // Group schedules by day
    const scheduleByDay = schedules.reduce((acc: any, schedule: any) => {
      if (!acc[schedule.day]) {
        acc[schedule.day] = [];
      }
      acc[schedule.day].push(schedule);
      return acc;
    }, {});

    return successResponse({
      schedules: scheduleByDay,
      totalPeriods: schedules.length,
    });
  } catch (error) {
    console.error('Schedule by class error:', error);
    return serverErrorResponse('Failed to fetch schedule by class');
  }
}


