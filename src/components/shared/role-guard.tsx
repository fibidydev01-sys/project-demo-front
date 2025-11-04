// ============================================================================
// FILE: components/shared/role-guard.tsx - Permission Guard Component (FIXED)
// ============================================================================
"use client";

import { useAuthStore } from "@/lib/stores/auth.store";
import { hasPermission } from "@/lib/config/rbac";
import { UserRole } from "@/types/enums";
import { ReactNode } from "react";

interface RoleGuardProps {
  children: ReactNode;
  resource: string;
  action: string;
  fallback?: ReactNode;
}

export function RoleGuard({ 
  children, 
  resource, 
  action, 
  fallback = null 
}: RoleGuardProps) {
  const { user } = useAuthStore();

  if (!user) return <>{fallback}</>;

  // ✅ FIXED: Proper type casting instead of any
  const allowed = hasPermission(
    user.role as UserRole, 
    resource as Parameters<typeof hasPermission>[1], 
    action as Parameters<typeof hasPermission>[2]
  );

  return allowed ? <>{children}</> : <>{fallback}</>;
}