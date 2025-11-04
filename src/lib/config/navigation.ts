// ============================================================================
// FILE: lib/config/navigation.ts
// ============================================================================
import {
  LayoutDashboard,
  Users,
  Briefcase,
  CheckSquare,
  FileText,
  Calendar,
  AlertTriangle,
  UserCog,
  BarChart3,
  Settings,
} from "lucide-react";

export const navigationItems = [
  {
    title: "Dashboard",
    href: "/dashboard",
    icon: LayoutDashboard,
  },
  {
    title: "Klien",
    href: "/klien",
    icon: Users,
  },
  {
    title: "Perkara",
    href: "/perkara",
    icon: Briefcase,
  },
  {
    title: "Tugas",
    href: "/tugas",
    icon: CheckSquare,
  },
  {
    title: "Dokumen",
    href: "/dokumen",
    icon: FileText,
  },
  {
    title: "Sidang",
    href: "/sidang",
    icon: Calendar,
  },
  {
    title: "Konflik",
    href: "/konflik",
    icon: AlertTriangle,
  },
  {
    title: "Tim",
    href: "/tim",
    icon: UserCog,
  },
  {
    title: "Laporan",
    href: "/laporan",
    icon: BarChart3,
  },
  {
    title: "Pengaturan",
    href: "/pengaturan",
    icon: Settings,
  },
] as const;