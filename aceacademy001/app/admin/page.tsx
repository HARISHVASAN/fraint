import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { KPICard } from "@/components/kpi-card"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import {
  AreaChart,
  Area,
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  PieChart,
  Pie,
  Cell,
} from "recharts"
import { Users, GraduationCap, BookOpen, TrendingUp, AlertTriangle, Calendar, Settings, Activity } from "lucide-react"

// Mock data - in production this would come from your API
const adminData = {
  totalStudents: 1247,
  totalTeachers: 89,
  totalClasses: 156,
  systemUptime: "99.8%",
  activeUsers: 892,
  pendingApprovals: 12,
}

const enrollmentData = [
  { month: "Jan", students: 1180, teachers: 85 },
  { month: "Feb", students: 1195, teachers: 86 },
  { month: "Mar", students: 1210, teachers: 87 },
  { month: "Apr", students: 1225, teachers: 88 },
  { month: "May", students: 1240, teachers: 89 },
  { month: "Jun", students: 1247, teachers: 89 },
]

const attendanceData = [
  { day: "Mon", rate: 94 },
  { day: "Tue", rate: 96 },
  { day: "Wed", rate: 92 },
  { day: "Thu", rate: 95 },
  { day: "Fri", rate: 89 },
  { day: "Sat", rate: 87 },
  { day: "Sun", rate: 85 },
]

const departmentData = [
  { name: "Mathematics", students: 312, color: "#8884d8" },
  { name: "Science", students: 298, color: "#82ca9d" },
  { name: "English", students: 276, color: "#ffc658" },
  { name: "History", students: 189, color: "#ff7300" },
  { name: "Arts", students: 172, color: "#00ff88" },
]

const systemAlerts = [
  {
    id: 1,
    title: "Server Maintenance Scheduled",
    description: "Planned maintenance on Sunday 2:00 AM - 4:00 AM",
    priority: "medium",
    time: "2 hours ago",
  },
  {
    id: 2,
    title: "High Login Activity",
    description: "Unusual login activity detected from IP range",
    priority: "high",
    time: "30 minutes ago",
  },
  {
    id: 3,
    title: "Storage Usage Warning",
    description: "Database storage at 85% capacity",
    priority: "high",
    time: "1 hour ago",
  },
]

const recentActivities = [
  {
    id: 1,
    user: "Dr. Sarah Mitchell",
    action: "Created new assignment",
    target: "Calculus - Derivatives Test",
    time: "5 minutes ago",
  },
  {
    id: 2,
    user: "Admin System",
    action: "Backup completed",
    target: "Daily database backup",
    time: "1 hour ago",
  },
  {
    id: 3,
    user: "Emma Thompson",
    action: "Submitted assignment",
    target: "English Essay - Climate Change",
    time: "2 hours ago",
  },
]

