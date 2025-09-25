import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { ScheduleCalendar } from "@/components/schedule-calendar"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { Clock, MapPin, User, Calendar, BookOpen } from "lucide-react"

// Mock schedule data
const scheduleEvents = [
  {
    id: "1",
    title: "Mathematics",
    subject: "Algebra II",
    startTime: "09:00",
    endTime: "10:30",
    date: "2024-01-15",
    room: "Room 105",
    instructor: "Dr. Sarah Mitchell",
    type: "class" as const,
  },
  {
    id: "2",
    title: "English Literature",
    subject: "English",
    startTime: "11:00",
    endTime: "12:30",
    date: "2024-01-15",
    room: "Room 201",
    instructor: "Ms. Lisa Anderson",
    type: "class" as const,
  },
  {
    id: "3",
    title: "Chemistry Lab",
    subject: "Chemistry",
    startTime: "14:00",
    endTime: "15:30",
    date: "2024-01-15",
    room: "Lab 3",
    instructor: "Prof. James Wilson",
    type: "class" as const,
  },
  {
    id: "4",
    title: "Midterm Exam",
    subject: "Mathematics",
    startTime: "09:00",
    endTime: "11:00",
    date: "2024-01-18",
    room: "Room 105",
    instructor: "Dr. Sarah Mitchell",
    type: "exam" as const,
  },
]

const todayClasses = scheduleEvents.filter((event) => event.date === "2024-01-15")

const upcomingEvents = [
  {
    id: "5",
    title: "Parent-Teacher Conference",
    date: "2024-01-20",
    time: "15:00",
    type: "meeting",
  },
  {
    id: "6",
    title: "Science Fair",
    date: "2024-01-25",
    time: "10:00",
    type: "event",
  },
  {
    id: "7",
    title: "Final Exams Begin",
    date: "2024-02-01",
    time: "09:00",
    type: "exam",
  },
]

function ScheduleContent() {
  const handleEventClick = (event: any) => {
    console.log("Event clicked:", event)
    // In a real app, this would open an event detail modal
  }

  const handleDateClick = (date: Date) => {
    console.log("Date clicked:", date)
    // In a real app, this could navigate to day view or create new event
  }

  const getEventTypeColor = (type: string) => {
    const colors = {
      class: "default",
      exam: "destructive",
      meeting: "secondary",
      event: "outline",
    } as const
    return colors[type as keyof typeof colors] || "default"
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-balance">My Schedule</h1>
        <p className="text-muted-foreground">View your classes, exams, and important events</p>
      </div>

      {/* Today's Classes */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <BookOpen className="h-5 w-5" />
            Today's Classes
          </CardTitle>
          <CardDescription>Your schedule for today</CardDescription>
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
                      <User className="h-3 w-3" />
                      {class_.instructor}
                    </div>
                  </div>
                </div>
                <Button variant="outline" size="sm">
                  View Details
                </Button>
              </div>
            ))}
          </div>
        </CardContent>
      </Card>

      {/* Calendar */}
      <ScheduleCalendar
        events={scheduleEvents}
        view="week"
        onEventClick={handleEventClick}
        onDateClick={handleDateClick}
      />

      {/* Upcoming Events */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Calendar className="h-5 w-5" />
            Upcoming Events
          </CardTitle>
          <CardDescription>Important dates and deadlines</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {upcomingEvents.map((event) => (
              <div key={event.id} className="flex items-center justify-between rounded-lg border border-border p-4">
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <h4 className="font-medium">{event.title}</h4>
                    <Badge variant={getEventTypeColor(event.type)}>{event.type}</Badge>
                  </div>
                  <div className="flex items-center gap-2 text-sm text-muted-foreground">
                    <Calendar className="h-3 w-3" />
                    {event.date} at {event.time}
                  </div>
                </div>
                <Button variant="outline" size="sm">
                  Add to Calendar
                </Button>
              </div>
            ))}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}

export default function StudentSchedulePage() {
  return (
    <AppShell userRole="student">
      <Suspense fallback={<div>Loading schedule...</div>}>
        <ScheduleContent />
      </Suspense>
    </AppShell>
  )
}
