import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Attendance from '@/models/Attendance';
import Enrollment from '@/models/Enrollment';

export async function GET(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session) {
      return errorResponse('Unauthorized', 401);
    }

    const { searchParams } = new URL(request.url);
    const studentId = searchParams.get('studentId');
    const classSectionId = searchParams.get('classSectionId');
    const startDate = searchParams.get('startDate');
    const endDate = searchParams.get('endDate');

    await connectDB();

    let query: any = {};

    // Build query based on user role and parameters
    if (session.user.role === 'student') {
      // Get student's class section
      const enrollment = await Enrollment.findOne({
        studentId: session.user.id,
        status: 'active'
      });
      
      if (!enrollment) {
        return errorResponse('No active enrollment found', 404);
      }
      
      query.studentId = session.user.id;
      query.classSectionId = enrollment.classSectionId;
    } else if (session.user.role === 'teacher') {
      query.teacherId = session.user.id;
    } else if (session.user.role === 'admin') {
      // Admin can query any student or class
      if (studentId) {
        query.studentId = studentId;
      }
      if (classSectionId) {
        query.classSectionId = classSectionId;
      }
    }

    // Add date range if provided
    if (startDate && endDate) {
      query.date = {
        $gte: new Date(startDate),
        $lte: new Date(endDate),
      };
    } else {
      // Default to last 30 days
      const thirtyDaysAgo = new Date();
      thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);
      query.date = { $gte: thirtyDaysAgo };
    }

    // Get attendance records
    const attendanceRecords = await Attendance.find(query)
      .populate('studentId', 'firstName lastName')
      .populate('subjectId', 'name code')
      .populate('teacherId', 'firstName lastName')
      .populate('classSectionId', 'name grade section')
      .sort({ date: -1 });

    // Calculate summary statistics
    const summary = await Attendance.aggregate([
      { $match: query },
      {
        $group: {
          _id: '$status',
          count: { $sum: 1 }
        }
      }
    ]);

    const totalRecords = summary.reduce((sum, item) => sum + item.count, 0);
    const presentCount = summary.find(item => item._id === 'present')?.count || 0;
    const absentCount = summary.find(item => item._id === 'absent')?.count || 0;
    const lateCount = summary.find(item => item._id === 'late')?.count || 0;
    const excusedCount = summary.find(item => item._id === 'excused')?.count || 0;

    const attendancePercentage = totalRecords > 0 ? (presentCount / totalRecords) * 100 : 0;

    return successResponse({
      records: attendanceRecords,
      summary: {
        total: totalRecords,
        present: presentCount,
        absent: absentCount,
        late: lateCount,
        excused: excusedCount,
        attendancePercentage: Math.round(attendancePercentage),
      },
    });
  } catch (error) {
    console.error('Attendance summary error:', error);
    return serverErrorResponse('Failed to fetch attendance summary');
  }
}


