// ============================================================================
// FILE: lib/config/rbac.ts
// ============================================================================

import { UserRole } from "@/types/enums";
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

// Navigation item type
export interface NavItem {
  title: string;
  href: string;
  icon: React.ComponentType<{ className?: string }>;
  badge?: string;
}

// Role-based navigation configuration
export const ROLE_NAVIGATION: Record<UserRole, NavItem[]> = {
  [UserRole.ADMIN]: [
    { title: "Dashboard", href: "/", icon: LayoutDashboard },
    { title: "Klien", href: "/klien", icon: Users },
    { title: "Perkara", href: "/perkara", icon: Briefcase },
    { title: "Tugas", href: "/tugas", icon: CheckSquare },
    { title: "Dokumen", href: "/dokumen", icon: FileText },
    { title: "Sidang", href: "/sidang", icon: Calendar },
    { title: "Konflik", href: "/konflik", icon: AlertTriangle },
    { title: "Tim", href: "/tim", icon: UserCog },
    { title: "Laporan", href: "/laporan", icon: BarChart3 },
    { title: "Pengaturan", href: "/pengaturan", icon: Settings },
  ],

  [UserRole.ADVOKAT]: [
    { title: "Dashboard", href: "/", icon: LayoutDashboard },
    { title: "Klien", href: "/klien", icon: Users },
    { title: "Perkara", href: "/perkara", icon: Briefcase },
    { title: "Tugas", href: "/tugas", icon: CheckSquare, badge: "my" },
    { title: "Dokumen", href: "/dokumen", icon: FileText },
    { title: "Sidang", href: "/sidang", icon: Calendar },
    { title: "Tim", href: "/tim", icon: UserCog },
  ],

  [UserRole.PARALEGAL]: [
    { title: "Dashboard", href: "/", icon: LayoutDashboard },
    { title: "Perkara", href: "/perkara", icon: Briefcase },
    { title: "Tugas", href: "/tugas", icon: CheckSquare, badge: "my" },
    { title: "Dokumen", href: "/dokumen", icon: FileText },
    { title: "Sidang", href: "/sidang", icon: Calendar },
  ],

  [UserRole.STAFF]: [
    { title: "Dashboard", href: "/", icon: LayoutDashboard },
    { title: "Klien", href: "/klien", icon: Users },
    { title: "Dokumen", href: "/dokumen", icon: FileText },
    { title: "Laporan", href: "/laporan", icon: BarChart3 },
  ],

  [UserRole.KLIEN]: [
    { title: "Dashboard", href: "/", icon: LayoutDashboard },
    { title: "Perkara Saya", href: "/perkara", icon: Briefcase },
    { title: "Dokumen Saya", href: "/dokumen", icon: FileText },
    { title: "Jadwal Sidang", href: "/sidang", icon: Calendar },
  ],
};

// Permission matrix
type PermissionAction = "create" | "read" | "update" | "delete";
type ResourceType = "perkara" | "klien" | "tugas" | "dokumen" | "sidang" | "konflik" | "tim" | "laporan" | "pengaturan";

const PERMISSIONS: Record<UserRole, Partial<Record<ResourceType, PermissionAction[]>>> = {
  [UserRole.ADMIN]: {
    perkara: ["create", "read", "update", "delete"],
    klien: ["create", "read", "update", "delete"],
    tugas: ["create", "read", "update", "delete"],
    dokumen: ["create", "read", "update", "delete"],
    sidang: ["create", "read", "update", "delete"],
    konflik: ["create", "read", "update", "delete"],
    tim: ["create", "read", "update", "delete"],
    laporan: ["read"],
    pengaturan: ["read", "update"],
  },
  [UserRole.ADVOKAT]: {
    perkara: ["create", "read", "update"],
    klien: ["read"],
    tugas: ["read", "update"],
    dokumen: ["create", "read"],
    sidang: ["create", "read", "update"],
    tim: ["read"],
  },
  [UserRole.PARALEGAL]: {
    perkara: ["read"],
    tugas: ["read", "update"],
    dokumen: ["create", "read"],
    sidang: ["read"],
  },
  [UserRole.STAFF]: {
    klien: ["read"],
    dokumen: ["read"],
    laporan: ["read"],
  },
  [UserRole.KLIEN]: {
    perkara: ["read"],
    dokumen: ["read"],
    sidang: ["read"],
  },
};

// Permission checker
export const hasPermission = (
  userRole: UserRole,
  resource: ResourceType,
  action: PermissionAction
): boolean => {
  return PERMISSIONS[userRole]?.[resource]?.includes(action) || false;
};

// Route access checker with special client handling
export const canAccessRoute = (userRole: UserRole, pathname: string): boolean => {
  // Whitelist: Error pages, auth routes, and special Next.js routes
  const alwaysAllowedPaths = [
    '/403',
    '/404',
    '/500',
    '/_not-found',
    '/login',
    '/register',
  ];
  
  // Check if path is in whitelist
  if (alwaysAllowedPaths.includes(pathname)) {
    return true;
  }
  
  // Special case: Client accessing Klien routes
  if (userRole === UserRole.KLIEN && pathname.startsWith('/klien')) {
    // Client can ONLY access /klien/profile (not /klien or /klien/:id)
    return pathname === '/klien/profile';
  }
  
  // Get allowed routes for user role
  const allowedRoutes = ROLE_NAVIGATION[userRole]?.map((item) => item.href) || [];
  
  // Check if user can access this route
  return allowedRoutes.some(
    (route) => pathname === route || pathname.startsWith(`${route}/`)
  );
};

// Get navigation for role
export const getNavigationForRole = (userRole: UserRole): NavItem[] => {
  return ROLE_NAVIGATION[userRole] || [];
};