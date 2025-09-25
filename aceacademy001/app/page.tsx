import { redirect } from "next/navigation"

export default function HomePage() {
  // Redirect to student dashboard by default
  redirect("/student")
}
