// ============================================================================
// FILE: lib/config/constants.ts - FIXED & UPDATED
// ============================================================================
export const APP_NAME = process.env.NEXT_PUBLIC_APP_NAME || "Law Firm Management";
export const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:3000/api/v1";
export const MAX_FILE_SIZE = 10 * 1024 * 1024; // 10MB

// FIXED: Routes sesuai struktur folder (dashboard)
export const ROUTES = {
  HOME: "/",
  LOGIN: "/login",
  REGISTER: "/register",
  
  // Dashboard (root di dalam (dashboard) folder)
  DASHBOARD: "/",
  
  // Klien
  KLIEN: "/klien",
  KLIEN_NEW: "/klien/baru",
  KLIEN_DETAIL: (id: string) => `/klien/${id}`,
  KLIEN_EDIT: (id: string) => `/klien/${id}/edit`,
  
  // Perkara
  PERKARA: "/perkara",
  PERKARA_NEW: "/perkara/baru",
  PERKARA_DETAIL: (id: string) => `/perkara/${id}`,
  PERKARA_EDIT: (id: string) => `/perkara/${id}/edit`,
  
  // Tugas
  TUGAS: "/tugas",
  TUGAS_NEW: "/tugas/baru",
  TUGAS_DETAIL: (id: string) => `/tugas/${id}`,
  TUGAS_EDIT: (id: string) => `/tugas/${id}/edit`,
  
  // Dokumen
  DOKUMEN: "/dokumen",
  DOKUMEN_UPLOAD: "/dokumen/upload",
  DOKUMEN_DETAIL: (id: string) => `/dokumen/${id}`,
  DOKUMEN_EDIT: (id: string) => `/dokumen/${id}/edit`,
  
  // Sidang
  SIDANG: "/sidang",
  SIDANG_NEW: "/sidang/baru",
  SIDANG_DETAIL: (id: string) => `/sidang/${id}`,
  
  // Konflik
  KONFLIK: "/konflik",
  KONFLIK_NEW: "/konflik/baru",
  
  // Tim
  TIM: "/tim",
  TIM_DETAIL: (id: string) => `/tim/${id}`,
  
  // Laporan
  LAPORAN: "/laporan",
  LAPORAN_AKTIVITAS: "/laporan/aktivitas",
  LAPORAN_KINERJA: "/laporan/kinerja",
  
  // Pengaturan
  PENGATURAN: "/pengaturan",
  PENGATURAN_AKUN: "/pengaturan/akun",
  PENGATURAN_NOTIFIKASI: "/pengaturan/notifikasi",
} as const;

export const STATUS_COLORS = {
  aktif: "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-300",
  pending: "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-300",
  selesai: "bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-300",
  arsip: "bg-gray-100 text-gray-800 dark:bg-gray-900 dark:text-gray-300",
  belum_mulai: "bg-slate-100 text-slate-800 dark:bg-slate-900 dark:text-slate-300",
  sedang_berjalan: "bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-300",
} as const;

export const PRIORITY_COLORS = {
  rendah: "bg-gray-100 text-gray-800 dark:bg-gray-900 dark:text-gray-300",
  sedang: "bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-300",
  tinggi: "bg-orange-100 text-orange-800 dark:bg-orange-900 dark:text-orange-300",
  mendesak: "bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-300",
} as const;