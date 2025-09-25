import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { KPICard } from "@/components/kpi-card"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Progress } from "@/components/ui/progress"
import { Users, BookOpen, Calendar, TrendingUp, CheckCircle, AlertTriangle, Clock, GraduationCap } from "lucide-react"

// Mock data - in production this would come from your API
const teacherData = {
  name: "Dr. Sarah Mitchell",
  department: "Mathematics",
  totalStudents: 127,
  activeClasses: 5,
  pendingGrading: 23,
  attendanceRate: "92%",
}

const todayClasses = [
  {
    id: 1,
    subject: "Algebra II",
    time: "09:00 AM - 10:30 AM",
    room: "Room 105",
    students: 28,
    status: "completed",
  },
  {
    id: 2,
    subject: "Calculus",
    time: "11:00 AM - 12:30 PM",
    room: "Room 105",
    students: 24,
    status: "current",
  },
  {
    id: 3,
    subject: "Statistics",
    time: "02:00 PM - 03:30 PM",
    room: "Room 107",
    students: 31,
    status: "upcoming",
  },
]

const recentAssignments = [
  {
    id: 1,
    title: "Quadratic Equations Test",
    class: "Algebra II",
    submitted: 25,
    total: 28,
    dueDate: "2024-01-15",
    status: "grading",
  },
  {
    id: 2,
    title: "Derivative Problems",
    class: "Calculus",
    submitted: 22,
    total: 24,
    dueDate: "2024-01-18",
    status: "active",
  },
  {
    id: 3,
    title: "Data Analysis Project",
    class: "Statistics",
    submitted: 31,
    total: 31,
    dueDate: "2024-01-12",
    status: "completed",
  },
]

const studentAlerts = [
  {
    id: 1,
    student: "Emma Thompson",
    class: "Algebra II",
    issue: "3 consecutive absences",
    priority: "high",
  },
  {
    id: 2,
    student: "Michael Chen",
    class: "Calculus",
    issue: "Assignment overdue",
    priority: "medium",
  },
  {
    id: 3,
    student: "Sofia Rodriguez",
    class: "Statistics",
    issue: "Significant grade drop",
    priority: "high",
  },
]

function DashboardContent() {
  return (
    <div className="space-y-6">
      {/* Welcome Section */}
      <div>
        <h1 className="text-3xl font-bold text-balance">Welcome back, {teacherData.name}</h1>
        <p className="text-muted-foreground">Manage your classes and track student progress.</p>
      </div>

      {/* KPI Cards */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <KPICard
          title="Total Students"
          value={teacherData.totalStudents}
          change="+5 from last semester"
          changeType="positive"
          icon={Users}
        />
        <KPICard
          title="Active Classes"
          value={teacherData.activeClasses}
          description="This semester"
          icon={GraduationCap}
        />
        <KPICard
          title="Pending Grading"
          value={teacherData.pendingGrading}
          description="Assignments to review"
          icon={BookOpen}
        />
        <KPICard
          title="Avg Attendance"
          value={teacherData.attendanceRate}
          change="+3% from last month"
          changeType="positive"
          icon={TrendingUp}
        />
      </div>

      {/* Main Content Grid */}
      <div className="grid gap-6 lg:grid-cols-3">
        {/* Today's Classes */}
        <Card className="lg:col-span-2">
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <Calendar className="h-5 w-5" />
              Today's Classes
            </CardTitle>
            <CardDescription>Your schedule for today</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
            {todayClasses.map((class_) => (
              <div
                key={class_.id}
                className={`flex items-center justify-between rounded-lg border p-4 ${
                  class_.status === "current" ? "border-primary bg-primary/5" : "border-border"
                }`}
              >
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <h4 className="font-medium">{class_.subject}</h4>
                    {class_.status === "completed" && <CheckCircle className="h-4 w-4 text-green-400" />}
                    {class_.status === "current" && <Clock className="h-4 w-4 text-primary" />}
                  </div>
                  <p className="text-sm text-muted-foreground">
                    {class_.time} • {class_.room} • {class_.students} students
                  </p>
                </div>
                <Badge
                  variant={
                    class_.status === "completed" ? "default" : class_.status === "current" ? "default" : "secondary"
                  }
                >
                  {class_.status}
                </Badge>
              </div>
            ))}
            <Button variant="outline" className="w-full bg-transparent">
              View Full Schedule
            </Button>
          </CardContent>
        </Card>

        {/* Student Alerts */}
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <AlertTriangle className="h-5 w-5" />
              Student Alerts
            </CardTitle>
            <CardDescription>Students requiring attention</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
            {studentAlerts.map((alert) => (
              <div key={alert.id} className="rounded-lg border border-border p-3">
                <div className="flex items-start justify-between">
                  <div className="space-y-1">
                    <h4 className="text-sm font-medium">{alert.student}</h4>
                    <p className="text-xs text-muted-foreground">{alert.class}</p>
                    <p className="text-xs">{alert.issue}</p>
                  </div>
                  <Badge variant={alert.priority === "high" ? "destructive" : "secondary"}>{alert.priority}</Badge>
                </div>
              </div>
            ))}
            <Button variant="outline" className="w-full bg-transparent">
              View All Alerts
            </Button>
          </CardContent>
        </Card>
      </div>

      {/* Assignment Overview */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <BookOpen className="h-5 w-5" />
            Assignment Overview
          </CardTitle>
          <CardDescription>Track assignment submissions and grading progress</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {recentAssignments.map((assignment) => (
              <div
                key={assignment.id}
                className="flex items-center justify-between rounded-lg border border-border p-4"
              >
                <div className="space-y-2">
                  <div className="flex items-center gap-2">
                    <h4 className="font-medium">{assignment.title}</h4>
                    <Badge variant="outline">{assignment.class}</Badge>
                  </div>
                  <div className="flex items-center gap-4">
                    <div className="flex items-center gap-2">
                      <Progress value={(assignment.submitted / assignment.total) * 100} className="w-24" />
                      <span className="text-sm text-muted-foreground">
                        {assignment.submitted}/{assignment.total} submitted
                      </span>
                    </div>
                    <span className="text-sm text-muted-foreground">Due: {assignment.dueDate}</span>
                  </div>
                </div>
                <Badge
                  variant={
                    assignment.status === "completed"
                      ? "default"
                      : assignment.status === "grading"
                        ? "secondary"
                        : "outline"
                  }
                >
                  {assignment.status}
                </Badge>
              </div>
            ))}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}

export default function TeacherDashboard() {
  return (
    <AppShell userRole="teacher">
      <Suspense fallback={<div>Loading dashboard...</div>}>
        <DashboardContent />
      </Suspense>
    </AppShell>
  )
}
