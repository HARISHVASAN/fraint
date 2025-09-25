import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import ClassSection from '@/models/ClassSection';
import Attendance from '@/models/Attendance';
import Assignment from '@/models/Assignment';
import Schedule from '@/models/Schedule';
import Submission from '@/models/Submission';

export async function GET(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || (session.user.role !== 'teacher' && session.user.role !== 'admin')) {
      return errorResponse('Unauthorized', 401);
    }

    await connectDB();

    const teacherId = session.user.id;

    // Get teacher's classes
    const classes = await ClassSection.find({ 
      classTeacherId: teacherId,
      isActive: true 
    }).select('name grade section capacity');

    // Get today's schedule
    const today = new Date();
    const dayNames = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
    const todayDay = dayNames[today.getDay()];

    const todaySchedule = await Schedule.find({
      teacherId,
      day: todayDay,
      isPublished: true,
    }).populate('classSectionId', 'name grade section')
      .populate('subjectId', 'name code')
      .sort({ slot: 1 });

    // Get pending assignments to grade
    const pendingGrading = await Submission.aggregate([
      {
        $lookup: {
          from: 'assignments',
          localField: 'assignmentId',
          foreignField: '_id',
          as: 'assignment'
        }
      },
      {
        $unwind: '$assignment'
      },
      {
        $match: {
          'assignment.teacherId': teacherId,
          status: 'submitted'
        }
      },
      {
        $lookup: {
          from: 'users',
          localField: 'studentId',
          foreignField: '_id',
          as: 'student'
        }
      },
      {
        $unwind: '$student'
      },
      {
        $project: {
          _id: 1,
          submittedAt: 1,
          'assignment.title': 1,
          'assignment.dueDate': 1,
          'student.firstName': 1,
          'student.lastName': 1,
        }
      },
      {
        $sort: { submittedAt: -1 }
      },
      {
        $limit: 10
      }
    ]);

    // Get attendance stats for teacher's classes
    const attendanceStats = await Attendance.aggregate([
      {
        $match: {
          teacherId,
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

    return successResponse({
      classes,
      todaySchedule,
      pendingGrading,
      attendanceStats,
    });
  } catch (error) {
    console.error('Teacher dashboard error:', error);
    return serverErrorResponse('Failed to fetch teacher dashboard data');
  }
}


