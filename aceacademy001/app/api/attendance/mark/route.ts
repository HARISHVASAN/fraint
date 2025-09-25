import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { attendanceSchema } from '@/lib/validations';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Attendance from '@/models/Attendance';

export async function POST(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || (session.user.role !== 'teacher' && session.user.role !== 'admin')) {
      return errorResponse('Unauthorized', 401);
    }

    const body = await request.json();
    const validatedData = attendanceSchema.parse(body);

    await connectDB();

    // Check if attendance already exists for this student, subject, and date
    const existingAttendance = await Attendance.findOne({
      studentId: validatedData.studentId,
      subjectId: validatedData.subjectId,
      date: new Date(validatedData.date),
    });

    if (existingAttendance) {
      // Update existing attendance
      existingAttendance.status = validatedData.status;
      existingAttendance.remarks = validatedData.remarks;
      existingAttendance.teacherId = validatedData.teacherId;
      existingAttendance.classSectionId = validatedData.classSectionId;
      
      await existingAttendance.save();
      
      return successResponse(existingAttendance, 'Attendance updated successfully');
    } else {
      // Create new attendance record
      const attendance = new Attendance({
        ...validatedData,
        date: new Date(validatedData.date),
      });

      await attendance.save();
      
      return successResponse(attendance, 'Attendance marked successfully');
    }
  } catch (error: any) {
    if (error.name === 'ZodError') {
      return errorResponse('Validation error: ' + error.errors.map((e: any) => e.message).join(', '));
    }
    
    console.error('Mark attendance error:', error);
    return serverErrorResponse('Failed to mark attendance');
  }
}


