# ACE Academy Backend

A production-ready backend system for ACE Academy built with Next.js 14, MongoDB, and advanced timetable generation using constraint programming.

## Features

- **Authentication & Authorization**: NextAuth with JWT, role-based access control
- **Database**: MongoDB with Mongoose, optimized indexes, connection pooling
- **Validation**: Zod schema validation on all inputs
- **Timetable Generation**: CP-SAT solver using Google OR-Tools
- **APIs**: Complete CRUD operations for all entities
- **Testing**: Comprehensive test suite with Vitest
- **Seeding**: Demo data generation for development

## Tech Stack

- **Runtime**: Next.js 14 with TypeScript
- **Database**: MongoDB + Mongoose
- **Authentication**: NextAuth.js with JWT
- **Validation**: Zod
- **Testing**: Vitest
- **Timetable Solver**: Python + Google OR-Tools CP-SAT
- **Security**: bcrypt password hashing, middleware protection

## Prerequisites

- Node.js 18+
- MongoDB 7.0+
- Python 3.8+ (for timetable solver)
- pnpm (recommended package manager)

## Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ace-academy-backend
   ```

2. **Install dependencies**
   ```bash
   pnpm install
   ```

3. **Install Python dependencies**
   ```bash
   pip install ortools
   ```

4. **Set up environment variables**
   ```bash
   cp .env.example .env.local
   ```
   
   Update the following variables in `.env.local`:
   ```env
   MONGODB_URI=mongodb://localhost:27017/ace-academy
   NEXTAUTH_SECRET=your-secret-key-here-change-in-production
   JWT_SECRET=your-jwt-secret-here-change-in-production
   ```

5. **Start MongoDB**
   ```bash
   # Using Docker
   docker run -d -p 27017:27017 --name mongodb mongo:7.0
   
   # Or using local MongoDB installation
   mongod
   ```

6. **Seed the database**
   ```bash
   pnpm seed
   ```

7. **Start the development server**
   ```bash
   pnpm dev
   ```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - User login
- `GET /api/auth/session` - Get current session

### Dashboard
- `GET /api/dashboard/admin` - Admin dashboard data
- `GET /api/dashboard/teacher` - Teacher dashboard data
- `GET /api/dashboard/student` - Student dashboard data

### Attendance
- `POST /api/attendance/mark` - Mark attendance
- `GET /api/attendance/summary` - Get attendance summary

### Schedule
- `POST /api/schedule/generate` - Generate timetable
- `POST /api/schedule/publish` - Publish timetable
- `GET /api/schedule/by-class` - Get class schedule
- `GET /api/schedule/by-teacher` - Get teacher schedule

### Assignments
- `POST /api/assignments` - Create assignment
- `GET /api/assignments` - Get assignments
- `GET /api/assignments/[id]` - Get specific assignment
- `PUT /api/assignments/[id]` - Update assignment

### Submissions
- `POST /api/submissions` - Submit assignment
- `GET /api/submissions` - Get submissions

### Notes
- `POST /api/notes` - Create note
- `GET /api/notes` - Get notes

### Cache Revalidation
- `POST /api/revalidate` - Revalidate ISR cache

## Timetable Generation

The timetable generator uses constraint programming with Google OR-Tools CP-SAT solver:

### Features
- **Hard Constraints**: No teacher/class/room overlaps, teacher availability, room capacity
- **Soft Constraints**: Minimize gaps, balance daily load
- **Fallback**: Graceful degradation with partial schedules
- **Performance**: 15-second timeout with deterministic results

### Usage
```typescript
const timetableData = {
  classes: [...],
  subjects: [...],
  teachers: [...],
  rooms: [...],
  timeSlots: [...],
  academicYear: '2024-2025',
  semester: 'Fall'
};

const response = await fetch('/api/schedule/generate', {
  method: 'POST',
  body: JSON.stringify(timetableData)
});
```

## Testing

Run the test suite:
```bash
# Run all tests
pnpm test

# Run tests in watch mode
pnpm test:watch

# Run specific test file
pnpm test tests/auth.test.ts
```

## Database Models

### Core Models
- **User**: Students, teachers, admins with role-based access
- **ClassSection**: Class sections with capacity and teacher assignments
- **Subject**: Academic subjects with credits and codes
- **Enrollment**: Student-class relationships

### Academic Models
- **Schedule**: Timetable with day/slot assignments
- **Assignment**: Assignments with due dates and instructions
- **Submission**: Student submissions with grading
- **Attendance**: Daily attendance tracking

### Support Models
- **Note**: Shared notes and announcements
- **Meeting**: Scheduled meetings and events
- **Notification**: System notifications
- **AnalyticsSnapshot**: Performance metrics

## Security

- **Authentication**: NextAuth with JWT tokens
- **Authorization**: Role-based middleware protection
- **Validation**: Zod schema validation on all inputs
- **Password Security**: bcrypt hashing with salt rounds
- **Input Sanitization**: Automatic validation and sanitization

## Deployment

### Using Docker
```bash
# Build and run with Docker Compose
docker-compose up -d

# Or build manually
docker build -t ace-academy .
docker run -p 3000:3000 ace-academy
```

### Manual Deployment
1. Set `NODE_ENV=production`
2. Update environment variables
3. Run `pnpm build`
4. Start with `pnpm start`

## Demo Credentials

After running `pnpm seed`, use these credentials:

- **Admin**: `admin@aceacademy.com` / `admin123`
- **Teacher**: `john.smith@aceacademy.com` / `teacher123`
- **Student**: `student1@aceacademy.com` / `student123`

## API Response Format

All API responses follow a consistent format:

```typescript
{
  ok: boolean;
  data?: any;
  error?: string;
  message?: string;
}
```

## Error Handling

- **Validation Errors**: 400 status with detailed validation messages
- **Authentication Errors**: 401 status with auth failure details
- **Authorization Errors**: 403 status for insufficient permissions
- **Not Found Errors**: 404 status for missing resources
- **Server Errors**: 500 status with generic error messages

## Performance Optimizations

- **Database Indexes**: Optimized queries with proper indexing
- **Connection Pooling**: Efficient MongoDB connections
- **Caching**: ISR with Next.js revalidation
- **Pagination**: Large dataset handling
- **Query Optimization**: Aggregation pipelines for complex queries

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For support and questions, please contact the development team or create an issue in the repository.


