import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Enrollment from '@/models/Enrollment';
import Attendance from '@/models/Attendance';
import Assignment from '@/models/Assignment';
import Schedule from '@/models/Schedule';
import Submission from '@/models/Submission';

export async function GET(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || (session.user.role !== 'student' && session.user.role !== 'admin')) {
      return errorResponse('Unauthorized', 401);
    }

    await connectDB();

    const studentId = session.user.id;

    // Get student's current enrollment
    const enrollment = await Enrollment.findOne({
      studentId,
      status: 'active'
    }).populate('classSectionId', 'name grade section');

    if (!enrollment) {
      return errorResponse('No active enrollment found', 404);
    }

    const classSectionId = enrollment.classSectionId._id;

    // Get today's schedule
    const today = new Date();
    const dayNames = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
    const todayDay = dayNames[today.getDay()];

    const todaySchedule = await Schedule.find({
      classSectionId,
      day: todayDay,
      isPublished: true,
    }).populate('subjectId', 'name code')
      .populate('teacherId', 'firstName lastName')
      .sort({ slot: 1 });

    // Get pending assignments
    const pendingAssignments = await Assignment.find({
      classSectionId,
      isPublished: true,
      dueDate: { $gte: new Date() }
    }).populate('subjectId', 'name code')
      .populate('teacherId', 'firstName lastName')
      .sort({ dueDate: 1 })
      .limit(10);

    // Get submitted assignments
    const submittedAssignments = await Submission.find({
      studentId,
      status: { $in: ['submitted', 'graded'] }
    }).populate('assignmentId', 'title dueDate maxMarks')
      .sort({ submittedAt: -1 })
      .limit(10);

    // Get attendance summary
    const attendanceSummary = await Attendance.aggregate([
      {
        $match: {
          studentId,
          date: {
            $gte: new Date(new Date().setDate(new Date().getDate() - 30))
          }
        }
      },
      {
        $group: {
          _id: '$status',
          count: { $sum: 1 }
        }
      }
    ]);

    // Calculate attendance percentage
    const totalAttendance = attendanceSummary.reduce((sum, item) => sum + item.count, 0);
    const presentCount = attendanceSummary.find(item => item._id === 'present')?.count || 0;
    const attendancePercentage = totalAttendance > 0 ? (presentCount / totalAttendance) * 100 : 0;

    return successResponse({
      enrollment,
      todaySchedule,
      pendingAssignments,
      submittedAssignments,
      attendanceSummary,
      attendancePercentage: Math.round(attendancePercentage),
    });
  } catch (error) {
    console.error('Student dashboard error:', error);
    return serverErrorResponse('Failed to fetch student dashboard data');
  }
}


