import { describe, it, expect, beforeAll, afterAll, beforeEach } from 'vitest';
import { MongoMemoryServer } from 'mongodb-memory-server';
import mongoose from 'mongoose';
import { NextRequest } from 'next/server';
import { POST as createAssignmentHandler } from '../app/api/assignments/route';
import { POST as createSubmissionHandler } from '../app/api/submissions/route';
import User from '../models/User';
import ClassSection from '../models/ClassSection';
import Subject from '../models/Subject';
import Assignment from '../models/Assignment';
import Submission from '../models/Submission';

describe('Assignments API', () => {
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

  describe('POST /api/assignments', () => {
    it('should create assignment successfully', async () => {
      const assignmentData = {
        title: 'Test Assignment',
        description: 'This is a test assignment',
        subjectId: subject._id.toString(),
        classSectionId: classSection._id.toString(),
        dueDate: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString(), // 7 days from now
        maxMarks: 100,
        instructions: 'Complete all questions',
      };

      const request = new NextRequest('http://localhost:3000/api/assignments', {
        method: 'POST',
        body: JSON.stringify(assignmentData),
        headers: {
          'Content-Type': 'application/json',
        },
      });

      const response = await createAssignmentHandler(request);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data.ok).toBe(true);
      expect(data.data.title).toBe(assignmentData.title);
      expect(data.data.description).toBe(assignmentData.description);
      expect(data.data.maxMarks).toBe(assignmentData.maxMarks);
      expect(data.data.teacherId).toBe(teacher._id.toString());
    });

    it('should fail with invalid assignment data', async () => {
      const assignmentData = {
        title: '', // Empty title
        description: 'This is a test assignment',
        subjectId: 'invalid-id',
        classSectionId: classSection._id.toString(),
        dueDate: 'invalid-date',
        maxMarks: 150, // Exceeds max limit
      };

      const request = new NextRequest('http://localhost:3000/api/assignments', {
        method: 'POST',
        body: JSON.stringify(assignmentData),
        headers: {
          'Content-Type': 'application/json',
        },
      });

      const response = await createAssignmentHandler(request);
      const data = await response.json();

      expect(response.status).toBe(400);
      expect(data.ok).toBe(false);
      expect(data.error).toContain('Validation error');
    });
  });

  describe('POST /api/submissions', () => {
    beforeEach(async () => {
      // Create a test assignment
      const assignment = new Assignment({
        title: 'Test Assignment',
        description: 'This is a test assignment',
        subjectId: subject._id,
        teacherId: teacher._id,
        classSectionId: classSection._id,
        dueDate: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000), // 7 days from now
        maxMarks: 100,
        isPublished: true,
      });
      await assignment.save();
    });

    it('should create submission successfully', async () => {
      const assignment = await Assignment.findOne({ title: 'Test Assignment' });

      const submissionData = {
        assignmentId: assignment._id.toString(),
        content: 'This is my submission',
        attachments: ['file1.pdf', 'file2.docx'],
      };

      const request = new NextRequest('http://localhost:3000/api/submissions', {
        method: 'POST',
        body: JSON.stringify(submissionData),
        headers: {
          'Content-Type': 'application/json',
        },
      });

      const response = await createSubmissionHandler(request);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data.ok).toBe(true);
      expect(data.data.content).toBe(submissionData.content);
      expect(data.data.assignmentId).toBe(assignment._id.toString());
      expect(data.data.status).toBe('submitted');
    });

    it('should mark submission as late if past due date', async () => {
      // Create assignment with past due date
      const assignment = new Assignment({
        title: 'Past Due Assignment',
        description: 'This assignment is past due',
        subjectId: subject._id,
        teacherId: teacher._id,
        classSectionId: classSection._id,
        dueDate: new Date(Date.now() - 24 * 60 * 60 * 1000), // 1 day ago
        maxMarks: 100,
        isPublished: true,
      });
      await assignment.save();

      const submissionData = {
        assignmentId: assignment._id.toString(),
        content: 'This is my late submission',
      };

      const request = new NextRequest('http://localhost:3000/api/submissions', {
        method: 'POST',
        body: JSON.stringify(submissionData),
        headers: {
          'Content-Type': 'application/json',
        },
      });

      const response = await createSubmissionHandler(request);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data.ok).toBe(true);
      expect(data.data.status).toBe('late');
    });

    it('should fail to submit to unpublished assignment', async () => {
      // Create unpublished assignment
      const assignment = new Assignment({
        title: 'Unpublished Assignment',
        description: 'This assignment is not published',
        subjectId: subject._id,
        teacherId: teacher._id,
        classSectionId: classSection._id,
        dueDate: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
        maxMarks: 100,
        isPublished: false,
      });
      await assignment.save();

      const submissionData = {
        assignmentId: assignment._id.toString(),
        content: 'This submission should fail',
      };

      const request = new NextRequest('http://localhost:3000/api/submissions', {
        method: 'POST',
        body: JSON.stringify(submissionData),
        headers: {
          'Content-Type': 'application/json',
        },
      });

      const response = await createSubmissionHandler(request);
      const data = await response.json();

      expect(response.status).toBe(400);
      expect(data.ok).toBe(false);
      expect(data.error).toContain('not published');
    });

    it('should fail to submit duplicate submission', async () => {
      const assignment = await Assignment.findOne({ title: 'Test Assignment' });

      // First submission
      const submission1 = new Submission({
        assignmentId: assignment._id,
        studentId: student._id,
        content: 'First submission',
        status: 'submitted',
      });
      await submission1.save();

      // Attempt second submission
      const submissionData = {
        assignmentId: assignment._id.toString(),
        content: 'Second submission',
      };

      const request = new NextRequest('http://localhost:3000/api/submissions', {
        method: 'POST',
        body: JSON.stringify(submissionData),
        headers: {
          'Content-Type': 'application/json',
        },
      });

      const response = await createSubmissionHandler(request);
      const data = await response.json();

      expect(response.status).toBe(409);
      expect(data.ok).toBe(false);
      expect(data.error).toContain('already exists');
    });
  });
});


