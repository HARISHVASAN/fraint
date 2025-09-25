import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import User from '@/models/User';
import ClassSection from '@/models/ClassSection';
import Subject from '@/models/Subject';
import Attendance from '@/models/Attendance';
import Assignment from '@/models/Assignment';
import Schedule from '@/models/Schedule';

export async function GET(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || session.user.role !== 'admin') {
      return errorResponse('Unauthorized', 401);
    }

    await connectDB();

    // Get counts
    const [
      totalStudents,
      totalTeachers,
      totalClasses,
      totalSubjects,
      totalAssignments,
      publishedSchedules,
      todayAttendance,
    ] = await Promise.all([
      User.countDocuments({ role: 'student', isActive: true }),
      User.countDocuments({ role: 'teacher', isActive: true }),
      ClassSection.countDocuments({ isActive: true }),
      Subject.countDocuments({ isActive: true }),
      Assignment.countDocuments({ isPublished: true }),
      Schedule.countDocuments({ isPublished: true }),
      Attendance.countDocuments({ 
        date: { 
          $gte: new Date(new Date().setHours(0, 0, 0, 0)),
          $lt: new Date(new Date().setHours(23, 59, 59, 999))
        }
      }),
    ]);

    // Get recent activities
    const recentUsers = await User.find({ isActive: true })
      .sort({ createdAt: -1 })
      .limit(5)
      .select('firstName lastName email role createdAt');

    const recentClasses = await ClassSection.find({ isActive: true })
      .sort({ createdAt: -1 })
      .limit(5)
      .select('name grade section academicYear createdAt');

    const recentAssignments = await Assignment.find({ isPublished: true })
      .sort({ createdAt: -1 })
      .limit(5)
      .select('title dueDate maxMarks createdAt');

    return successResponse({
      stats: {
        totalStudents,
        totalTeachers,
        totalClasses,
        totalSubjects,
        totalAssignments,
        publishedSchedules,
        todayAttendance,
      },
      recentActivities: {
        users: recentUsers,
        classes: recentClasses,
        assignments: recentAssignments,
      },
    });
  } catch (error) {
    console.error('Admin dashboard error:', error);
    return serverErrorResponse('Failed to fetch admin dashboard data');
  }
}


