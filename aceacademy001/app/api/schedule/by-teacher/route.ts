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
    const teacherId = searchParams.get('teacherId') || session.user.id;
    const academicYear = searchParams.get('academicYear');
    const semester = searchParams.get('semester');

    // Only allow teachers to view their own schedule, or admins to view any teacher's schedule
    if (session.user.role === 'teacher' && teacherId !== session.user.id) {
      return errorResponse('Unauthorized to view other teacher schedules', 403);
    }

    await connectDB();

    let query: any = {
      teacherId,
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
      .populate('classSectionId', 'name grade section')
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
    console.error('Schedule by teacher error:', error);
    return serverErrorResponse('Failed to fetch schedule by teacher');
  }
}


