// ============================================================================
// FILE: lib/hooks/use-auth.ts - REFACTORED WITH ERROR HANDLER
// ============================================================================
"use client";

import { useCallback } from "react";
import { toast } from "sonner";
import { useAuthStore } from "@/lib/stores/auth.store";
import { authApi } from "@/lib/api/auth.api";
import { LoginDto, RegisterDto } from "@/types";
import { UserRole } from "@/types/enums";
import { handleApiError, getErrorMessage } from "@/lib/utils/error-handler";

const ROLE_REDIRECT_MAP: Record<UserRole, string> = {
  [UserRole.ADMIN]: "/",
  [UserRole.ADVOKAT]: "/",
  [UserRole.PARALEGAL]: "/",
  [UserRole.STAFF]: "/",
  [UserRole.KLIEN]: "/",
};

export function useAuth() {
  const { user, token, isAuthenticated, setAuth, clearAuth, setLoading } = useAuthStore();

  /**
   * Login user
   */
  const login = useCallback(async (data: LoginDto) => {
    try {
      setLoading(true);
      
      const response = await authApi.login(data);

      if (!response?.access_token) {
        throw new Error('Invalid response: missing access_token');
      }
      
      // Set auth cookies via API route
      const cookieResponse = await fetch('/api/auth/set-cookie', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ 
          token: response.access_token,
          role: response.user.role
        }),
      });

      const cookieResult = await cookieResponse.json();

      if (!cookieResponse.ok) {
        throw new Error(cookieResult.message || 'Failed to set cookies');
      }

      // Update store
      setAuth(response.user, response.access_token);
      
      // Success notification
      toast.success(`Selamat datang, ${response.user.nama_lengkap || response.user.email}!`);
      
      // Redirect based on role
      const redirectPath = ROLE_REDIRECT_MAP[response.user.role] || "/";
      window.location.href = redirectPath;
      
    } catch (error) {
      handleApiError(error, "Login gagal");
      throw error;
    } finally {
      setLoading(false);
    }
  }, [setAuth, setLoading]);

  /**
   * Register new user
   */
  const register = useCallback(async (data: RegisterDto) => {
    try {
      setLoading(true);
      
      const response = await authApi.register(data);
      
      if (!response?.access_token) {
        throw new Error('Invalid response: missing access_token');
      }
      
      // Set auth cookies via API route
      const cookieResponse = await fetch('/api/auth/set-cookie', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ 
          token: response.access_token,
          role: response.user.role
        }),
      });

      const cookieResult = await cookieResponse.json();
      
      if (!cookieResponse.ok) {
        throw new Error(cookieResult.message || 'Failed to set cookies');
      }

      // Update store
      setAuth(response.user, response.access_token);
      
      // Success notification
      toast.success(`Registrasi berhasil! Selamat datang, ${response.user.nama_lengkap}!`);
      
      // Redirect based on role
      const redirectPath = ROLE_REDIRECT_MAP[response.user.role] || "/";
      window.location.href = redirectPath;

    } catch (error) {
      handleApiError(error, "Registrasi gagal");
      throw error;
    } finally {
      setLoading(false);
    }
  }, [setAuth, setLoading]);

  /**
   * Logout user
   */
  const logout = useCallback(async () => {
    try {
      // Call logout API (silent fail)
      await authApi.logout().catch(() => {
        // Ignore logout API errors
      });
    } finally {
      // Clear auth state
      clearAuth();
      
      // Clear cookies manually as backup
      if (typeof document !== 'undefined') {
        document.cookie = "access_token=; path=/; expires=Thu, 01 Jan 1970 00:00:00 UTC";
        document.cookie = "user_role=; path=/; expires=Thu, 01 Jan 1970 00:00:00 UTC";
      }
      
      // Success notification
      toast.success("Logout berhasil");
      
      // Redirect to login
      window.location.href = "/login";
    }
  }, [clearAuth]);

  /**
   * Refresh current user data
   */
  const refreshUser = useCallback(async () => {
    try {
      setLoading(true);
      const currentUser = await authApi.getCurrentUser();
      
      // Update user in store (keep existing token)
      if (token) {
        setAuth(currentUser, token);
      }
      
      return currentUser;
    } catch (error) {
      const message = getErrorMessage(error);
      handleApiError(error, "Gagal memuat data user");
      throw new Error(message);
    } finally {
      setLoading(false);
    }
  }, [token, setAuth, setLoading]);

  /**
   * Check if user has specific role
   */
  const hasRole = useCallback((role: UserRole): boolean => {
    return user?.role === role;
  }, [user]);

  /**
   * Check if user has any of the specified roles
   */
  const hasAnyRole = useCallback((roles: UserRole[]): boolean => {
    return roles.some(role => user?.role === role);
  }, [user]);

  return {
    // State
    user,
    token,
    isAuthenticated,
    
    // Actions
    login,
    register,
    logout,
    refreshUser,
    
    // Helpers
    hasRole,
    hasAnyRole,
  };
}