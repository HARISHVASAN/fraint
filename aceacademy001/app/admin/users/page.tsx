import { Suspense } from "react"
import { AppShell } from "@/components/app-shell"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Input } from "@/components/ui/input"
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select"
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs"
import { Users, Search, Plus, Filter, MoreHorizontal, Mail, Phone, Calendar } from "lucide-react"

const users = {
  students: [
    {
      id: 1,
      name: "Emma Thompson",
      email: "emma.thompson@school.edu",
      phone: "+1 (555) 123-4567",
      grade: "Grade 10",
      status: "active",
      joinDate: "2023-09-01",
      lastActive: "2 hours ago",
    },
    {
      id: 2,
      name: "Michael Chen",
      email: "michael.chen@school.edu",
      phone: "+1 (555) 234-5678",
      grade: "Grade 11",
      status: "active",
      joinDate: "2023-09-01",
      lastActive: "1 day ago",
    },
    {
      id: 3,
      name: "Sofia Rodriguez",
      email: "sofia.rodriguez@school.edu",
      phone: "+1 (555) 345-6789",
      grade: "Grade 12",
      status: "inactive",
      joinDate: "2023-09-01",
      lastActive: "1 week ago",
    },
  ],
  teachers: [
    {
      id: 1,
      name: "Dr. Sarah Mitchell",
      email: "sarah.mitchell@school.edu",
      phone: "+1 (555) 987-6543",
      department: "Mathematics",
      status: "active",
      joinDate: "2020-08-15",
      lastActive: "30 minutes ago",
    },
    {
      id: 2,
      name: "Prof. James Wilson",
      email: "james.wilson@school.edu",
      phone: "+1 (555) 876-5432",
      department: "Science",
      status: "active",
      joinDate: "2019-08-20",
      lastActive: "1 hour ago",
    },
    {
      id: 3,
      name: "Ms. Lisa Anderson",
      email: "lisa.anderson@school.edu",
      phone: "+1 (555) 765-4321",
      department: "English",
      status: "pending",
      joinDate: "2024-01-10",
      lastActive: "Never",
    },
  ],
  admins: [
    {
      id: 1,
      name: "John Administrator",
      email: "john.admin@school.edu",
      phone: "+1 (555) 111-2222",
      role: "Super Admin",
      status: "active",
      joinDate: "2018-01-01",
      lastActive: "5 minutes ago",
    },
    {
      id: 2,
      name: "Mary Manager",
      email: "mary.manager@school.edu",
      phone: "+1 (555) 333-4444",
      role: "System Admin",
      status: "active",
      joinDate: "2019-03-15",
      lastActive: "2 hours ago",
    },
  ],
}

function UserCard({ user, type }: { user: any; type: string }) {
  return (
    <Card className="hover:shadow-md transition-shadow">
      <CardContent className="pt-6">
        <div className="flex items-start justify-between mb-4">
          <div className="flex items-center gap-3">
            <Avatar>
              <AvatarImage src={`/abstract-geometric-shapes.png?key=p0mqz&height=40&width=40&query=${user.name}`} />
              <AvatarFallback>
                {user.name
                  .split(" ")
                  .map((n: string) => n[0])
                  .join("")}
              </AvatarFallback>
            </Avatar>
            <div>
              <h3 className="font-semibold">{user.name}</h3>
              <p className="text-sm text-muted-foreground">
                {type === "students" ? user.grade : type === "teachers" ? user.department : user.role}
              </p>
            </div>
          </div>
          <div className="flex items-center gap-2">
            <Badge variant={user.status === "active" ? "default" : user.status === "pending" ? "secondary" : "outline"}>
              {user.status}
            </Badge>
            <Button variant="ghost" size="icon">
              <MoreHorizontal className="h-4 w-4" />
            </Button>
          </div>
        </div>

        <div className="space-y-2 text-sm">
          <div className="flex items-center gap-2 text-muted-foreground">
            <Mail className="h-3 w-3" />
            {user.email}
          </div>
          <div className="flex items-center gap-2 text-muted-foreground">
            <Phone className="h-3 w-3" />
            {user.phone}
          </div>
          <div className="flex items-center gap-2 text-muted-foreground">
            <Calendar className="h-3 w-3" />
            Joined {user.joinDate}
          </div>
        </div>

        <div className="flex justify-between items-center mt-4 pt-4 border-t border-border">
          <span className="text-xs text-muted-foreground">Last active: {user.lastActive}</span>
          <div className="flex gap-2">
            <Button variant="outline" size="sm">
              Edit
            </Button>
            <Button variant="outline" size="sm">
              Message
            </Button>
          </div>
        </div>
      </CardContent>
    </Card>
  )
}

