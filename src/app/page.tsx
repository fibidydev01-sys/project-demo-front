// ============================================================================
// FILE 3: app/page.tsx - LANDING PAGE (PUBLIC)
// ============================================================================
"use client";

import Link from "next/link";
import { Button } from "@/components/ui/button";
import { Scale, ArrowRight, Shield, FileText, Users, Calendar } from "lucide-react";
import { APP_NAME } from "@/lib/config/constants";

export default function HomePage() {
  // ✅ No redirect logic here - middleware handles it
  // This page is PUBLIC for non-authenticated users
  
  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 to-slate-100 dark:from-slate-900 dark:to-slate-800">
      {/* Hero Section */}
      <div className="container mx-auto px-4 py-16">
        <div className="text-center space-y-6 max-w-4xl mx-auto">
          <div className="flex justify-center mb-8">
            <Scale className="h-24 w-24 text-primary" />
          </div>
          <h1 className="text-5xl md:text-6xl font-bold tracking-tight text-slate-900 dark:text-slate-50">
            {APP_NAME}
          </h1>
          <p className="text-xl md:text-2xl text-slate-600 dark:text-slate-400">
            Sistem manajemen firma hukum yang profesional dan terintegrasi
          </p>
          <p className="text-lg text-slate-500 dark:text-slate-500 max-w-2xl mx-auto">
            Kelola klien, perkara, dokumen, jadwal sidang, dan tim Anda dalam satu platform terpadu
          </p>
          <div className="flex flex-col sm:flex-row gap-4 justify-center pt-8">
            <Button asChild size="lg" className="text-lg px-8">
              <Link href="/login">
                Masuk
                <ArrowRight className="ml-2 h-5 w-5" />
              </Link>
            </Button>
            <Button asChild variant="outline" size="lg" className="text-lg px-8">
              <Link href="/register">Daftar Sekarang</Link>
            </Button>
          </div>
        </div>

        {/* Features */}
        <div className="grid md:grid-cols-2 lg:grid-cols-4 gap-8 mt-24">
          <div className="text-center space-y-3">
            <div className="inline-flex items-center justify-center w-16 h-16 rounded-lg bg-primary/10 text-primary">
              <Users className="h-8 w-8" />
            </div>
            <h3 className="font-semibold text-lg">Manajemen Klien</h3>
            <p className="text-sm text-muted-foreground">
              Kelola data klien dengan mudah dan terorganisir
            </p>
          </div>

          <div className="text-center space-y-3">
            <div className="inline-flex items-center justify-center w-16 h-16 rounded-lg bg-primary/10 text-primary">
              <FileText className="h-8 w-8" />
            </div>
            <h3 className="font-semibold text-lg">Dokumen Digital</h3>
            <p className="text-sm text-muted-foreground">
              Upload dan akses dokumen hukum kapan saja
            </p>
          </div>

          <div className="text-center space-y-3">
            <div className="inline-flex items-center justify-center w-16 h-16 rounded-lg bg-primary/10 text-primary">
              <Calendar className="h-8 w-8" />
            </div>
            <h3 className="font-semibold text-lg">Jadwal Sidang</h3>
            <p className="text-sm text-muted-foreground">
              Pantau jadwal persidangan secara real-time
            </p>
          </div>

          <div className="text-center space-y-3">
            <div className="inline-flex items-center justify-center w-16 h-16 rounded-lg bg-primary/10 text-primary">
              <Shield className="h-8 w-8" />
            </div>
            <h3 className="font-semibold text-lg">Aman & Terpercaya</h3>
            <p className="text-sm text-muted-foreground">
              Data Anda dilindungi dengan enkripsi tingkat enterprise
            </p>
          </div>
        </div>
      </div>

      {/* Footer */}
      <div className="border-t mt-24">
        <div className="container mx-auto px-4 py-8">
          <p className="text-center text-sm text-muted-foreground">
            © 2025 {APP_NAME}. All rights reserved.
          </p>
        </div>
      </div>
    </div>
  );
}