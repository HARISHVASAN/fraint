"use client"

import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { AssignmentCard } from "@/components/assignment-card"
import { KPICard } from "@/components/kpi-card"
import { Card, CardContent } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs"
import { Search, Filter, BookOpen, Clock, CheckCircle, AlertTriangle } from "lucide-react"

// Mock assignments data
const assignments = [
  {
    id: "1",
    title: "Quadratic Equations Problem Set",
    subject: "Mathematics",
    description:
      "Solve the given quadratic equations using various methods including factoring, completing the square, and the quadratic formula.",
    dueDate: "2024-01-20",
    status: "pending" as const,
    priority: "high" as const,
    points: 100,
    attachments: ["problem_set.pdf"],
  },
  {
    id: "2",
    title: "Essay on Climate Change",
    subject: "English",
    description:
      "Write a 1500-word essay discussing the causes and effects of climate change, including potential solutions.",
    dueDate: "2024-01-25",
    status: "submitted" as const,
    priority: "medium" as const,
    points: 150,
    attachments: ["essay_guidelines.pdf", "sources.pdf"],
  },
  {
    id: "3",
    title: "Chemical Reactions Lab Report",
    subject: "Chemistry",
    description: "Complete the lab report for the chemical reactions experiment conducted in class.",
    dueDate: "2024-01-15",
    status: "graded" as const,
    priority: "high" as const,
    points: 80,
    earnedPoints: 75,
    attachments: ["lab_template.docx"],
  },
  {
    id: "4",
    title: "World War II Timeline",
    subject: "History",
    description: "Create a detailed timeline of major events during World War II with explanations.",
    dueDate: "2024-01-12",
    status: "overdue" as const,
    priority: "medium" as const,
    points: 60,
    attachments: [],
  },
]

const assignmentStats = {
  total: assignments.length,
  pending: assignments.filter((a) => a.status === "pending").length,
  submitted: assignments.filter((a) => a.status === "submitted").length,
  graded: assignments.filter((a) => a.status === "graded").length,
  overdue: assignments.filter((a) => a.status === "overdue").length,
  averageGrade: 87.5,
}

function AssignmentsContent() {
  const handleSubmit = (assignmentId: string) => {
    console.log("Submit assignment:", assignmentId)
    // In a real app, this would open submission modal or navigate to submission page
  }

  const handleView = (assignmentId: string) => {
    console.log("View assignment:", assignmentId)
    // In a real app, this would navigate to assignment detail page
  }

  const filterAssignments = (status?: string) => {
    if (!status || status === "all") return assignments
    return assignments.filter((a) => a.status === status)
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-balance">My Assignments</h1>
        <p className="text-muted-foreground">Track and submit your assignments</p>
      </div>

      {/* KPI Cards */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <KPICard title="Total Assignments" value={assignmentStats.total} description="This semester" icon={BookOpen} />
        <KPICard title="Pending" value={assignmentStats.pending} description="Need to submit" icon={Clock} />
        <KPICard
          title="Completed"
          value={assignmentStats.submitted + assignmentStats.graded}
          change={`${Math.round(((assignmentStats.submitted + assignmentStats.graded) / assignmentStats.total) * 100)}% completion rate`}
          changeType="positive"
          icon={CheckCircle}
        />
        <KPICard title="Overdue" value={assignmentStats.overdue} description="Require attention" icon={AlertTriangle} />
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
                <SelectValue placeholder="Subject" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">All Subjects</SelectItem>
                <SelectItem value="mathematics">Mathematics</SelectItem>
                <SelectItem value="english">English</SelectItem>
                <SelectItem value="chemistry">Chemistry</SelectItem>
                <SelectItem value="history">History</SelectItem>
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
        <TabsList className="grid w-full grid-cols-5">
          <TabsTrigger value="all">All ({assignmentStats.total})</TabsTrigger>
          <TabsTrigger value="pending">Pending ({assignmentStats.pending})</TabsTrigger>
          <TabsTrigger value="submitted">Submitted ({assignmentStats.submitted})</TabsTrigger>
          <TabsTrigger value="graded">Graded ({assignmentStats.graded})</TabsTrigger>
          <TabsTrigger value="overdue">Overdue ({assignmentStats.overdue})</TabsTrigger>
        </TabsList>

        <TabsContent value="all" className="space-y-6">
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {filterAssignments().map((assignment) => (
              <AssignmentCard
                key={assignment.id}
                assignment={assignment}
                userRole="student"
                onSubmit={handleSubmit}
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
                userRole="student"
                onSubmit={handleSubmit}
                onView={handleView}
              />
            ))}
          </div>
        </TabsContent>

        <TabsContent value="submitted" className="space-y-6">
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {filterAssignments("submitted").map((assignment) => (
              <AssignmentCard
                key={assignment.id}
                assignment={assignment}
                userRole="student"
                onSubmit={handleSubmit}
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
                userRole="student"
                onSubmit={handleSubmit}
                onView={handleView}
              />
            ))}
          </div>
        </TabsContent>

        <TabsContent value="overdue" className="space-y-6">
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {filterAssignments("overdue").map((assignment) => (
              <AssignmentCard
                key={assignment.id}
                assignment={assignment}
                userRole="student"
                onSubmit={handleSubmit}
                onView={handleView}
              />
            ))}
          </div>
        </TabsContent>
      </Tabs>
    </div>
  )
}

export default function StudentAssignmentsPage() {
  return (
    <AppShell userRole="student">
      <Suspense fallback={<div>Loading assignments...</div>}>
        <AssignmentsContent />
      </Suspense>
    </AppShell>
  )
}
