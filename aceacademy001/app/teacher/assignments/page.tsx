import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { AssignmentCard } from "@/components/assignment-card"
import { KPICard } from "@/components/kpi-card"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs"
import { Search, Filter, Plus, BookOpen, Users, Clock, CheckCircle } from "lucide-react"

// Mock teacher assignments data
const teacherAssignments = [
  {
    id: "1",
    title: "Quadratic Equations Test",
    subject: "Algebra II",
    description: "Comprehensive test covering quadratic equations, factoring, and graphing.",
    dueDate: "2024-01-20",
    status: "pending" as const,
    priority: "high" as const,
    points: 100,
    submissionCount: 25,
    totalStudents: 28,
    attachments: ["test_questions.pdf"],
  },
  {
    id: "2",
    title: "Derivative Problems",
    subject: "Calculus",
    description: "Practice problems on derivatives including chain rule and product rule.",
    dueDate: "2024-01-25",
    status: "graded" as const,
    priority: "medium" as const,
    points: 80,
    submissionCount: 24,
    totalStudents: 24,
    attachments: ["problems.pdf", "solutions.pdf"],
  },
  {
    id: "3",
    title: "Statistics Project",
    subject: "Statistics",
    description: "Data analysis project using real-world datasets.",
    dueDate: "2024-01-30",
    status: "pending" as const,
    priority: "high" as const,
    points: 150,
    submissionCount: 18,
    totalStudents: 31,
    attachments: ["project_guidelines.pdf", "datasets.zip"],
  },
]

const teacherStats = {
  totalAssignments: teacherAssignments.length,
  activeAssignments: teacherAssignments.filter((a) => a.status === "pending").length,
  totalSubmissions: teacherAssignments.reduce((acc, a) => acc + (a.submissionCount || 0), 0),
  pendingGrading: teacherAssignments.filter((a) => a.submissionCount === a.totalStudents && a.status === "pending")
    .length,
}

function AssignmentsContent() {
  const handleGrade = (assignmentId: string) => {
    console.log("Grade assignment:", assignmentId)
    // In a real app, this would navigate to grading interface
  }

  const handleView = (assignmentId: string) => {
    console.log("View assignment:", assignmentId)
    // In a real app, this would navigate to assignment management page
  }

  const filterAssignments = (status?: string) => {
    if (!status || status === "all") return teacherAssignments
    return teacherAssignments.filter((a) => a.status === status)
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-balance">Assignment Management</h1>
          <p className="text-muted-foreground">Create and manage assignments for your classes</p>
        </div>
        <Button>
          <Plus className="h-4 w-4 mr-2" />
          Create Assignment
        </Button>
      </div>

      {/* KPI Cards */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <KPICard
          title="Total Assignments"
          value={teacherStats.totalAssignments}
          description="This semester"
          icon={BookOpen}
        />
        <KPICard
          title="Active Assignments"
          value={teacherStats.activeAssignments}
          description="Currently open"
          icon={Clock}
        />
        <KPICard
          title="Total Submissions"
          value={teacherStats.totalSubmissions}
          change="+12 this week"
          changeType="positive"
          icon={Users}
        />
        <KPICard
          title="Pending Grading"
          value={teacherStats.pendingGrading}
          description="Ready to grade"
          icon={CheckCircle}
        />
      </div>

      {/* Search and Filters */}
      <Card>
        <CardContent className="pt-6">
          <div className="flex flex-col gap-4 md:flex-row md:items-center">
            <div className="relative flex-1">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input placeholder="Search assignments..." className="pl-10" />
            </div>
            <Select>
              <SelectTrigger className="w-40">
                <SelectValue placeholder="Class" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">All Classes</SelectItem>
                <SelectItem value="algebra">Algebra II</SelectItem>
                <SelectItem value="calculus">Calculus</SelectItem>
                <SelectItem value="statistics">Statistics</SelectItem>
              </SelectContent>
            </Select>
            <Select>
              <SelectTrigger className="w-40">
                <SelectValue placeholder="Priority" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">All Priority</SelectItem>
                <SelectItem value="high">High</SelectItem>
                <SelectItem value="medium">Medium</SelectItem>
                <SelectItem value="low">Low</SelectItem>
              </SelectContent>
            </Select>
            <Button variant="outline">
              <Filter className="h-4 w-4 mr-2" />
              More Filters
            </Button>
          </div>
        </CardContent>
      </Card>

      {/* Assignment Tabs */}
      <Tabs defaultValue="all" className="space-y-6">
        <TabsList className="grid w-full grid-cols-4">
          <TabsTrigger value="all">All ({teacherStats.totalAssignments})</TabsTrigger>
          <TabsTrigger value="pending">Active ({teacherStats.activeAssignments})</TabsTrigger>
          <TabsTrigger value="graded">
            Graded ({teacherAssignments.filter((a) => a.status === "graded").length})
          </TabsTrigger>
          <TabsTrigger value="draft">Drafts (0)</TabsTrigger>
        </TabsList>

        <TabsContent value="all" className="space-y-6">
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {filterAssignments().map((assignment) => (
              <AssignmentCard
                key={assignment.id}
                assignment={assignment}
                userRole="teacher"
                onGrade={handleGrade}
                onView={handleView}
              />
            ))}
          </div>
        </TabsContent>

        <TabsContent value="pending" className="space-y-6">
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {filterAssignments("pending").map((assignment) => (
              <AssignmentCard
                key={assignment.id}
                assignment={assignment}
                userRole="teacher"
                onGrade={handleGrade}
                onView={handleView}
              />
            ))}
          </div>
        </TabsContent>

        <TabsContent value="graded" className="space-y-6">
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {filterAssignments("graded").map((assignment) => (
              <AssignmentCard
                key={assignment.id}
                assignment={assignment}
                userRole="teacher"
                onGrade={handleGrade}
                onView={handleView}
              />
            ))}
          </div>
        </TabsContent>

        <TabsContent value="draft" className="space-y-6">
          <div className="text-center py-12">
            <BookOpen className="h-12 w-12 text-muted-foreground mx-auto mb-4" />
            <h3 className="text-lg font-semibold mb-2">No draft assignments</h3>
            <p className="text-muted-foreground mb-4">Create your first assignment to get started.</p>
            <Button>
              <Plus className="h-4 w-4 mr-2" />
              Create Assignment
            </Button>
          </div>
        </TabsContent>
      </Tabs>

      {/* Quick Actions */}
      <Card>
        <CardHeader>
          <CardTitle>Quick Actions</CardTitle>
          <CardDescription>Common assignment management tasks</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <Plus className="h-5 w-5" />
              Create Assignment
            </Button>
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <CheckCircle className="h-5 w-5" />
              Grade Submissions
            </Button>
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <Users className="h-5 w-5" />
              View Analytics
            </Button>
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <BookOpen className="h-5 w-5" />
              Assignment Templates
            </Button>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}

export default function TeacherAssignmentsPage() {
  return (
    <AppShell userRole="teacher">
      <Suspense fallback={<div>Loading assignments...</div>}>
        <AssignmentsContent />
      </Suspense>
    </AppShell>
  )
}
