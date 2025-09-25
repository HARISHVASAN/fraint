import { describe, it, expect } from 'vitest';
import { spawn } from 'child_process';
import path from 'path';

describe('Timetable Solver', () => {
  it('should solve a simple timetable problem', async () => {
    const testData = {
      classes: [
        { id: 'class1', name: 'Grade 9A', grade: 9, section: 'A', capacity: 25 },
        { id: 'class2', name: 'Grade 9B', grade: 9, section: 'B', capacity: 25 },
      ],
      subjects: [
        { id: 'math', name: 'Mathematics', code: 'MATH101', weeklyPeriods: 5, classId: 'class1' },
        { id: 'english', name: 'English', code: 'ENG101', weeklyPeriods: 4, classId: 'class1' },
        { id: 'science', name: 'Science', code: 'SCI101', weeklyPeriods: 4, classId: 'class1' },
      ],
      teachers: [
        {
          id: 'teacher1',
          name: 'John Smith',
          subjects: ['math'],
          availability: [
            { day: 'monday', slots: [1, 2, 3, 4, 5] },
            { day: 'tuesday', slots: [1, 2, 3, 4, 5] },
            { day: 'wednesday', slots: [1, 2, 3, 4, 5] },
            { day: 'thursday', slots: [1, 2, 3, 4, 5] },
            { day: 'friday', slots: [1, 2, 3, 4, 5] },
          ],
        },
        {
          id: 'teacher2',
          name: 'Sarah Johnson',
          subjects: ['english'],
          availability: [
            { day: 'monday', slots: [1, 2, 3, 4, 5] },
            { day: 'tuesday', slots: [1, 2, 3, 4, 5] },
            { day: 'wednesday', slots: [1, 2, 3, 4, 5] },
            { day: 'thursday', slots: [1, 2, 3, 4, 5] },
            { day: 'friday', slots: [1, 2, 3, 4, 5] },
          ],
        },
        {
          id: 'teacher3',
          name: 'Michael Brown',
          subjects: ['science'],
          availability: [
            { day: 'monday', slots: [1, 2, 3, 4, 5] },
            { day: 'tuesday', slots: [1, 2, 3, 4, 5] },
            { day: 'wednesday', slots: [1, 2, 3, 4, 5] },
            { day: 'thursday', slots: [1, 2, 3, 4, 5] },
            { day: 'friday', slots: [1, 2, 3, 4, 5] },
          ],
        },
      ],
      rooms: [
        { id: 'room1', name: 'Room 1', capacity: 30 },
        { id: 'room2', name: 'Room 2', capacity: 30 },
      ],
      timeSlots: [
        { slot: 1, startTime: '08:00', endTime: '08:45' },
        { slot: 2, startTime: '08:45', endTime: '09:30' },
        { slot: 3, startTime: '09:30', endTime: '10:15' },
        { slot: 4, startTime: '10:30', endTime: '11:15' },
        { slot: 5, startTime: '11:15', endTime: '12:00' },
      ],
      academicYear: '2024-2025',
      semester: 'Fall',
    };

    const result = await callPythonSolver(testData);

    expect(result.success).toBe(true);
    expect(result.data).toBeDefined();
    expect(Array.isArray(result.data)).toBe(true);
    expect(result.data.length).toBeGreaterThan(0);
  });

  it('should handle infeasible problems gracefully', async () => {
    const infeasibleData = {
      classes: [
        { id: 'class1', name: 'Grade 9A', grade: 9, section: 'A', capacity: 25 },
      ],
      subjects: [
        { id: 'math', name: 'Mathematics', code: 'MATH101', weeklyPeriods: 50, classId: 'class1' }, // Too many periods
      ],
      teachers: [
        {
          id: 'teacher1',
          name: 'John Smith',
          subjects: ['math'],
          availability: [
            { day: 'monday', slots: [1] }, // Very limited availability
          ],
        },
      ],
      rooms: [
        { id: 'room1', name: 'Room 1', capacity: 30 },
      ],
      timeSlots: [
        { slot: 1, startTime: '08:00', endTime: '08:45' },
      ],
      academicYear: '2024-2025',
      semester: 'Fall',
    };

    const result = await callPythonSolver(infeasibleData);

    expect(result.success).toBe(false);
    expect(result.error).toBeDefined();
  });
});

function callPythonSolver(data: any): Promise<any> {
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


