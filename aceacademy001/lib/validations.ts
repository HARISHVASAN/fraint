import { z } from 'zod';

// Auth schemas
export const registerSchema = z.object({
  email: z.string().email('Invalid email address'),
  password: z.string().min(6, 'Password must be at least 6 characters'),
  firstName: z.string().min(1, 'First name is required'),
  lastName: z.string().min(1, 'Last name is required'),
  role: z.enum(['student', 'teacher', 'admin']),
  phone: z.string().optional(),
  address: z.string().optional(),
  dateOfBirth: z.string().optional(),
});

export const loginSchema = z.object({
  email: z.string().email('Invalid email address'),
  password: z.string().min(1, 'Password is required'),
});

// Class Section schemas
export const classSectionSchema = z.object({
  name: z.string().min(1, 'Class name is required'),
  grade: z.number().min(1).max(12),
  section: z.string().min(1, 'Section is required'),
  academicYear: z.string().min(1, 'Academic year is required'),
  capacity: z.number().min(1).max(50),
  roomId: z.string().optional(),
  classTeacherId: z.string().min(1, 'Class teacher is required'),
});

// Subject schemas
export const subjectSchema = z.object({
  name: z.string().min(1, 'Subject name is required'),
  code: z.string().min(1, 'Subject code is required'),
  description: z.string().optional(),
  credits: z.number().min(1).max(10),
});

// Attendance schemas
export const attendanceSchema = z.object({
  studentId: z.string().min(1, 'Student ID is required'),
  classSectionId: z.string().min(1, 'Class section ID is required'),
  subjectId: z.string().min(1, 'Subject ID is required'),
  teacherId: z.string().min(1, 'Teacher ID is required'),
  date: z.string().min(1, 'Date is required'),
  status: z.enum(['present', 'absent', 'late', 'excused']),
  remarks: z.string().optional(),
});

// Schedule schemas
export const scheduleSchema = z.object({
  classSectionId: z.string().min(1, 'Class section ID is required'),
  subjectId: z.string().min(1, 'Subject ID is required'),
  teacherId: z.string().min(1, 'Teacher ID is required'),
  roomId: z.string().optional(),
  day: z.enum(['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday']),
  slot: z.number().min(1).max(10),
  startTime: z.string().min(1, 'Start time is required'),
  endTime: z.string().min(1, 'End time is required'),
  academicYear: z.string().min(1, 'Academic year is required'),
  semester: z.string().min(1, 'Semester is required'),
});

// Assignment schemas
export const assignmentSchema = z.object({
  title: z.string().min(1, 'Title is required'),
  description: z.string().min(1, 'Description is required'),
  subjectId: z.string().min(1, 'Subject ID is required'),
  teacherId: z.string().min(1, 'Teacher ID is required'),
  classSectionId: z.string().min(1, 'Class section ID is required'),
  dueDate: z.string().min(1, 'Due date is required'),
  maxMarks: z.number().min(1).max(100),
  instructions: z.string().optional(),
  attachments: z.array(z.string()).optional(),
});

// Submission schemas
export const submissionSchema = z.object({
  assignmentId: z.string().min(1, 'Assignment ID is required'),
  studentId: z.string().min(1, 'Student ID is required'),
  content: z.string().min(1, 'Content is required'),
  attachments: z.array(z.string()).optional(),
});

// Note schemas
export const noteSchema = z.object({
  title: z.string().min(1, 'Title is required'),
  content: z.string().min(1, 'Content is required'),
  authorId: z.string().min(1, 'Author ID is required'),
  classSectionId: z.string().optional(),
  subjectId: z.string().optional(),
  tags: z.array(z.string()).optional(),
  isPublic: z.boolean().optional(),
});

// Meeting schemas
export const meetingSchema = z.object({
  title: z.string().min(1, 'Title is required'),
  description: z.string().optional(),
  organizerId: z.string().min(1, 'Organizer ID is required'),
  participants: z.array(z.string()).min(1, 'At least one participant is required'),
  startTime: z.string().min(1, 'Start time is required'),
  endTime: z.string().min(1, 'End time is required'),
  meetingLink: z.string().optional(),
  meetingId: z.string().optional(),
});

// Timetable generation schemas
export const timetableGenerationSchema = z.object({
  classes: z.array(z.object({
    id: z.string(),
    name: z.string(),
    grade: z.number(),
    section: z.string(),
    capacity: z.number(),
  })),
  subjects: z.array(z.object({
    id: z.string(),
    name: z.string(),
    code: z.string(),
    weeklyPeriods: z.number(),
    classId: z.string(),
  })),
  teachers: z.array(z.object({
    id: z.string(),
    name: z.string(),
    subjects: z.array(z.string()),
    availability: z.array(z.object({
      day: z.string(),
      slots: z.array(z.number()),
    })),
  })),
  rooms: z.array(z.object({
    id: z.string(),
    name: z.string(),
    capacity: z.number(),
  })),
  timeSlots: z.array(z.object({
    slot: z.number(),
    startTime: z.string(),
    endTime: z.string(),
  })),
  academicYear: z.string(),
  semester: z.string(),
});


