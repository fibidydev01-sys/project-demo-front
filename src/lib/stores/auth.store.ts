// ============================================================================
// FILE: lib/stores/auth.store.ts - COMPLETE WITH LOGOUT & COOKIE MANAGEMENT
// ============================================================================
import { create } from "zustand";
import { persist } from "zustand/middleware";
import { User } from "@/types";

interface AuthState {
  user: User | null;
  token: string | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  
  setAuth: (user: User, token: string) => void;
  clearAuth: () => void;
  logout: () => void; // ✅ ADDED
  setLoading: (loading: boolean) => void;
  updateUser: (user: Partial<User>) => void;
}

// ✅ Cookie helper functions
function setCookie(name: string, value: string, days: number = 7) {
  if (typeof window === 'undefined') return; // SSR safety
  const expires = new Date();
  expires.setTime(expires.getTime() + days * 24 * 60 * 60 * 1000);
  document.cookie = `${name}=${value};expires=${expires.toUTCString()};path=/;SameSite=Lax`;
}

function deleteCookie(name: string) {
  if (typeof window === 'undefined') return; // SSR safety
  document.cookie = `${name}=;expires=Thu, 01 Jan 1970 00:00:00 UTC;path=/;`;
}

export const useAuthStore = create<AuthState>()(
  persist(
    (set) => ({
      user: null,
      token: null,
      isAuthenticated: false,
      isLoading: false,

      setAuth: (user, token) => {
        // ✅ Save to localStorage and cookies
        if (typeof window !== 'undefined') {
          localStorage.setItem("access_token", token);
          
          // ✅ Set user_role cookie for middleware
          setCookie("user_role", user.role, 7);
          setCookie("access_token", token, 7);
        }
        
        set({ user, token, isAuthenticated: true });
      },

      clearAuth: () => {
        // ✅ Clear localStorage and cookies
        if (typeof window !== 'undefined') {
          localStorage.removeItem("access_token");
          deleteCookie("user_role");
          deleteCookie("access_token");
        }
        
        set({ user: null, token: null, isAuthenticated: false });
      },

      // ✅ LOGOUT - Alias for clearAuth with router navigation
      logout: () => {
        // Clear auth state
        if (typeof window !== 'undefined') {
          localStorage.removeItem("access_token");
          deleteCookie("user_role");
          deleteCookie("access_token");
        }
        
        set({ user: null, token: null, isAuthenticated: false });
        
        // Redirect to login
        if (typeof window !== 'undefined') {
          window.location.href = '/login';
        }
      },

      setLoading: (loading) => set({ isLoading: loading }),

      updateUser: (userData) =>
        set((state) => ({
          user: state.user ? { ...state.user, ...userData } : null,
        })),
    }),
    {
      name: "auth-storage",
      partialize: (state) => ({ 
        user: state.user, 
        token: state.token,
        isAuthenticated: state.isAuthenticated 
      }),
    }
  )
);