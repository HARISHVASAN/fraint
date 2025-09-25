import { NextRequest } from 'next/server';
import { getServerSession } from 'next-auth';
import { authOptions } from '@/lib/auth';
import { timetableGenerationSchema } from '@/lib/validations';
import { successResponse, errorResponse, serverErrorResponse } from '@/lib/api-response';
import connectDB from '@/lib/db';
import Schedule from '@/models/Schedule';
import { spawn } from 'child_process';
import path from 'path';

export async function POST(request: NextRequest) {
  try {
    const session = await getServerSession(authOptions);
    
    if (!session || session.user.role !== 'admin') {
      return errorResponse('Unauthorized', 401);
    }

    const body = await request.json();
    const validatedData = timetableGenerationSchema.parse(body);

    await connectDB();

    // Call Python solver service
    const solverResult = await callPythonSolver(validatedData);

    if (!solverResult.success) {
      return errorResponse(solverResult.error || 'Failed to generate timetable', 400);
    }

    // Clear existing schedules for the academic year and semester
    await Schedule.deleteMany({
      academicYear: validatedData.academicYear,
      semester: validatedData.semester,
    });

    // Save new schedules
    const schedules = solverResult.data.map((schedule: any) => ({
      classSectionId: schedule.classId,
      subjectId: schedule.subjectId,
      teacherId: schedule.teacherId,
      roomId: schedule.roomId,
      day: schedule.day,
      slot: schedule.slot,
      startTime: schedule.startTime,
      endTime: schedule.endTime,
      academicYear: validatedData.academicYear,
      semester: validatedData.semester,
      isPublished: false,
    }));

    const savedSchedules = await Schedule.insertMany(schedules);

    return successResponse({
      schedules: savedSchedules,
      score: solverResult.score,
      warnings: solverResult.warnings || [],
    }, 'Timetable generated successfully');
  } catch (error: any) {
    if (error.name === 'ZodError') {
      return errorResponse('Validation error: ' + error.errors.map((e: any) => e.message).join(', '));
    }
    
    console.error('Schedule generation error:', error);
    return serverErrorResponse('Failed to generate schedule');
  }
}

async function callPythonSolver(data: any): Promise<any> {
  return new Promise((resolve) => {
    const pythonScript = path.join(process.cwd(), 'solver', 'timetable_solver.py');
    
    const python = spawn('python', [pythonScript], {
      stdio: ['pipe', 'pipe', 'pipe'],
      timeout: 20000, // 20 second timeout
    });

    let output = '';
    let errorOutput = '';

    python.stdout.on('data', (data) => {
      output += data.toString();
    });

    python.stderr.on('data', (data) => {
      errorOutput += data.toString();
    });

    python.on('close', (code) => {
      if (code === 0) {
        try {
          const result = JSON.parse(output);
          resolve(result);
        } catch (parseError) {
          resolve({
            success: false,
            error: 'Failed to parse solver output',
          });
        }
      } else {
        resolve({
          success: false,
          error: errorOutput || 'Solver process failed',
        });
      }
    });

    python.on('error', (error) => {
      resolve({
        success: false,
        error: `Failed to start solver: ${error.message}`,
      });
    });

    // Send input data to Python script
    python.stdin.write(JSON.stringify(data));
    python.stdin.end();
  });
}


