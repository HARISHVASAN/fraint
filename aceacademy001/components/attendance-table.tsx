"use client"

import { useState } from "react"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Input } from "@/components/ui/input"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"
import { Calendar } from "@/components/ui/calendar"
import { Popover, PopoverContent, PopoverTrigger } from "@/components/ui/popover"
import { CalendarIcon, Search, Download, Users, CheckCircle, XCircle, Clock } from "lucide-react"
import { format } from "date-fns"

interface AttendanceRecord {
  id: string
  studentId: string
  studentName: string
  date: string
  status: "present" | "absent" | "late" | "excused"
  notes?: string
}

interface AttendanceTableProps {
  records: AttendanceRecord[]
  editable?: boolean
  onUpdateAttendance?: (studentId: string, date: string, status: AttendanceRecord["status"]) => void
}

export function AttendanceTable({ records, editable = false, onUpdateAttendance }: AttendanceTableProps) {
  const [selectedDate, setSelectedDate] = useState<Date>(new Date())
  const [searchTerm, setSearchTerm] = useState("")
  const [statusFilter, setStatusFilter] = useState<string>("all")

  // Get unique students
  const students = Array.from(new Set(records.map((r) => r.studentId))).map((id) => {
    const record = records.find((r) => r.studentId === id)
    return {
      id,
      name: record?.studentName || "",
    }
  })

  // Filter students based on search
  const filteredStudents = students.filter((student) => student.name.toLowerCase().includes(searchTerm.toLowerCase()))

  // Get attendance for selected date
  const getAttendanceForDate = (studentId: string, date: Date) => {
    const dateStr = format(date, "yyyy-MM-dd")
    return records.find((r) => r.studentId === studentId && r.date === dateStr)
  }

  const getStatusIcon = (status: AttendanceRecord["status"]) => {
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

  const getStatusBadge = (status: AttendanceRecord["status"]) => {
    const variants = {
      present: "default",
      absent: "destructive",
      late: "secondary",
      excused: "outline",
    } as const

    return (
      <Badge variant={variants[status]} className="flex items-center gap-1">
        {getStatusIcon(status)}
        {status}
      </Badge>
    )
  }

  return (
    <div className="space-y-6">
      {/* Controls */}
      <Card>
        <CardContent className="pt-6">
          <div className="flex flex-col gap-4 md:flex-row md:items-center">
            <div className="relative flex-1">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input
                placeholder="Search students..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="pl-10"
              />
            </div>

            <Popover>
              <PopoverTrigger asChild>
                <Button variant="outline" className="justify-start text-left font-normal bg-transparent">
                  <CalendarIcon className="mr-2 h-4 w-4" />
                  {format(selectedDate, "PPP")}
                </Button>
              </PopoverTrigger>
              <PopoverContent className="w-auto p-0" align="start">
                <Calendar
                  mode="single"
                  selected={selectedDate}
                  onSelect={(date) => date && setSelectedDate(date)}
                  initialFocus
                />
              </PopoverContent>
            </Popover>

            <Select value={statusFilter} onValueChange={setStatusFilter}>
              <SelectTrigger className="w-40">
                <SelectValue placeholder="Filter by status" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">All Status</SelectItem>
                <SelectItem value="present">Present</SelectItem>
                <SelectItem value="absent">Absent</SelectItem>
                <SelectItem value="late">Late</SelectItem>
                <SelectItem value="excused">Excused</SelectItem>
              </SelectContent>
            </Select>

            <Button variant="outline">
              <Download className="h-4 w-4 mr-2" />
              Export
            </Button>
          </div>
        </CardContent>
      </Card>

      {/* Attendance Table */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Users className="h-5 w-5" />
            Attendance for {format(selectedDate, "MMMM d, yyyy")}
          </CardTitle>
          <CardDescription>{editable ? "Mark attendance for students" : "View attendance records"}</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {filteredStudents.map((student) => {
              const attendance = getAttendanceForDate(student.id, selectedDate)
              const currentStatus = attendance?.status || "absent"

              return (
                <div key={student.id} className="flex items-center justify-between rounded-lg border border-border p-4">
                  <div className="flex items-center gap-3">
                    <Avatar>
                      <AvatarImage
                        src={`/abstract-geometric-shapes.png?key=p0mqz&height=40&width=40&query=${student.name}`}
                      />
                      <AvatarFallback>
                        {student.name
                          .split(" ")
                          .map((n) => n[0])
                          .join("")}
                      </AvatarFallback>
                    </Avatar>
                    <div>
                      <h4 className="font-medium">{student.name}</h4>
                      <p className="text-sm text-muted-foreground">Student ID: {student.id}</p>
                    </div>
                  </div>

                  <div className="flex items-center gap-4">
                    {editable ? (
                      <div className="flex gap-2">
                        {(["present", "absent", "late", "excused"] as const).map((status) => (
                          <Button
                            key={status}
                            variant={currentStatus === status ? "default" : "outline"}
                            size="sm"
                            onClick={() => onUpdateAttendance?.(student.id, format(selectedDate, "yyyy-MM-dd"), status)}
                            className="flex items-center gap-1"
                          >
                            {getStatusIcon(status)}
                            {status}
                          </Button>
                        ))}
                      </div>
                    ) : (
                      <div className="flex items-center gap-2">
                        {getStatusBadge(currentStatus)}
                        {attendance?.notes && (
                          <span className="text-sm text-muted-foreground">({attendance.notes})</span>
                        )}
                      </div>
                    )}
                  </div>
                </div>
              )
            })}

            {filteredStudents.length === 0 && (
              <div className="text-center py-8 text-muted-foreground">No students found matching your search.</div>
            )}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}
