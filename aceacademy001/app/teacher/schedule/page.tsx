import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { ScheduleCalendar } from "@/components/schedule-calendar"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Plus, Clock, MapPin, Users, Calendar, BookOpen } from "lucide-react"

// Mock teacher schedule data
const teacherScheduleEvents = [
  {
    id: "1",
    title: "Algebra II - Period 1",
    subject: "Mathematics",
    startTime: "09:00",
    endTime: "10:30",
    date: "2024-01-15",
    room: "Room 105",
    students: 28,
    type: "class" as const,
  },
  {
    id: "2",
    title: "Calculus - Period 2",
    subject: "Mathematics",
    startTime: "11:00",
    endTime: "12:30",
    date: "2024-01-15",
    room: "Room 105",
    students: 24,
    type: "class" as const,
  },
  {
    id: "3",
    title: "Statistics - Period 3",
    subject: "Mathematics",
    startTime: "14:00",
    endTime: "15:30",
    date: "2024-01-15",
    room: "Room 107",
    students: 31,
    type: "class" as const,
  },
  {
    id: "4",
    title: "Faculty Meeting",
    subject: "Administration",
    startTime: "16:00",
    endTime: "17:00",
    date: "2024-01-15",
    room: "Conference Room",
    type: "meeting" as const,
  },
  {
    id: "5",
    title: "Parent Conferences",
    subject: "Meetings",
    startTime: "15:00",
    endTime: "18:00",
    date: "2024-01-18",
    room: "Room 105",
    type: "meeting" as const,
  },
]

const todayClasses = teacherScheduleEvents.filter((event) => event.date === "2024-01-15" && event.type === "class")

const classStats = {
  totalClasses: 5,
  totalStudents: 127,
  hoursPerWeek: 20,
  roomsUsed: 3,
}

function ScheduleContent() {
  const handleEventClick = (event: any) => {
    console.log("Event clicked:", event)
    // In a real app, this would open class management or event details
  }

  const handleDateClick = (date: Date) => {
    console.log("Date clicked:", date)
    // In a real app, this could create new class or event
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-balance">Teaching Schedule</h1>
          <p className="text-muted-foreground">Manage your classes and teaching schedule</p>
        </div>
        <Button>
          <Plus className="h-4 w-4 mr-2" />
          Add Class
        </Button>
      </div>

      {/* Schedule Stats */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-muted-foreground">Total Classes</p>
                <p className="text-2xl font-bold">{classStats.totalClasses}</p>
              </div>
              <BookOpen className="h-8 w-8 text-muted-foreground" />
            </div>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-muted-foreground">Total Students</p>
                <p className="text-2xl font-bold">{classStats.totalStudents}</p>
              </div>
              <Users className="h-8 w-8 text-muted-foreground" />
            </div>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-muted-foreground">Hours/Week</p>
                <p className="text-2xl font-bold">{classStats.hoursPerWeek}</p>
              </div>
              <Clock className="h-8 w-8 text-muted-foreground" />
            </div>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="pt-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-muted-foreground">Rooms Used</p>
                <p className="text-2xl font-bold">{classStats.roomsUsed}</p>
              </div>
              <MapPin className="h-8 w-8 text-muted-foreground" />
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Today's Classes */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <BookOpen className="h-5 w-5" />
            Today's Classes
          </CardTitle>
          <CardDescription>Your teaching schedule for today</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {todayClasses.map((class_) => (
              <div key={class_.id} className="flex items-center justify-between rounded-lg border border-border p-4">
                <div className="space-y-2">
                  <div className="flex items-center gap-2">
                    <h4 className="font-medium">{class_.title}</h4>
                    <Badge variant="outline">{class_.subject}</Badge>
                  </div>
                  <div className="flex items-center gap-4 text-sm text-muted-foreground">
                    <div className="flex items-center gap-1">
                      <Clock className="h-3 w-3" />
                      {class_.startTime} - {class_.endTime}
                    </div>
                    <div className="flex items-center gap-1">
                      <MapPin className="h-3 w-3" />
                      {class_.room}
                    </div>
                    <div className="flex items-center gap-1">
                      <Users className="h-3 w-3" />
                      {class_.students} students
                    </div>
                  </div>
                </div>
                <div className="flex gap-2">
                  <Button variant="outline" size="sm">
                    Take Attendance
                  </Button>
                  <Button variant="outline" size="sm">
                    Manage Class
                  </Button>
                </div>
              </div>
            ))}
          </div>
        </CardContent>
      </Card>

      {/* Calendar */}
      <ScheduleCalendar
        events={teacherScheduleEvents}
        view="week"
        editable={true}
        onEventClick={handleEventClick}
        onDateClick={handleDateClick}
      />

      {/* Quick Actions */}
      <Card>
        <CardHeader>
          <CardTitle>Quick Actions</CardTitle>
          <CardDescription>Common scheduling tasks</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <Plus className="h-5 w-5" />
              Schedule Class
            </Button>
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <Calendar className="h-5 w-5" />
              Book Room
            </Button>
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <Users className="h-5 w-5" />
              Manage Students
            </Button>
            <Button variant="outline" className="h-20 flex-col gap-2 bg-transparent">
              <Clock className="h-5 w-5" />
              Office Hours
            </Button>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}

export default function TeacherSchedulePage() {
  return (
    <AppShell userRole="teacher">
      <Suspense fallback={<div>Loading schedule...</div>}>
        <ScheduleContent />
      </Suspense>
    </AppShell>
  )
}
