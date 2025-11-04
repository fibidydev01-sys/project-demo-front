// ============================================================================
// FILE 1: components/providers/auth-provider.tsx - FIXED
// ============================================================================
"use client";

import { useEffect } from "react";
import { usePathname, useRouter } from "next/navigation";
import { useAuthStore } from "@/lib/stores/auth.store";
import { LoadingSpinner } from "@/components/shared/loading-spinner";

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const { isLoading, setLoading } = useAuthStore();

  useEffect(() => {
    const publicRoutes = ["/", "/login", "/register"];
    const isPublicRoute = publicRoutes.includes(pathname);

    const checkAuth = () => {
      const token = localStorage.getItem("access_token");
      
      if (!token && !isPublicRoute) {
        router.push("/login");
        return;
      }

      // ✅ FIXED: Redirect to /dashboard instead of /
      if (token && (pathname === "/login" || pathname === "/register")) {
        router.push("/dashboard");
        return;
      }

      setLoading(false);
    };

    checkAuth();
  }, [pathname, router, setLoading]);

  if (isLoading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <LoadingSpinner />
      </div>
    );
  }

  return <>{children}</>;
}