function DashboardContent() {
  return (
    <div className="space-y-6">
      {/* Welcome Section */}
      <div>
        <h1 className="text-3xl font-bold text-balance">Admin Dashboard</h1>
        <p className="text-muted-foreground">Monitor system performance and manage the academy.</p>
      </div>

      {/* KPI Cards */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <KPICard
          title="Total Students"
          value={adminData.totalStudents.toLocaleString()}
          change="+67 this month"
          changeType="positive"
          icon={Users}
        />
        <KPICard
          title="Total Teachers"
          value={adminData.totalTeachers}
          change="+4 this semester"
          changeType="positive"
          icon={GraduationCap}
        />
        <KPICard title="Active Classes" value={adminData.totalClasses} description="This semester" icon={BookOpen} />
        <KPICard
          title="System Uptime"
          value={adminData.systemUptime}
          change="99.9% last month"
          changeType="positive"
          icon={Activity}
        />
      </div>

      {/* Charts Section */}
      <div className="grid gap-6 lg:grid-cols-2">
        {/* Enrollment Trends */}
        <Card>
          <CardHeader>
            <CardTitle>Enrollment Trends</CardTitle>
            <CardDescription>Student and teacher enrollment over time</CardDescription>
          </CardHeader>
          <CardContent>
            <ResponsiveContainer width="100%" height={300}>
              <AreaChart data={enrollmentData}>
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
                <Area
                  type="monotone"
                  dataKey="students"
                  stackId="1"
                  stroke="hsl(var(--primary))"
                  fill="hsl(var(--primary))"
                  fillOpacity={0.6}
                />
                <Area
                  type="monotone"
                  dataKey="teachers"
                  stackId="1"
                  stroke="hsl(var(--chart-2))"
                  fill="hsl(var(--chart-2))"
                  fillOpacity={0.6}
                />
              </AreaChart>
            </ResponsiveContainer>
          </CardContent>
        </Card>

        {/* Attendance Analytics */}
        <Card>
          <CardHeader>
            <CardTitle>Weekly Attendance</CardTitle>
            <CardDescription>Average attendance rates by day</CardDescription>
          </CardHeader>
          <CardContent>
            <ResponsiveContainer width="100%" height={300}>
              <BarChart data={attendanceData}>
                <CartesianGrid strokeDasharray="3 3" stroke="hsl(var(--border))" />
                <XAxis dataKey="day" stroke="hsl(var(--muted-foreground))" />
                <YAxis stroke="hsl(var(--muted-foreground))" />
                <Tooltip
                  contentStyle={{
                    backgroundColor: "hsl(var(--card))",
                    border: "1px solid hsl(var(--border))",
                    borderRadius: "8px",
                  }}
                />
                <Bar dataKey="rate" fill="hsl(var(--primary))" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </CardContent>
        </Card>
      </div>

      {/* Department Distribution and System Status */}
      <div className="grid gap-6 lg:grid-cols-3">
        {/* Department Distribution */}
        <Card>
          <CardHeader>
            <CardTitle>Department Distribution</CardTitle>
            <CardDescription>Students by department</CardDescription>
          </CardHeader>
          <CardContent>
            <ResponsiveContainer width="100%" height={250}>
              <PieChart>
                <Pie
                  data={departmentData}
                  cx="50%"
                  cy="50%"
                  innerRadius={60}
                  outerRadius={100}
                  paddingAngle={5}
                  dataKey="students"
                >
                  {departmentData.map((entry, index) => (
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
            <div className="space-y-2 mt-4">
              {departmentData.map((dept, index) => (
                <div key={index} className="flex items-center justify-between text-sm">
                  <div className="flex items-center gap-2">
                    <div className="w-3 h-3 rounded-full" style={{ backgroundColor: dept.color }} />
                    <span>{dept.name}</span>
                  </div>
                  <span className="font-medium">{dept.students}</span>
                </div>
              ))}
            </div>
          </CardContent>
        </Card>

        {/* System Alerts */}
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <AlertTriangle className="h-5 w-5" />
              System Alerts
            </CardTitle>
            <CardDescription>Recent system notifications</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
            {systemAlerts.map((alert) => (
              <div key={alert.id} className="rounded-lg border border-border p-3">
                <div className="flex items-start justify-between mb-2">
                  <h4 className="text-sm font-medium">{alert.title}</h4>
                  <Badge variant={alert.priority === "high" ? "destructive" : "secondary"}>{alert.priority}</Badge>
                </div>
                <p className="text-xs text-muted-foreground mb-2">{alert.description}</p>
                <p className="text-xs text-muted-foreground">{alert.time}</p>
              </div>
            ))}
            <Button variant="outline" className="w-full bg-transparent">
              View All Alerts
            </Button>
          </CardContent>
        </Card>

        {/* Recent Activity */}
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <Activity className="h-5 w-5" />
              Recent Activity
            </CardTitle>
            <CardDescription>Latest system activities</CardDescription>
          </CardHeader>
          <CardContent className="space-y-4">
            {recentActivities.map((activity) => (
              <div key={activity.id} className="rounded-lg border border-border p-3">
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <span className="text-sm font-medium">{activity.user}</span>
                    <span className="text-xs text-muted-foreground">{activity.action}</span>
                  </div>
                  <p className="text-xs text-muted-foreground">{activity.target}</p>
                  <p className="text-xs text-muted-foreground">{activity.time}</p>
                </div>
              </div>
            ))}
            <Button variant="outline" className="w-full bg-transparent">
              View Activity Log
            </Button>
          </CardContent>
        </Card>
      </div>

      {/* Quick Actions */}
      <Card>
        <CardHeader>
          <CardTitle>Quick Actions</CardTitle>
          <CardDescription>Common administrative tasks</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <Users className="h-5 w-5" />
              Manage Users
            </Button>
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <Calendar className="h-5 w-5" />
              Schedule Classes
            </Button>
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <Settings className="h-5 w-5" />
              System Settings
            </Button>
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <TrendingUp className="h-5 w-5" />
              Generate Reports
            </Button>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}

export default function AdminDashboard() {
  return (
    <AppShell userRole="admin">
      <Suspense fallback={<div>Loading dashboard...</div>}>
        <DashboardContent />
      </Suspense>
    </AppShell>
  )
}