function UsersContent() {
  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-balance">User Management</h1>
          <p className="text-muted-foreground">Manage students, teachers, and administrators</p>
        </div>
        <Button>
          <Plus className="h-4 w-4 mr-2" />
          Add User
        </Button>
      </div>

      {/* Search and Filters */}
      <Card>
        <CardContent className="pt-6">
          <div className="flex items-center gap-4">
            <div className="relative flex-1">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input placeholder="Search users..." className="pl-10" />
            </div>
            <Select>
              <SelectTrigger className="w-40">
                <SelectValue placeholder="Status" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="all">All Status</SelectItem>
                <SelectItem value="active">Active</SelectItem>
                <SelectItem value="inactive">Inactive</SelectItem>
                <SelectItem value="pending">Pending</SelectItem>
              </SelectContent>
            </Select>
            <Button variant="outline">
              <Filter className="h-4 w-4 mr-2" />
              Filter
            </Button>
            <Button variant="outline">Export</Button>
          </div>
        </CardContent>
      </Card>

      {/* User Tabs */}
      <Tabs defaultValue="students" className="space-y-6">
        <TabsList className="grid w-full grid-cols-3">
          <TabsTrigger value="students">Students ({users.students.length})</TabsTrigger>
          <TabsTrigger value="teachers">Teachers ({users.teachers.length})</TabsTrigger>
          <TabsTrigger value="admins">Admins ({users.admins.length})</TabsTrigger>
        </TabsList>

        <TabsContent value="students" className="space-y-6">
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {users.students.map((student) => (
              <UserCard key={student.id} user={student} type="students" />
            ))}
          </div>
        </TabsContent>

        <TabsContent value="teachers" className="space-y-6">
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {users.teachers.map((teacher) => (
              <UserCard key={teacher.id} user={teacher} type="teachers" />
            ))}
          </div>
        </TabsContent>

        <TabsContent value="admins" className="space-y-6">
          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
            {users.admins.map((admin) => (
              <UserCard key={admin.id} user={admin} type="admins" />
            ))}
          </div>
        </TabsContent>
      </Tabs>

      {/* Summary Stats */}
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Users className="h-5 w-5" />
            User Statistics
          </CardTitle>
        </CardHeader>
        <CardContent>
          <div className="grid gap-4 md:grid-cols-4">
            <div className="text-center">
              <div className="text-2xl font-bold">
                {users.students.length + users.teachers.length + users.admins.length}
              </div>
              <div className="text-sm text-muted-foreground">Total Users</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold">
                {users.students.filter((u) => u.status === "active").length +
                  users.teachers.filter((u) => u.status === "active").length +
                  users.admins.filter((u) => u.status === "active").length}
              </div>
              <div className="text-sm text-muted-foreground">Active Users</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold">{users.teachers.filter((u) => u.status === "pending").length}</div>
              <div className="text-sm text-muted-foreground">Pending Approvals</div>
            </div>
            <div className="text-center">
              <div className="text-2xl font-bold">{users.students.filter((u) => u.status === "inactive").length}</div>
              <div className="text-sm text-muted-foreground">Inactive Users</div>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  )
}

export default function UsersPage() {
  return (
    <AppShell userRole="admin">
      <Suspense fallback={<div>Loading users...</div>}>
        <UsersContent />
      </Suspense>
    </AppShell>
  )
}
