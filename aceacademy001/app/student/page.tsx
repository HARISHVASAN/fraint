import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { KPICard } from "@/components/kpi-card"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { BookOpen, Calendar, Clock, TrendingUp, CheckCircle, AlertCircle, Users } from "lucide-react"

// Mock data - in production this would come from your API
const studentData = {
  name: "Alex Johnson",
  grade: "Grade 10",
  attendance: "94%",
  assignments: {
    completed: 12,
    pending: 3,
    overdue: 1,
  },
  gpa: "3.8",
  nextClass: "Mathematics",
  nextClassTime: "10:30 AM",
}

const recentAssignments = [
  {
    id: 1,
    title: "Algebra Problem Set",
    subject: "Mathematics",
    dueDate: "2024-01-15",
    status: "pending",
    priority: "high",
  },
  {
    id: 2,
    title: "Essay on Climate Change",
    subject: "English",
    dueDate: "2024-01-18",
    status: "completed",
    priority: "medium",
  },
  {
    id: 3,
    title: "Lab Report - Chemical Reactions",
    subject: "Chemistry",
    dueDate: "2024-01-12",
    status: "overdue",
    priority: "high",
  },
]

function DashboardContent() {
  return (
    <div className="space-y-6">
      {/* Welcome Section */}
      <div>
        <h1 className="text-3xl font-bold text-balance">Welcome back, {studentData.name}</h1>
        <p className="text-muted-foreground">Here's what's happening with your studies today.</p>
      </div>

      {/* KPI Cards */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <KPICard
          title="Attendance Rate"
          value={studentData.attendance}
          change="+2% from last month"
          changeType="positive"
          icon={Users}
        />
        <KPICard
          title="Current GPA"
          value={studentData.gpa}
          change="+0.2 from last semester"
          changeType="positive"
          icon={TrendingUp}
        />
        <KPICard
          title="Assignments Due"
          value={studentData.assignments.pending}
          description="This week"
          icon={BookOpen}
        />
        <KPICard
          title="Next Class"
          value={studentData.nextClass}
          description={`at ${studentData.nextClassTime}`}
          icon={Clock}
        />
      </div>

      {/* Main Content Grid */}
      <div className="grid gap-6 lg:grid-cols-2">
        {/* Recent Assignments */}
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <BookOpen className="h-5 w-5" />
              Recent Assignments
            </CardTitle>
            <CardDescription>Your latest assignments and their status</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
            {recentAssignments.map((assignment) => (
              <div
                key={assignment.id}
                className="flex items-center justify-between rounded-lg border border-border p-3"
              >
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <h4 className="text-sm font-medium">{assignment.title}</h4>
                    {assignment.status === "completed" && <CheckCircle className="h-4 w-4 text-green-400" />}
                    {assignment.status === "overdue" && <AlertCircle className="h-4 w-4 text-red-400" />}
                  </div>
                  <p className="text-xs text-muted-foreground">
                    {assignment.subject} • Due {assignment.dueDate}
                  </p>
                </div>
                <Badge
                  variant={
                    assignment.status === "completed"
                      ? "default"
                      : assignment.status === "overdue"
                        ? "destructive"
                        : "secondary"
                  }
                >
                  {assignment.status}
                </Badge>
              </div>
            ))}
            <Button variant="outline" className="w-full bg-transparent">
              View All Assignments
            </Button>
          </CardContent>
        </Card>

        {/* Today's Schedule */}
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <Calendar className="h-5 w-5" />
              Today's Schedule
            </CardTitle>
            <CardDescription>Your classes for today</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
            {[
              { time: "09:00 AM", subject: "English Literature", room: "Room 201" },
              { time: "10:30 AM", subject: "Mathematics", room: "Room 105", current: true },
              { time: "12:00 PM", subject: "Chemistry", room: "Lab 3" },
              { time: "02:00 PM", subject: "History", room: "Room 301" },
            ].map((class_, index) => (
              <div
                key={index}
                className={`flex items-center justify-between rounded-lg border p-3 ${
                  class_.current ? "border-primary bg-primary/5" : "border-border"
                }`}
              >
                <div>
                  <h4 className="text-sm font-medium">{class_.subject}</h4>
                  <p className="text-xs text-muted-foreground">{class_.room}</p>
                </div>
                <div className="text-right">
                  <p className="text-sm font-medium">{class_.time}</p>
                  {class_.current && (
                    <Badge variant="default" className="text-xs">
                      Current
                    </Badge>
                  )}
                </div>
              </div>
            ))}
            <Button variant="outline" className="w-full bg-transparent">
              View Full Schedule
            </Button>
          </CardContent>
        </Card>
      </div>
    </div>
  )
}

export default function StudentDashboard() {
  return (
    <AppShell userRole="student">
      <Suspense fallback={<div>Loading dashboard...</div>}>
        <DashboardContent />
      </Suspense>
    </AppShell>
  )
}
