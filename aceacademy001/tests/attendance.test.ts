import { describe, it, expect, beforeAll, afterAll, beforeEach } from 'vitest';
import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose from 'mongoose';
import { NextRequest } from 'next/server';
import { POST as markAttendanceHandler } from '../app/api/attendance/mark/route';
import { GET as attendanceSummaryHandler } from '../app/api/attendance/summary/route';
import User from '../models/User';
import ClassSection from '../models/ClassSection';
import Subject from '../models/Subject';
import Attendance from '../models/Attendance';

describe('Attendance API', () => {
  let mongoServer: MongoMemoryServer;
  let teacher: any;
  let student: any;
  let classSection: any;
  let subject: any;

  beforeAll(async () => {
    mongoServer = await MongoMemoryServer.create();
    const mongoUri = mongoServer.getUri();
    await mongoose.connect(mongoUri);
  });

  afterAll(async () => {
    await mongoose.disconnect();
    await mongoServer.stop();
  });

  beforeEach(async () => {
    // Create test data
    teacher = new User({
      email: 'teacher@example.com',
      password: 'password123',
      firstName: 'Teacher',
      lastName: 'User',
      role: 'teacher',
    });
    await teacher.save();

    student = new User({
      email: 'student@example.com',
      password: 'password123',
      firstName: 'Student',
      lastName: 'User',
      role: 'student',
    });
    await student.save();

    classSection = new ClassSection({
      name: 'Test Class',
      grade: 9,
      section: 'A',
      academicYear: '2024-2025',
      capacity: 25,
      classTeacherId: teacher._id,
    });
    await classSection.save();

    subject = new Subject({
      name: 'Mathematics',
      code: 'MATH101',
      credits: 4,
    });
    await subject.save();
  });

  describe('POST /api/attendance/mark', () => {
    it('should mark attendance successfully', async () => {
      const attendanceData = {
        studentId: student._id.toString(),
        classSectionId: classSection._id.toString(),
        subjectId: subject._id.toString(),
        teacherId: teacher._id.toString(),
        date: new Date().toISOString(),
        status: 'present',
        remarks: 'On time',
      };

      const request = new NextRequest('http://localhost:3000/api/attendance/mark', {
        method: 'POST',
        body: JSON.stringify(attendanceData),
        headers: {
          'Content-Type': 'application/json',
        },
      });

      // Mock session for teacher
      const response = await markAttendanceHandler(request);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data.ok).toBe(true);
      expect(data.data.status).toBe('present');
      expect(data.data.studentId).toBe(student._id.toString());
    });

    it('should update existing attendance record', async () => {
      // Create initial attendance record
      const attendance = new Attendance({
        studentId: student._id,
        classSectionId: classSection._id,
        subjectId: subject._id,
        teacherId: teacher._id,
        date: new Date(),
        status: 'absent',
      });
      await attendance.save();

      const attendanceData = {
        studentId: student._id.toString(),
        classSectionId: classSection._id.toString(),
        subjectId: subject._id.toString(),
        teacherId: teacher._id.toString(),
        date: new Date().toISOString(),
        status: 'present',
        remarks: 'Updated',
      };

      const request = new NextRequest('http://localhost:3000/api/attendance/mark', {
        method: 'POST',
        body: JSON.stringify(attendanceData),
        headers: {
          'Content-Type': 'application/json',
        },
      });

      const response = await markAttendanceHandler(request);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data.ok).toBe(true);
      expect(data.data.status).toBe('present');
      expect(data.message).toContain('updated');
    });

    it('should fail with invalid attendance data', async () => {
      const attendanceData = {
        studentId: 'invalid-id',
        classSectionId: classSection._id.toString(),
        subjectId: subject._id.toString(),
        teacherId: teacher._id.toString(),
        date: new Date().toISOString(),
        status: 'invalid-status',
      };

      const request = new NextRequest('http://localhost:3000/api/attendance/mark', {
        method: 'POST',
        body: JSON.stringify(attendanceData),
        headers: {
          'Content-Type': 'application/json',
        },
      });

      const response = await markAttendanceHandler(request);
      const data = await response.json();

      expect(response.status).toBe(400);
      expect(data.ok).toBe(false);
      expect(data.error).toContain('Validation error');
    });
  });

  describe('GET /api/attendance/summary', () => {
    beforeEach(async () => {
      // Create sample attendance records
      const dates = [
        new Date(Date.now() - 1 * 24 * 60 * 60 * 1000), // 1 day ago
        new Date(Date.now() - 2 * 24 * 60 * 60 * 1000), // 2 days ago
        new Date(Date.now() - 3 * 24 * 60 * 60 * 1000), // 3 days ago
      ];

      for (const date of dates) {
        const attendance = new Attendance({
          studentId: student._id,
          classSectionId: classSection._id,
          subjectId: subject._id,
          teacherId: teacher._id,
          date: date,
          status: Math.random() > 0.5 ? 'present' : 'absent',
        });
        await attendance.save();
      }
    });

    it('should return attendance summary', async () => {
      const request = new NextRequest('http://localhost:3000/api/attendance/summary?studentId=' + student._id.toString(), {
        method: 'GET',
      });

      const response = await attendanceSummaryHandler(request);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data.ok).toBe(true);
      expect(data.data.summary).toBeDefined();
      expect(data.data.summary.total).toBeGreaterThan(0);
      expect(data.data.records).toBeDefined();
      expect(Array.isArray(data.data.records)).toBe(true);
    });

    it('should filter attendance by date range', async () => {
      const startDate = new Date(Date.now() - 2 * 24 * 60 * 60 * 1000).toISOString();
      const endDate = new Date().toISOString();

      const request = new NextRequest(
        `http://localhost:3000/api/attendance/summary?studentId=${student._id.toString()}&startDate=${startDate}&endDate=${endDate}`,
        {
          method: 'GET',
        }
      );

      const response = await attendanceSummaryHandler(request);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data.ok).toBe(true);
      expect(data.data.summary.total).toBeGreaterThan(0);
    });
  });
});


