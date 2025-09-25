import connectDB from '../lib/db';
import User from '../models/User';
import ClassSection from '../models/ClassSection';
import Subject from '../models/Subject';
import Enrollment from '../models/Enrollment';
import Attendance from '../models/Attendance';
import Schedule from '../models/Schedule';
import Assignment from '../models/Assignment';
import Submission from '../models/Submission';
import Note from '../models/Note';
import Meeting from '../models/Meeting';
import Notification from '../models/Notification';
import AnalyticsSnapshot from '../models/AnalyticsSnapshot';

async function seedDatabase() {
  try {
    console.log('🌱 Starting database seeding...');
    
    await connectDB();
    
    // Clear existing data
    console.log('🧹 Clearing existing data...');
    await Promise.all([
      User.deleteMany({}),
      ClassSection.deleteMany({}),
      Subject.deleteMany({}),
      Enrollment.deleteMany({}),
      Attendance.deleteMany({}),
      Schedule.deleteMany({}),
      Assignment.deleteMany({}),
      Submission.deleteMany({}),
      Note.deleteMany({}),
      Meeting.deleteMany({}),
      Notification.deleteMany({}),
      AnalyticsSnapshot.deleteMany({}),
    ]);

    // Create admin user
    console.log('👑 Creating admin user...');
    const admin = new User({
      email: 'admin@aceacademy.com',
      password: 'admin123',
      firstName: 'Admin',
      lastName: 'User',
      role: 'admin',
      phone: '+1234567890',
      address: '123 Admin Street, City',
    });
    await admin.save();

    // Create teachers
    console.log('👨‍🏫 Creating teachers...');
    const teachers = [
      {
        email: 'john.smith@aceacademy.com',
        password: 'teacher123',
        firstName: 'John',
        lastName: 'Smith',
        role: 'teacher' as const,
        phone: '+1234567891',
        subject: 'Mathematics',
      },
      {
        email: 'sarah.johnson@aceacademy.com',
        password: 'teacher123',
        firstName: 'Sarah',
        lastName: 'Johnson',
        role: 'teacher' as const,
        phone: '+1234567892',
        subject: 'English',
      },
      {
        email: 'michael.brown@aceacademy.com',
        password: 'teacher123',
        firstName: 'Michael',
        lastName: 'Brown',
        role: 'teacher' as const,
        phone: '+1234567893',
        subject: 'Science',
      },
      {
        email: 'emily.davis@aceacademy.com',
        password: 'teacher123',
        firstName: 'Emily',
        lastName: 'Davis',
        role: 'teacher' as const,
        phone: '+1234567894',
        subject: 'History',
      },
      {
        email: 'david.wilson@aceacademy.com',
        password: 'teacher123',
        firstName: 'David',
        lastName: 'Wilson',
        role: 'teacher' as const,
        phone: '+1234567895',
        subject: 'Physical Education',
      },
    ];

    const createdTeachers = [];
    for (const teacherData of teachers) {
      const teacher = new User(teacherData);
      await teacher.save();
      createdTeachers.push(teacher);
    }

    // Create students
    console.log('👨‍🎓 Creating students...');
    const students = [];
    for (let i = 1; i <= 50; i++) {
      const student = new User({
        email: `student${i}@aceacademy.com`,
        password: 'student123',
        firstName: `Student${i}`,
        lastName: 'Lastname',
        role: 'student' as const,
        phone: `+1234567${String(i).padStart(3, '0')}`,
        dateOfBirth: new Date(2005 + Math.floor(Math.random() * 3), Math.floor(Math.random() * 12), Math.floor(Math.random() * 28) + 1),
      });
      await student.save();
      students.push(student);
    }

    // Create subjects
    console.log('📚 Creating subjects...');
    const subjects = [
      { name: 'Mathematics', code: 'MATH101', credits: 4 },
      { name: 'English Literature', code: 'ENG101', credits: 3 },
      { name: 'Physics', code: 'PHY101', credits: 4 },
      { name: 'Chemistry', code: 'CHEM101', credits: 4 },
      { name: 'Biology', code: 'BIO101', credits: 3 },
      { name: 'History', code: 'HIST101', credits: 3 },
      { name: 'Geography', code: 'GEO101', credits: 2 },
      { name: 'Physical Education', code: 'PE101', credits: 2 },
      { name: 'Computer Science', code: 'CS101', credits: 4 },
      { name: 'Art', code: 'ART101', credits: 2 },
    ];

    const createdSubjects = [];
    for (const subjectData of subjects) {
      const subject = new Subject(subjectData);
      await subject.save();
      createdSubjects.push(subject);
    }

    // Create class sections
    console.log('🏫 Creating class sections...');
    const classSections = [
      { name: 'Grade 9A', grade: 9, section: 'A', capacity: 25, classTeacherId: createdTeachers[0]._id },
      { name: 'Grade 9B', grade: 9, section: 'B', capacity: 25, classTeacherId: createdTeachers[1]._id },
      { name: 'Grade 10A', grade: 10, section: 'A', capacity: 25, classTeacherId: createdTeachers[2]._id },
      { name: 'Grade 10B', grade: 10, section: 'B', capacity: 25, classTeacherId: createdTeachers[3]._id },
      { name: 'Grade 11A', grade: 11, section: 'A', capacity: 25, classTeacherId: createdTeachers[4]._id },
    ];

    const createdClassSections = [];
    for (const classData of classSections) {
      const classSection = new ClassSection({
        ...classData,
        academicYear: '2024-2025',
      });
      await classSection.save();
      createdClassSections.push(classSection);
    }

    // Create enrollments
    console.log('📝 Creating enrollments...');
    const enrollments = [];
    for (let i = 0; i < students.length; i++) {
      const classSection = createdClassSections[i % createdClassSections.length];
      const enrollment = new Enrollment({
        studentId: students[i]._id,
        classSectionId: classSection._id,
        academicYear: '2024-2025',
        enrollmentDate: new Date(),
        status: 'active' as const,
      });
      await enrollment.save();
      enrollments.push(enrollment);
    }

    // Create sample schedules
    console.log('📅 Creating sample schedules...');
    const days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'];
    const timeSlots = [
      { slot: 1, startTime: '08:00', endTime: '08:45' },
      { slot: 2, startTime: '08:45', endTime: '09:30' },
      { slot: 3, startTime: '09:30', endTime: '10:15' },
      { slot: 4, startTime: '10:30', endTime: '11:15' },
      { slot: 5, startTime: '11:15', endTime: '12:00' },
      { slot: 6, startTime: '12:00', endTime: '12:45' },
      { slot: 7, startTime: '13:30', endTime: '14:15' },
      { slot: 8, startTime: '14:15', endTime: '15:00' },
    ];

    const schedules = [];
    for (const classSection of createdClassSections) {
      for (const day of days) {
        for (const timeSlot of timeSlots) {
          // Randomly assign subjects and teachers
          const subject = createdSubjects[Math.floor(Math.random() * createdSubjects.length)];
          const teacher = createdTeachers[Math.floor(Math.random() * createdTeachers.length)];
          
          const schedule = new Schedule({
            classSectionId: classSection._id,
            subjectId: subject._id,
            teacherId: teacher._id,
            day: day as any,
            slot: timeSlot.slot,
            startTime: timeSlot.startTime,
            endTime: timeSlot.endTime,
            academicYear: '2024-2025',
            semester: 'Fall',
            isPublished: true,
          });
          await schedule.save();
          schedules.push(schedule);
        }
      }
    }

    // Create sample assignments
    console.log('📋 Creating sample assignments...');
    const assignments = [];
    for (let i = 0; i < 20; i++) {
      const classSection = createdClassSections[Math.floor(Math.random() * createdClassSections.length)];
      const subject = createdSubjects[Math.floor(Math.random() * createdSubjects.length)];
      const teacher = createdTeachers[Math.floor(Math.random() * createdTeachers.length)];
      
      const assignment = new Assignment({
        title: `Assignment ${i + 1}`,
        description: `This is assignment ${i + 1} for ${subject.name}`,
        subjectId: subject._id,
        teacherId: teacher._id,
        classSectionId: classSection._id,
        dueDate: new Date(Date.now() + Math.random() * 30 * 24 * 60 * 60 * 1000), // Random date within 30 days
        maxMarks: Math.floor(Math.random() * 50) + 50, // 50-100 marks
        instructions: `Complete all questions and submit before the due date.`,
        isPublished: true,
      });
      await assignment.save();
      assignments.push(assignment);
    }

    // Create sample submissions
    console.log('📤 Creating sample submissions...');
    const submissions = [];
    for (const assignment of assignments) {
      // Get students enrolled in the assignment's class
      const classEnrollments = enrollments.filter(e => e.classSectionId.toString() === assignment.classSectionId.toString());
      
      // Randomly select some students to submit
      const submittingStudents = classEnrollments.filter(() => Math.random() > 0.3);
      
      for (const enrollment of submittingStudents) {
        const submission = new Submission({
          assignmentId: assignment._id,
          studentId: enrollment.studentId,
          content: `Submission for ${assignment.title}`,
          submittedAt: new Date(Date.now() - Math.random() * 7 * 24 * 60 * 60 * 1000), // Random date within last 7 days
          marksObtained: Math.random() > 0.5 ? Math.floor(Math.random() * assignment.maxMarks) : undefined,
          feedback: Math.random() > 0.5 ? 'Good work!' : undefined,
          status: Math.random() > 0.5 ? 'graded' as const : 'submitted' as const,
        });
        await submission.save();
        submissions.push(submission);
      }
    }

    // Create sample attendance records
    console.log('📊 Creating sample attendance records...');
    const attendanceRecords = [];
    const last30Days = Array.from({ length: 30 }, (_, i) => {
      const date = new Date();
      date.setDate(date.getDate() - i);
      return date;
    });

    for (const date of last30Days) {
      for (const schedule of schedules.slice(0, 10)) { // Limit to first 10 schedules
        // Get students enrolled in this class
        const classEnrollments = enrollments.filter(e => e.classSectionId.toString() === schedule.classSectionId.toString());
        
        for (const enrollment of classEnrollments) {
          const statuses = ['present', 'absent', 'late', 'excused'];
          const status = statuses[Math.floor(Math.random() * statuses.length)];
          
          const attendance = new Attendance({
            studentId: enrollment.studentId,
            classSectionId: schedule.classSectionId,
            subjectId: schedule.subjectId,
            teacherId: schedule.teacherId,
            date: date,
            status: status as any,
            remarks: status === 'late' ? 'Late arrival' : undefined,
          });
          await attendance.save();
          attendanceRecords.push(attendance);
        }
      }
    }

    // Create sample notes
    console.log('📝 Creating sample notes...');
    const notes = [];
    for (let i = 0; i < 15; i++) {
      const author = createdTeachers[Math.floor(Math.random() * createdTeachers.length)];
      const subject = createdSubjects[Math.floor(Math.random() * createdSubjects.length)];
      const classSection = createdClassSections[Math.floor(Math.random() * createdClassSections.length)];
      
      const note = new Note({
        title: `Note ${i + 1}`,
        content: `This is a sample note ${i + 1} about ${subject.name}.`,
        authorId: author._id,
        classSectionId: classSection._id,
        subjectId: subject._id,
        tags: ['important', 'study', 'homework'],
        isPublic: Math.random() > 0.5,
      });
      await note.save();
      notes.push(note);
    }

    // Create sample meetings
    console.log('📅 Creating sample meetings...');
    const meetings = [];
    for (let i = 0; i < 5; i++) {
      const organizer = createdTeachers[Math.floor(Math.random() * createdTeachers.length)];
      const participants = [organizer._id, admin._id];
      
      const meeting = new Meeting({
        title: `Meeting ${i + 1}`,
        description: `This is meeting ${i + 1}`,
        organizerId: organizer._id,
        participants: participants,
        startTime: new Date(Date.now() + Math.random() * 7 * 24 * 60 * 60 * 1000),
        endTime: new Date(Date.now() + Math.random() * 7 * 24 * 60 * 60 * 1000 + 60 * 60 * 1000), // 1 hour duration
        status: 'scheduled' as const,
      });
      await meeting.save();
      meetings.push(meeting);
    }

    // Create sample notifications
    console.log('🔔 Creating sample notifications...');
    const notifications = [];
    for (let i = 0; i < 20; i++) {
      const recipient = students[Math.floor(Math.random() * students.length)];
      const types = ['assignment', 'attendance', 'schedule', 'general'];
      const type = types[Math.floor(Math.random() * types.length)];
      
      const notification = new Notification({
        title: `Notification ${i + 1}`,
        message: `This is notification ${i + 1}`,
        recipientId: recipient._id,
        type: type as any,
        isRead: Math.random() > 0.5,
      });
      await notification.save();
      notifications.push(notification);
    }

    // Create analytics snapshot
    console.log('📈 Creating analytics snapshot...');
    const analyticsSnapshot = new AnalyticsSnapshot({
      date: new Date(),
      totalStudents: students.length,
      totalTeachers: createdTeachers.length,
      totalClasses: createdClassSections.length,
      attendanceRate: 85.5,
      assignmentCompletionRate: 78.2,
      averageGrade: 82.3,
    });
    await analyticsSnapshot.save();

    console.log('✅ Database seeding completed successfully!');
    console.log('\n📊 Summary:');
    console.log(`- Admin users: 1`);
    console.log(`- Teachers: ${createdTeachers.length}`);
    console.log(`- Students: ${students.length}`);
    console.log(`- Subjects: ${createdSubjects.length}`);
    console.log(`- Class sections: ${createdClassSections.length}`);
    console.log(`- Enrollments: ${enrollments.length}`);
    console.log(`- Schedules: ${schedules.length}`);
    console.log(`- Assignments: ${assignments.length}`);
    console.log(`- Submissions: ${submissions.length}`);
    console.log(`- Attendance records: ${attendanceRecords.length}`);
    console.log(`- Notes: ${notes.length}`);
    console.log(`- Meetings: ${meetings.length}`);
    console.log(`- Notifications: ${notifications.length}`);
    console.log(`- Analytics snapshots: 1`);
    
    console.log('\n🔑 Demo Credentials:');
    console.log('Admin: admin@aceacademy.com / admin123');
    console.log('Teacher: john.smith@aceacademy.com / teacher123');
    console.log('Student: student1@aceacademy.com / student123');
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Seeding failed:', error);
    process.exit(1);
  }
}

// Run the seeding function
seedDatabase();


