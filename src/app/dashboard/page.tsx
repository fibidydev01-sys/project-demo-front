// ============================================================================
// FILE 3: app/dashboard/page.tsx - ✅ ROLE-BASED DASHBOARD CONTENT (FIXED)
// ============================================================================
"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { PageHeader } from "@/components/shared/page-header";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Briefcase, Users, CheckSquare, Calendar, ArrowRight, Clock, FileText } from "lucide-react";
import { perkaraApi } from "@/lib/api/perkara.api";
import { klienApi } from "@/lib/api/klien.api";
import { tugasApi } from "@/lib/api/tugas.api";
import { sidangApi } from "@/lib/api/sidang.api";
import { useAuthStore } from "@/lib/stores/auth.store";
import { UserRole } from "@/types/enums";
import { StatusPerkara, StatusTugas, PerkaraWithKlien, TugasWithRelations } from "@/types";
import { formatDate } from "@/lib/utils/format";

// Loading Spinner Component
function LoadingSpinner() {
  return (
    <div className="flex items-center justify-center min-h-[400px]">
      <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-primary"></div>
    </div>
  );
}

// Stats Card Component
interface StatsCardProps {
  title: string;
  value: number;
  description: string;
  icon: React.ReactNode;
  isLoading?: boolean;
  onClick?: () => void;
}

function StatsCard({ title, value, description, icon, isLoading, onClick }: StatsCardProps) {
  return (
    <Card 
      className={onClick ? "cursor-pointer hover:shadow-lg transition-shadow" : ""}
      onClick={onClick}
    >
      <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
        <CardTitle className="text-sm font-medium">{title}</CardTitle>
        {icon}
      </CardHeader>
      <CardContent>
        {isLoading ? (
          <div className="h-8 w-20 bg-muted animate-pulse rounded"></div>
        ) : (
          <div className="text-2xl font-bold">{value}</div>
        )}
        <p className="text-xs text-muted-foreground">{description}</p>
      </CardContent>
    </Card>
  );
}

