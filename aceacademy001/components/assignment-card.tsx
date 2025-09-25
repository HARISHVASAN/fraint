"use client"

import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Progress } from "@/components/ui/progress"
import { Calendar, Clock, FileText, CheckCircle, AlertCircle, XCircle } from "lucide-react"
import { format } from "date-fns"
import { cn } from "@/lib/utils"

interface Assignment {
  id: string
  title: string
  subject: string
  description: string
  dueDate: string
  status: "pending" | "submitted" | "graded" | "overdue"
  priority: "low" | "medium" | "high"
  points: number
  earnedPoints?: number
  submissionCount?: number
  totalStudents?: number
  attachments?: string[]
  instructions?: string
}

interface AssignmentCardProps {
  assignment: Assignment
  userRole?: "student" | "teacher"
  onSubmit?: (assignmentId: string) => void
  onGrade?: (assignmentId: string) => void
  onView?: (assignmentId: string) => void
}

export function AssignmentCard({ assignment, userRole = "student", onSubmit, onGrade, onView }: AssignmentCardProps) {
  const getStatusIcon = (status: string) => {
    switch (status) {
      case "submitted":
        return <CheckCircle className="h-4 w-4 text-green-400" />
      case "graded":
        return <CheckCircle className="h-4 w-4 text-blue-400" />
      case "overdue":
        return <XCircle className="h-4 w-4 text-red-400" />
      default:
        return <AlertCircle className="h-4 w-4 text-yellow-400" />
    }
  }

  const getStatusBadge = (status: string) => {
    const variants = {
      pending: "secondary",
      submitted: "default",
      graded: "default",
      overdue: "destructive",
    } as const

    return (
      <Badge variant={variants[status as keyof typeof variants]} className="flex items-center gap-1">
        {getStatusIcon(status)}
        {status}
      </Badge>
    )
  }

  const getPriorityColor = (priority: string) => {
    switch (priority) {
      case "high":
        return "border-l-red-500"
      case "medium":
        return "border-l-yellow-500"
      default:
        return "border-l-green-500"
    }
  }

  const isOverdue = new Date(assignment.dueDate) < new Date() && assignment.status === "pending"
  const daysUntilDue = Math.ceil(
    (new Date(assignment.dueDate).getTime() - new Date().getTime()) / (1000 * 60 * 60 * 24),
  )

  return (
    <Card className={cn("hover:shadow-md transition-shadow border-l-4", getPriorityColor(assignment.priority))}>
      <CardHeader className="pb-4">
        <div className="flex items-start justify-between">
          <div className="space-y-1">
            <CardTitle className="text-lg">{assignment.title}</CardTitle>
            <CardDescription className="flex items-center gap-2">
              <Badge variant="outline">{assignment.subject}</Badge>
              <span>•</span>
              <span>{assignment.points} points</span>
            </CardDescription>
          </div>
          {getStatusBadge(isOverdue ? "overdue" : assignment.status)}
        </div>
      </CardHeader>

      <CardContent className="space-y-4">
        {/* Description */}
        <p className="text-sm text-muted-foreground line-clamp-2">{assignment.description}</p>

        {/* Due Date and Time Info */}
        <div className="flex items-center gap-4 text-sm text-muted-foreground">
          <div className="flex items-center gap-1">
            <Calendar className="h-3 w-3" />
            <span>Due {format(new Date(assignment.dueDate), "MMM d, yyyy")}</span>
          </div>
          <div className="flex items-center gap-1">
            <Clock className="h-3 w-3" />
            <span
              className={cn(
                daysUntilDue <= 1 && daysUntilDue >= 0 ? "text-yellow-500" : daysUntilDue < 0 ? "text-red-500" : "",
              )}
            >
              {daysUntilDue < 0
                ? `${Math.abs(daysUntilDue)} days overdue`
                : daysUntilDue === 0
                  ? "Due today"
                  : daysUntilDue === 1
                    ? "Due tomorrow"
                    : `${daysUntilDue} days left`}
            </span>
          </div>
        </div>

        {/* Teacher View: Submission Progress */}
        {userRole === "teacher" &&
          assignment.submissionCount !== undefined &&
          assignment.totalStudents !== undefined && (
            <div className="space-y-2">
              <div className="flex justify-between text-sm">
                <span>Submissions</span>
                <span>
                  {assignment.submissionCount}/{assignment.totalStudents}
                </span>
              </div>
              <Progress value={(assignment.submissionCount / assignment.totalStudents) * 100} />
            </div>
          )}

        {/* Student View: Grade Display */}
        {userRole === "student" && assignment.status === "graded" && assignment.earnedPoints !== undefined && (
          <div className="flex items-center justify-between p-3 bg-muted rounded-lg">
            <span className="text-sm font-medium">Grade:</span>
            <div className="text-right">
              <div className="text-lg font-bold">
                {assignment.earnedPoints}/{assignment.points}
              </div>
              <div className="text-sm text-muted-foreground">
                {Math.round((assignment.earnedPoints / assignment.points) * 100)}%
              </div>
            </div>
          </div>
        )}

        {/* Attachments */}
        {assignment.attachments && assignment.attachments.length > 0 && (
          <div className="flex items-center gap-2">
            <FileText className="h-4 w-4 text-muted-foreground" />
            <span className="text-sm text-muted-foreground">
              {assignment.attachments.length} attachment{assignment.attachments.length > 1 ? "s" : ""}
            </span>
          </div>
        )}

        {/* Actions */}
        <div className="flex gap-2 pt-2">
          <Button variant="outline" size="sm" onClick={() => onView?.(assignment.id)} className="flex-1">
            View Details
          </Button>

          {userRole === "student" && assignment.status === "pending" && (
            <Button size="sm" onClick={() => onSubmit?.(assignment.id)} className="flex-1">
              Submit
            </Button>
          )}

          {userRole === "teacher" && (
            <Button
              variant={assignment.submissionCount === assignment.totalStudents ? "default" : "outline"}
              size="sm"
              onClick={() => onGrade?.(assignment.id)}
              className="flex-1"
            >
              {assignment.submissionCount === assignment.totalStudents ? "Grade All" : "Grade"}
            </Button>
          )}
        </div>
      </CardContent>
    </Card>
  )
}
