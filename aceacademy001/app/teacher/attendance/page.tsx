import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { AttendanceTable } from "@/components/attendance-table"
import { KPICard } from "@/components/kpi-card"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { LineChart, Line, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from "recharts"
import { Users, TrendingUp, Calendar, AlertTriangle } from "lucide-react"

// Mock attendance data
const attendanceRecords = [
  {
    id: "1",
    studentId: "S001",
    studentName: "Emma Thompson",
    date: "2024-01-15",
    status: "present" as const,
  },
  {
    id: "2",
    studentId: "S002",
    studentName: "Michael Chen",
    date: "2024-01-15",
    status: "late" as const,
  },
  {
    id: "3",
    studentId: "S003",
    studentName: "Sofia Rodriguez",
    date: "2024-01-15",
    status: "present" as const,
  },
  {
    id: "4",
    studentId: "S004",
    studentName: "James Wilson",
    date: "2024-01-15",
    status: "absent" as const,
  },
  // Previous days data
  {
    id: "5",
    studentId: "S001",
    studentName: "Emma Thompson",
    date: "2024-01-14",
    status: "present" as const,
  },
  {
    id: "6",
    studentId: "S002",
    studentName: "Michael Chen",
    date: "2024-01-14",
    status: "present" as const,
  },
]

const attendanceTrends = [
  { date: "Jan 8", rate: 94 },
  { date: "Jan 9", rate: 96 },
  { date: "Jan 10", rate: 92 },
  { date: "Jan 11", rate: 95 },
  { date: "Jan 12", rate: 89 },
  { date: "Jan 15", rate: 91 },
]

const classStats = {
  totalStudents: 28,
  presentToday: 25,
  absentToday: 2,
  lateToday: 1,
  averageAttendance: 93.5,
}

function AttendanceContent() {
  const handleUpdateAttendance = (
    studentId: string,
    date: string,
    status: "present" | "absent" | "late" | "excused",
  ) => {
    console.log("Updating attendance:", { studentId, date, status })
    // In a real app, this would make an API call to update the attendance
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-balance">Attendance Management</h1>
        <p className="text-muted-foreground">Track and manage student attendance for your classes</p>
      </div>

      {/* KPI Cards */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <KPICard title="Total Students" value={classStats.totalStudents} description="In all classes" icon={Users} />
        <KPICard
          title="Present Today"
          value={classStats.presentToday}
          change={`${Math.round((classStats.presentToday / classStats.totalStudents) * 100)}% attendance`}
          changeType="positive"
          icon={TrendingUp}
        />
        <KPICard
          title="Absent Today"
          value={classStats.absentToday}
          description="Require follow-up"
          icon={AlertTriangle}
        />
        <KPICard
          title="Average Rate"
          value={`${classStats.averageAttendance}%`}
          change="+2% from last week"
          changeType="positive"
          icon={Calendar}
        />
      </div>

      {/* Attendance Trends */}
      <Card>
        <CardHeader>
          <CardTitle>Attendance Trends</CardTitle>
          <CardDescription>Daily attendance rates over the past week</CardDescription>
        </CardHeader>
        <CardContent>
          <ResponsiveContainer width="100%" height={300}>
            <LineChart data={attendanceTrends}>
              <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
              <XAxis dataKey="date" stroke="hsl(var(--muted-foreground))" />
              <YAxis stroke="hsl(var(--muted-foreground))" />
              <Tooltip
                contentStyle={{
                  backgroundColor: "hsl(var(--card))",
                  border: "1px solid hsl(var(--border))",
                  borderRadius: "8px",
                }}
              />
              <Line
                type="monotone"
                dataKey="rate"
                stroke="hsl(var(--primary))"
                strokeWidth={2}
                dot={{ fill: "hsl(var(--primary))" }}
              />
            </LineChart>
          </ResponsiveContainer>
        </CardContent>
      </Card>

      {/* Attendance Table */}
      <AttendanceTable records={attendanceRecords} editable={true} onUpdateAttendance={handleUpdateAttendance} />
    </div>
  )
}

export default function TeacherAttendancePage() {
  return (
    <AppShell userRole="teacher">
      <Suspense fallback={<div>Loading attendance...</div>}>
        <AttendanceContent />
      </Suspense>
    </AppShell>
  )
}
