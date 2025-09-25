import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Input } from "@/components/ui/input"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"
import { Progress } from "@/components/ui/progress"
import { Users, Search, Mail, Phone, TrendingUp, TrendingDown } from "lucide-react"

const students = [
  {
    id: 1,
    name: "Emma Thompson",
    email: "emma.thompson@school.edu",
    phone: "+1 (555) 123-4567",
    class: "Algebra II",
    grade: "A-",
    attendance: 95,
    assignments: { completed: 12, total: 14 },
    trend: "up",
  },
  {
    id: 2,
    name: "Michael Chen",
    email: "michael.chen@school.edu",
    phone: "+1 (555) 234-5678",
    class: "Calculus",
    grade: "B+",
    attendance: 88,
    assignments: { completed: 9, total: 12 },
    trend: "down",
  },
  {
    id: 3,
    name: "Sofia Rodriguez",
    email: "sofia.rodriguez@school.edu",
    phone: "+1 (555) 345-6789",
    class: "Statistics",
    grade: "A",
    attendance: 97,
    assignments: { completed: 15, total: 15 },
    trend: "up",
  },
  {
    id: 4,
    name: "James Wilson",
    email: "james.wilson@school.edu",
    phone: "+1 (555) 456-7890",
    class: "Algebra II",
    grade: "B-",
    attendance: 82,
    assignments: { completed: 10, total: 14 },
    trend: "down",
  },
]

function StudentsContent() {
  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-balance">Students</h1>
          <p className="text-muted-foreground">Manage and track your students' progress</p>
        </div>
        <Button>Add Student</Button>
      </div>

      {/* Search and Filters */}
      <Card>
        <CardContent className="pt-6">
          <div className="flex items-center gap-4">
            <div className="relative flex-1">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input placeholder="Search students..." className="pl-10" />
            </div>
            <Button variant="outline">Filter</Button>
            <Button variant="outline">Export</Button>
          </div>
        </CardContent>
      </Card>

      {/* Students Grid */}
      <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
        {students.map((student) => (
          <Card key={student.id} className="hover:shadow-md transition-shadow">
            <CardHeader className="pb-4">
              <div className="flex items-center gap-3">
                <Avatar>
                  <AvatarImage src={`/abstract-geometric-shapes.png?height=40&width=40&query=${student.name}`} />
                  <AvatarFallback>
                    {student.name
                      .split(" ")
                      .map((n) => n[0])
                      .join("")}
                  </AvatarFallback>
                </Avatar>
                <div className="flex-1">
                  <CardTitle className="text-lg">{student.name}</CardTitle>
                  <CardDescription>{student.class}</CardDescription>
                </div>
                <div className="flex items-center gap-1">
                  {student.trend === "up" ? (
                    <TrendingUp className="h-4 w-4 text-green-400" />
                  ) : (
                    <TrendingDown className="h-4 w-4 text-red-400" />
                  )}
                  <Badge variant={student.grade.startsWith("A") ? "default" : "secondary"}>{student.grade}</Badge>
                </div>
              </div>
            </CardHeader>
            <CardContent className="space-y-4">
              {/* Contact Info */}
              <div className="space-y-2">
                <div className="flex items-center gap-2 text-sm text-muted-foreground">
                  <Mail className="h-3 w-3" />
                  {student.email}
                </div>
                <div className="flex items-center gap-2 text-sm text-muted-foreground">
                  <Phone className="h-3 w-3" />
                  {student.phone}
                </div>
              </div>

              {/* Progress Metrics */}
              <div className="space-y-3">
                <div>
                  <div className="flex justify-between text-sm mb-1">
                    <span>Attendance</span>
                    <span>{student.attendance}%</span>
                  </div>
                  <Progress value={student.attendance} />
                </div>
                <div>
                  <div className="flex justify-between text-sm mb-1">
                    <span>Assignments</span>
                    <span>
                      {student.assignments.completed}/{student.assignments.total}
                    </span>
                  </div>
                  <Progress value={(student.assignments.completed / student.assignments.total) * 100} />
                </div>
              </div>

              {/* Actions */}
              <div className="flex gap-2 pt-2">
                <Button variant="outline" size="sm" className="flex-1 bg-transparent">
                  View Profile
                </Button>
                <Button variant="outline" size="sm" className="flex-1 bg-transparent">
                  Message
                </Button>
              </div>
            </CardContent>
          </Card>
        ))}
      </div>

      {/* Summary Card */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Users className="h-5 w-5" />
            Class Summary
          </CardTitle>
        </CardHeader>
        <CardContent>
          <div className="grid gap-4 md:grid-cols-4">
            <div className="text-center">
              <div className="text-2xl font-bold">{students.length}</div>
              <div className="text-sm text-muted-foreground">Total Students</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold">
                {Math.round(students.reduce((acc, s) => acc + s.attendance, 0) / students.length)}%
              </div>
              <div className="text-sm text-muted-foreground">Avg Attendance</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold">{students.reduce((acc, s) => acc + s.assignments.completed, 0)}</div>
              <div className="text-sm text-muted-foreground">Assignments Completed</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold">{students.filter((s) => s.grade.startsWith("A")).length}</div>
              <div className="text-sm text-muted-foreground">A-Grade Students</div>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}

export default function StudentsPage() {
  return (
    <AppShell userRole="teacher">
      <Suspense fallback={<div>Loading students...</div>}>
        <StudentsContent />
      </Suspense>
    </AppShell>
  )
}