export default function DashboardHomePage() {
  const router = useRouter();
  const { user } = useAuthStore();
  const [stats, setStats] = useState({
    totalPerkara: 0,
    totalKlien: 0,
    tugasAktif: 0,
    sidangMingguIni: 0,
  });
  
  // ✅ FIXED: Proper typing instead of any[]
  const [recentPerkara, setRecentPerkara] = useState<PerkaraWithKlien[]>([]);
  const [myTugas, setMyTugas] = useState<TugasWithRelations[]>([]);
  
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // ✅ Determine user type
  const isClient = user?.role === UserRole.KLIEN;
  const isStaff = user?.role === UserRole.STAFF;
  const isParalegal = user?.role === UserRole.PARALEGAL;

  useEffect(() => {
    const fetchStats = async () => {
      try {
        setIsLoading(true);
        setError(null);

        // ✅ CLIENT: Get own profile and filter by klien_id
        if (isClient) {
          const profile = await klienApi.getMyProfile();
          
          const [perkaraRes, tugasRes, sidangRes] = await Promise.allSettled([
            perkaraApi.getAll({ limit: 5, klien_id: profile.id }),
            tugasApi.getMyTugas({ limit: 5, status: StatusTugas.SEDANG_BERJALAN }),
            sidangApi.getAll({ limit: 5 }),
          ]);

          setStats({
            totalPerkara: perkaraRes.status === 'fulfilled' ? perkaraRes.value.meta.total : 0,
            totalKlien: 1,
            tugasAktif: tugasRes.status === 'fulfilled' ? tugasRes.value.meta.total : 0,
            sidangMingguIni: sidangRes.status === 'fulfilled' ? sidangRes.value.meta.total : 0,
          });

          if (perkaraRes.status === 'fulfilled') setRecentPerkara(perkaraRes.value.data.slice(0, 3));
          if (tugasRes.status === 'fulfilled') setMyTugas(tugasRes.value.data.slice(0, 3));
        }
        // ✅ STAFF: Only show klien and dokumen stats
        else if (isStaff) {
          const [klienRes] = await Promise.allSettled([
            klienApi.getAll({ limit: 1 }),
          ]);

          setStats({
            totalPerkara: 0,
            totalKlien: klienRes.status === 'fulfilled' ? klienRes.value.meta.total : 0,
            tugasAktif: 0,
            sidangMingguIni: 0,
          });
        }
        // ✅ OTHERS: Get full stats
        else {
          const [perkaraRes, klienRes, tugasRes, sidangRes] = await Promise.allSettled([
            perkaraApi.getAll({ limit: 5, status: StatusPerkara.AKTIF }),
            klienApi.getAll({ limit: 1 }),
            tugasApi.getMyTugas({ limit: 5, status: StatusTugas.SEDANG_BERJALAN }),
            sidangApi.getAll({ limit: 5 }),
          ]);

          setStats({
            totalPerkara: perkaraRes.status === 'fulfilled' ? perkaraRes.value.meta.total : 0,
            totalKlien: klienRes.status === 'fulfilled' ? klienRes.value.meta.total : 0,
            tugasAktif: tugasRes.status === 'fulfilled' ? tugasRes.value.meta.total : 0,
            sidangMingguIni: sidangRes.status === 'fulfilled' ? sidangRes.value.meta.total : 0,
          });

          if (perkaraRes.status === 'fulfilled') setRecentPerkara(perkaraRes.value.data.slice(0, 3));
          if (tugasRes.status === 'fulfilled') setMyTugas(tugasRes.value.data.slice(0, 3));
        }
      } catch (err) {
        console.error("Failed to fetch dashboard stats:", err);
        setError("Gagal memuat data dashboard. Silakan refresh halaman.");
      } finally {
        setIsLoading(false);
      }
    };

    fetchStats();
  }, [isClient, isStaff]);

  if (isLoading) {
    return <LoadingSpinner />;
  }

  // ✅ ROLE-BASED GREETING
  const getGreeting = () => {
    if (isClient) return `Selamat datang kembali, ${user?.nama_lengkap || "Klien"}`;
    if (isStaff) return "Dashboard Staff";
    if (isParalegal) return "Dashboard Paralegal";
    return "Dashboard";
  };

  const getDescription = () => {
    if (isClient) return "Pantau perkara dan jadwal sidang Anda";
    if (isStaff) return "Kelola klien dan dokumen firma hukum";
    return "Ringkasan aktivitas firma hukum";
  };

  return (
    <div>
      <PageHeader
        title={getGreeting()}
        description={getDescription()}
      />

      {/* Error Message */}
      {error && (
        <div className="bg-destructive/15 text-destructive px-4 py-3 rounded-lg mb-6">
          <p className="text-sm font-medium">{error}</p>
        </div>
      )}

      {/* ✅ ROLE-BASED STATS GRID */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4 mb-6">
        {/* Show for: Client, Admin, Advokat, Paralegal */}
        {!isStaff && (
          <StatsCard
            title={isClient ? "Perkara Saya" : "Total Perkara"}
            value={stats.totalPerkara}
            description="Perkara aktif"
            icon={<Briefcase className="h-4 w-4 text-muted-foreground" />}
            onClick={() => router.push("/perkara")}
          />
        )}

        {/* Show for: Admin, Staff */}
        {!isClient && !isParalegal && (
          <StatsCard
            title="Total Klien"
            value={stats.totalKlien}
            description="Klien terdaftar"
            icon={<Users className="h-4 w-4 text-muted-foreground" />}
            onClick={() => router.push("/klien")}
          />
        )}

        {/* Show for: Admin, Advokat, Paralegal */}
        {!isStaff && (
          <StatsCard
            title="Tugas Aktif"
            value={stats.tugasAktif}
            description="Tugas menunggu"
            icon={<CheckSquare className="h-4 w-4 text-muted-foreground" />}
            onClick={() => router.push("/tugas")}
          />
        )}

        {/* Show for: All */}
        {!isStaff && (
          <StatsCard
            title="Sidang Bulan Ini"
            value={stats.sidangMingguIni}
            description="Jadwal sidang"
            icon={<Calendar className="h-4 w-4 text-muted-foreground" />}
            onClick={() => router.push("/sidang")}
          />
        )}

        {/* Staff-specific stats */}
        {isStaff && (
          <>
            <StatsCard
              title="Total Klien"
              value={stats.totalKlien}
              description="Klien terdaftar"
              icon={<Users className="h-4 w-4 text-muted-foreground" />}
              onClick={() => router.push("/klien")}
            />
            <StatsCard
              title="Dokumen"
              value={0}
              description="Dokumen tersimpan"
              icon={<FileText className="h-4 w-4 text-muted-foreground" />}
              onClick={() => router.push("/dokumen")}
            />
          </>
        )}
      </div>

      {/* ✅ CONDITIONAL CONTENT BASED ON ROLE */}
      {!isStaff && (
        <div className="grid gap-4 md:grid-cols-2">
          {/* Recent Perkara - Hide for Staff */}
          <Card>
            <CardHeader>
              <div className="flex items-center justify-between">
                <CardTitle>{isClient ? "Perkara Saya" : "Perkara Terbaru"}</CardTitle>
                <Button 
                  variant="ghost" 
                  size="sm"
                  onClick={() => router.push("/perkara")}
                >
                  Lihat Semua
                  <ArrowRight className="ml-1 h-4 w-4" />
                </Button>
              </div>
            </CardHeader>
            <CardContent>
              {recentPerkara.length > 0 ? (
                <div className="space-y-3">
                  {recentPerkara.map((perkara) => (
                    <div
                      key={perkara.id}
                      className="p-3 border rounded-lg cursor-pointer hover:bg-accent transition-colors"
                      onClick={() => router.push(`/perkara/${perkara.id}`)}
                    >
                      <p className="font-medium text-sm">{perkara.nomor_perkara}</p>
                      <p className="text-sm text-muted-foreground line-clamp-1 mt-1">
                        {perkara.judul}
                      </p>
                      <div className="flex items-center gap-2 mt-2">
                        <Badge variant="secondary" className="text-xs capitalize">
                          {perkara.jenis_perkara.replace(/_/g, " ")}
                        </Badge>
                        <Badge variant="outline" className="text-xs capitalize">
                          {perkara.status}
                        </Badge>
                      </div>
                    </div>
                  ))}
                </div>
              ) : (
                <div className="text-center py-8">
                  <Briefcase className="h-12 w-12 text-muted-foreground mx-auto mb-3" />
                  <p className="text-sm text-muted-foreground">
                    {isClient ? "Belum ada perkara" : "Belum ada perkara aktif"}
                  </p>
                </div>
              )}
            </CardContent>
          </Card>

          {/* My Tasks - Hide for Staff */}
          {!isParalegal && (
            <Card>
              <CardHeader>
                <div className="flex items-center justify-between">
                  <CardTitle>Tugas Saya</CardTitle>
                  <Button 
                    variant="ghost" 
                    size="sm"
                    onClick={() => router.push("/tugas")}
                  >
                    Lihat Semua
                    <ArrowRight className="ml-1 h-4 w-4" />
                  </Button>
                </div>
              </CardHeader>
              <CardContent>
                {myTugas.length > 0 ? (
                  <div className="space-y-3">
                    {myTugas.map((tugas) => (
                      <div
                        key={tugas.id}
                        className="p-3 border rounded-lg cursor-pointer hover:bg-accent transition-colors"
                        onClick={() => router.push(`/tugas/${tugas.id}`)}
                      >
                        <p className="font-medium text-sm">{tugas.judul}</p>
                        <p className="text-xs text-muted-foreground mt-1">
                          {tugas.perkara?.nomor_perkara || "-"}
                        </p>
                        <div className="flex items-center justify-between mt-2">
                          <div className="flex gap-2">
                            <Badge variant="secondary" className="text-xs capitalize">
                              {tugas.status.replace(/_/g, " ")}
                            </Badge>
                            <Badge 
                              variant={
                                tugas.prioritas === "mendesak" 
                                  ? "destructive" 
                                  : tugas.prioritas === "tinggi"
                                  ? "default"
                                  : "outline"
                              }
                              className="text-xs capitalize"
                            >
                              {tugas.prioritas}
                            </Badge>
                          </div>
                          {tugas.tenggat_waktu && (
                            <div className="flex items-center gap-1 text-xs text-muted-foreground">
                              <Clock className="h-3 w-3" />
                              <span>{formatDate(tugas.tenggat_waktu)}</span>
                            </div>
                          )}
                        </div>
                      </div>
                    ))}
                  </div>
                ) : (
                  <div className="text-center py-8">
                    <CheckSquare className="h-12 w-12 text-muted-foreground mx-auto mb-3" />
                    <p className="text-sm text-muted-foreground">
                      Belum ada tugas aktif
                    </p>
                  </div>
                )}
              </CardContent>
            </Card>
          )}
        </div>
      )}

      {/* ✅ STAFF-SPECIFIC QUICK ACTIONS */}
      {isStaff && (
        <Card>
          <CardHeader>
            <CardTitle>Aksi Cepat</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="grid grid-cols-2 md:grid-cols-3 gap-3">
              <Button 
                variant="outline" 
                className="h-24 flex-col"
                onClick={() => router.push("/klien")}
              >
                <Users className="h-8 w-8 mb-2" />
                <span>Kelola Klien</span>
              </Button>
              <Button 
                variant="outline" 
                className="h-24 flex-col"
                onClick={() => router.push("/dokumen")}
              >
                <FileText className="h-8 w-8 mb-2" />
                <span>Dokumen</span>
              </Button>
              <Button 
                variant="outline" 
                className="h-24 flex-col"
                onClick={() => router.push("/laporan")}
              >
                <FileText className="h-8 w-8 mb-2" />
                <span>Laporan</span>
              </Button>
            </div>
          </CardContent>
        </Card>
      )}

      {/* ✅ CLIENT-SPECIFIC QUICK ACTIONS */}
      {isClient && (
        <Card className="mt-6">
          <CardHeader>
            <CardTitle>Aksi Cepat</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
              <Button 
                variant="outline" 
                className="h-20 flex-col"
                onClick={() => router.push("/klien/profile")}
              >
                <Users className="h-6 w-6 mb-2" />
                <span className="text-sm">Profil Saya</span>
              </Button>
              <Button 
                variant="outline" 
                className="h-20 flex-col"
                onClick={() => router.push("/perkara")}
              >
                <Briefcase className="h-6 w-6 mb-2" />
                <span className="text-sm">Perkara</span>
              </Button>
              <Button 
                variant="outline" 
                className="h-20 flex-col"
                onClick={() => router.push("/dokumen")}
              >
                <FileText className="h-6 w-6 mb-2" />
                <span className="text-sm">Dokumen</span>
              </Button>
              <Button 
                variant="outline" 
                className="h-20 flex-col"
                onClick={() => router.push("/sidang")}
              >
                <Calendar className="h-6 w-6 mb-2" />
                <span className="text-sm">Sidang</span>
              </Button>
            </div>
          </CardContent>
        </Card>
      )}
    </div>
  );
}