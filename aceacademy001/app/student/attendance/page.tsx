import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { KPICard } from "@/components/kpi-card"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Progress } from "@/components/ui/progress"
import {
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  PieChart,
  Pie,
  Cell,
} from "recharts"
import { Calendar, TrendingUp, Clock, CheckCircle, XCircle } from "lucide-react"

// Mock student attendance data
const studentAttendance = {
  totalDays: 120,
  presentDays: 113,
  absentDays: 5,
  lateDays: 2,
  excusedDays: 0,
  attendanceRate: 94.2,
}

const monthlyAttendance = [
  { month: "Sep", rate: 96 },
  { month: "Oct", rate: 94 },
  { month: "Nov", rate: 92 },
  { month: "Dec", rate: 95 },
  { month: "Jan", rate: 94 },
]

const attendanceBreakdown = [
  { name: "Present", value: studentAttendance.presentDays, color: "#22c55e" },
  { name: "Absent", value: studentAttendance.absentDays, color: "#ef4444" },
  { name: "Late", value: studentAttendance.lateDays, color: "#f59e0b" },
  { name: "Excused", value: studentAttendance.excusedDays, color: "#3b82f6" },
]

const recentAttendance = [
  { date: "2024-01-15", subject: "Mathematics", status: "present", time: "09:00 AM" },
  { date: "2024-01-15", subject: "English", status: "present", time: "10:30 AM" },
  { date: "2024-01-15", subject: "Chemistry", status: "late", time: "12:00 PM" },
  { date: "2024-01-14", subject: "Mathematics", status: "present", time: "09:00 AM" },
  { date: "2024-01-14", subject: "History", status: "absent", time: "02:00 PM" },
]

function AttendanceContent() {
  const getStatusIcon = (status: string) => {
    switch (status) {
      case "present":
        return <CheckCircle className="h-4 w-4 text-green-400" />
      case "absent":
        return <XCircle className="h-4 w-4 text-red-400" />
      case "late":
        return <Clock className="h-4 w-4 text-yellow-400" />
      case "excused":
        return <CheckCircle className="h-4 w-4 text-blue-400" />
      default:
        return null
    }
  }

  const getStatusBadge = (status: string) => {
    const variants = {
      present: "default",
      absent: "destructive",
      late: "secondary",
      excused: "outline",
    } as const

    return (
      <Badge variant={variants[status as keyof typeof variants]} className="flex items-center gap-1">
        {getStatusIcon(status)}
        {status}
      </Badge>
    )
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-balance">My Attendance</h1>
        <p className="text-muted-foreground">Track your attendance record and patterns</p>
      </div>

      {/* KPI Cards */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <KPICard
          title="Attendance Rate"
          value={`${studentAttendance.attendanceRate}%`}
          change="+1.2% from last month"
          changeType="positive"
          icon={TrendingUp}
        />
        <KPICard
          title="Present Days"
          value={studentAttendance.presentDays}
          description={`Out of ${studentAttendance.totalDays} days`}
          icon={CheckCircle}
        />
        <KPICard title="Absent Days" value={studentAttendance.absentDays} description="This semester" icon={XCircle} />
        <KPICard title="Late Arrivals" value={studentAttendance.lateDays} description="This semester" icon={Clock} />
      </div>

      {/* Charts Section */}
      <div className="grid gap-6 lg:grid-cols-2">
        {/* Monthly Trends */}
        <Card>
          <CardHeader>
            <CardTitle>Monthly Attendance Trends</CardTitle>
            <CardDescription>Your attendance rate over the past months</CardDescription>
          </CardHeader>
          <CardContent>
            <ResponsiveContainer width="100%" height={300}>
              <LineChart data={monthlyAttendance}>
                <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
                <XAxis dataKey="month" stroke="hsl(var(--muted-foreground))" />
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

        {/* Attendance Breakdown */}
        <Card>
          <CardHeader>
            <CardTitle>Attendance Breakdown</CardTitle>
            <CardDescription>Distribution of your attendance status</CardDescription>
          </CardHeader>
          <CardContent>
            <ResponsiveContainer width="100%" height={300}>
              <PieChart>
                <Pie
                  data={attendanceBreakdown}
                  cx="50%"
                  cy="50%"
                  innerRadius={60}
                  outerRadius={120}
                  paddingAngle={5}
                  dataKey="value"
                >
                  {attendanceBreakdown.map((entry, index) => (
                    <Cell key={`cell-${index}`} fill={entry.color} />
                  ))}
                </Pie>
                <Tooltip
                  contentStyle={{
                    backgroundColor: "hsl(var(--card))",
                    border: "1px solid hsl(var(--border))",
                    borderRadius: "8px",
                  }}
                />
              </PieChart>
            </ResponsiveContainer>
            <div className="grid grid-cols-2 gap-4 mt-4">
              {attendanceBreakdown.map((item, index) => (
                <div key={index} className="flex items-center gap-2">
                  <div className="w-3 h-3 rounded-full" style={{ backgroundColor: item.color }} />
                  <span className="text-sm">
                    {item.name}: {item.value}
                  </span>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Recent Attendance */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Calendar className="h-5 w-5" />
            Recent Attendance
          </CardTitle>
          <CardDescription>Your attendance record for the past few days</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {recentAttendance.map((record, index) => (
              <div key={index} className="flex items-center justify-between rounded-lg border border-border p-4">
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <h4 className="font-medium">{record.subject}</h4>
                    {getStatusIcon(record.status)}
                  </div>
                  <p className="text-sm text-muted-foreground">
                    {record.date} at {record.time}
                  </p>
                </div>
                {getStatusBadge(record.status)}
              </div>
            ))}
          </div>
        </CardContent>
      </Card>

      {/* Attendance Goal */}
      <Card>
        <CardHeader>
          <CardTitle>Attendance Goal</CardTitle>
          <CardDescription>Track your progress towards your attendance target</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            <div className="flex justify-between items-center">
              <span className="text-sm font-medium">Current: {studentAttendance.attendanceRate}%</span>
              <span className="text-sm text-muted-foreground">Target: 95%</span>
            </div>
            <Progress value={studentAttendance.attendanceRate} className="h-2" />
            <p className="text-sm text-muted-foreground">
              You need to maintain{" "}
              {Math.ceil(((95 - studentAttendance.attendanceRate) * studentAttendance.totalDays) / 100)} more present
              days to reach your 95% target.
            </p>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}

export default function StudentAttendancePage() {
  return (
    <AppShell userRole="student">
      <Suspense fallback={<div>Loading attendance...</div>}>
        <AttendanceContent />
      </Suspense>
    </AppShell>
  )
}
