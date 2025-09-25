"use client"

import { useState } from "react"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Calendar, ChevronLeft, ChevronRight, Clock, MapPin } from "lucide-react"
import {
  format,
  startOfWeek,
  addDays,
  isSameDay,
  addWeeks,
  subWeeks,
  startOfMonth,
  endOfMonth,
  eachDayOfInterval,
  isSameMonth,
} from "date-fns"
import { cn } from "@/lib/utils"

interface ScheduleEvent {
  id: string
  title: string
  subject: string
  startTime: string
  endTime: string
  date: string
  room: string
  instructor?: string
  students?: number
  type: "class" | "exam" | "meeting" | "event"
  color?: string
}

interface ScheduleCalendarProps {
  events: ScheduleEvent[]
  view?: "week" | "month" | "day"
  editable?: boolean
  onEventClick?: (event: ScheduleEvent) => void
  onDateClick?: (date: Date) => void
}

export function ScheduleCalendar({
  events,
  view = "week",
  editable = false,
  onEventClick,
  onDateClick,
}: ScheduleCalendarProps) {
  const [currentDate, setCurrentDate] = useState(new Date())
  const [currentView, setCurrentView] = useState(view)

  const navigateWeek = (direction: "prev" | "next") => {
    setCurrentDate(direction === "next" ? addWeeks(currentDate, 1) : subWeeks(currentDate, 1))
  }

  const navigateMonth = (direction: "prev" | "next") => {
    const newDate = new Date(currentDate)
    newDate.setMonth(newDate.getMonth() + (direction === "next" ? 1 : -1))
    setCurrentDate(newDate)
  }

  const getEventsForDate = (date: Date) => {
    const dateStr = format(date, "yyyy-MM-dd")
    return events.filter((event) => event.date === dateStr)
  }

  const getEventColor = (type: string) => {
    const colors = {
      class: "bg-primary/10 border-primary text-primary",
      exam: "bg-red-500/10 border-red-500 text-red-500",
      meeting: "bg-blue-500/10 border-blue-500 text-blue-500",
      event: "bg-green-500/10 border-green-500 text-green-500",
    }
    return colors[type as keyof typeof colors] || colors.class
  }

  const WeekView = () => {
    const weekStart = startOfWeek(currentDate)
    const weekDays = Array.from({ length: 7 }, (_, i) => addDays(weekStart, i))
    const timeSlots = Array.from({ length: 12 }, (_, i) => `${8 + i}:00`)

    return (
      <div className="space-y-4">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2">
            <Button variant="outline" size="icon" onClick={() => navigateWeek("prev")}>
              <ChevronLeft className="h-4 w-4" />
            </Button>
            <h3 className="text-lg font-semibold">
              {format(weekStart, "MMM d")} - {format(addDays(weekStart, 6), "MMM d, yyyy")}
            </h3>
            <Button variant="outline" size="icon" onClick={() => navigateWeek("next")}>
              <ChevronRight className="h-4 w-4" />
            </Button>
          </div>
          <Button variant="outline" onClick={() => setCurrentDate(new Date())}>
            Today
          </Button>
        </div>

        <div className="grid grid-cols-8 gap-px bg-border rounded-lg overflow-hidden">
          {/* Time column header */}
          <div className="bg-card p-2 text-center text-sm font-medium text-muted-foreground">Time</div>

          {/* Day headers */}
          {weekDays.map((day) => (
            <div
              key={day.toISOString()}
              className={cn(
                "bg-card p-2 text-center text-sm font-medium",
                isSameDay(day, new Date()) && "bg-primary/5 text-primary",
              )}
            >
              <div>{format(day, "EEE")}</div>
              <div className="text-lg">{format(day, "d")}</div>
            </div>
          ))}

          {/* Time slots and events */}
          {timeSlots.map((time) => (
            <div key={time} className="contents">
              {/* Time label */}
              <div className="bg-card p-2 text-xs text-muted-foreground border-t border-border">{time}</div>

              {/* Day columns */}
              {weekDays.map((day) => {
                const dayEvents = getEventsForDate(day).filter((event) =>
                  event.startTime.startsWith(time.split(":")[0]),
                )

                return (
                  <div
                    key={`${day.toISOString()}-${time}`}
                    className="bg-card p-1 min-h-[60px] border-t border-border cursor-pointer hover:bg-accent/50"
                    onClick={() => onDateClick?.(day)}
                  >
                    {dayEvents.map((event) => (
                      <div
                        key={event.id}
                        className={cn(
                          "p-2 rounded text-xs border mb-1 cursor-pointer hover:opacity-80",
                          getEventColor(event.type),
                        )}
                        onClick={(e) => {
                          e.stopPropagation()
                          onEventClick?.(event)
                        }}
                      >
                        <div className="font-medium truncate">{event.title}</div>
                        <div className="flex items-center gap-1 mt-1">
                          <Clock className="h-3 w-3" />
                          <span>
                            {event.startTime}-{event.endTime}
                          </span>
                        </div>
                        <div className="flex items-center gap-1">
                          <MapPin className="h-3 w-3" />
                          <span>{event.room}</span>
                        </div>
                      </div>
                    ))}
                  </div>
                )
              })}
            </div>
          ))}
        </div>
      </div>
    )
  }

  const MonthView = () => {
    const monthStart = startOfMonth(currentDate)
    const monthEnd = endOfMonth(currentDate)
    const calendarDays = eachDayOfInterval({ start: monthStart, end: monthEnd })

    return (
      <div className="space-y-4">
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-2">
            <Button variant="outline" size="icon" onClick={() => navigateMonth("prev")}>
              <ChevronLeft className="h-4 w-4" />
            </Button>
            <h3 className="text-lg font-semibold">{format(currentDate, "MMMM yyyy")}</h3>
            <Button variant="outline" size="icon" onClick={() => navigateMonth("next")}>
              <ChevronRight className="h-4 w-4" />
            </Button>
          </div>
          <Button variant="outline" onClick={() => setCurrentDate(new Date())}>
            Today
          </Button>
        </div>

        <div className="grid grid-cols-7 gap-px bg-border rounded-lg overflow-hidden">
          {/* Day headers */}
          {["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"].map((day) => (
            <div key={day} className="bg-card p-2 text-center text-sm font-medium text-muted-foreground">
              {day}
            </div>
          ))}

          {/* Calendar days */}
          {calendarDays.map((day) => {
            const dayEvents = getEventsForDate(day)
            const isToday = isSameDay(day, new Date())
            const isCurrentMonth = isSameMonth(day, currentDate)

            return (
              <div
                key={day.toISOString()}
                className={cn(
                  "bg-card p-2 min-h-[100px] cursor-pointer hover:bg-accent/50",
                  !isCurrentMonth && "opacity-50",
                  isToday && "bg-primary/5",
                )}
                onClick={() => onDateClick?.(day)}
              >
                <div className={cn("text-sm font-medium mb-1", isToday && "text-primary")}>{format(day, "d")}</div>
                <div className="space-y-1">
                  {dayEvents.slice(0, 3).map((event) => (
                    <div
                      key={event.id}
                      className={cn(
                        "p-1 rounded text-xs border truncate cursor-pointer hover:opacity-80",
                        getEventColor(event.type),
                      )}
                      onClick={(e) => {
                        e.stopPropagation()
                        onEventClick?.(event)
                      }}
                    >
                      {event.title}
                    </div>
                  ))}
                  {dayEvents.length > 3 && (
                    <div className="text-xs text-muted-foreground">+{dayEvents.length - 3} more</div>
                  )}
                </div>
              </div>
            )
          })}
        </div>
      </div>
    )
  }

  return (
    <Card>
      <CardHeader>
        <div className="flex items-center justify-between">
          <div>
            <CardTitle className="flex items-center gap-2">
              <Calendar className="h-5 w-5" />
              Schedule Calendar
            </CardTitle>
            <CardDescription>{currentView === "week" ? "Weekly" : "Monthly"} view of your schedule</CardDescription>
          </div>
          <Select value={currentView} onValueChange={(value: "week" | "month") => setCurrentView(value)}>
            <SelectTrigger className="w-32">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="week">Week</SelectItem>
              <SelectItem value="month">Month</SelectItem>
            </SelectContent>
          </Select>
        </div>
      </CardHeader>
      <CardContent>{currentView === "week" ? <WeekView /> : <MonthView />}</CardContent>
    </Card>
  )
}
