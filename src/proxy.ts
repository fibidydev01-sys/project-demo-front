// ============================================================================
// FILE: middleware.ts - Production Ready
// ============================================================================
import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";

const ROLE_ROUTES: Record<string, string[]> = {
  'admin': [
    "/dashboard", 
    "/klien", 
    "/perkara", 
    "/tugas", 
    "/dokumen", 
    "/sidang", 
    "/konflik", 
    "/tim", 
    "/laporan", 
    "/pengaturan"
  ],
  'advokat': [
    "/dashboard", 
    "/klien", 
    "/perkara", 
    "/tugas", 
    "/dokumen", 
    "/sidang", 
    "/tim"
  ],
  'paralegal': [
    "/dashboard", 
    "/perkara", 
    "/tugas", 
    "/dokumen", 
    "/sidang"
  ],
  'staff': [
    "/dashboard", 
    "/klien", 
    "/dokumen", 
    "/laporan"
  ],
  'klien': [
    "/dashboard", 
    "/perkara", 
    "/dokumen", 
    "/sidang", 
    "/klien/profile",
    "/klien/profile/edit"
  ],
};

function canAccessRoute(userRole: string, pathname: string): boolean {
  const alwaysAllowed = ['/403', '/404', '/500', '/_not-found', '/login', '/register'];
  if (alwaysAllowed.includes(pathname)) {
    return true;
  }
  
  const allowedRoutes = ROLE_ROUTES[userRole];
  
  if (!allowedRoutes) {
    return false;
  }
  
  return allowedRoutes.some(
    (route) => pathname === route || pathname.startsWith(`${route}/`)
  );
}

export function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl;
  const token = request.cookies.get("access_token")?.value;
  const userRole = request.cookies.get("user_role")?.value;
  
  const skipPaths = [
    '/api',
    '/_next',
    '/favicon',
  ];
  
  if (
    skipPaths.some(path => pathname.startsWith(path)) ||
    pathname.match(/\.(ico|png|jpg|jpeg|svg|css|js)$/)
  ) {
    return NextResponse.next();
  }
  
  const errorPages = ['/403', '/404', '/500', '/_not-found'];
  if (errorPages.includes(pathname)) {
    return NextResponse.next();
  }
  
  const authRoutes = ["/login", "/register"];
  const isAuthRoute = authRoutes.some(route => pathname.startsWith(route));
  
  if (pathname === "/") {
    if (token) {
      const url = request.nextUrl.clone();
      url.pathname = "/dashboard";
      return NextResponse.redirect(url);
    }
    
    return NextResponse.next();
  }
  
  if (!token && !isAuthRoute) {
    const url = request.nextUrl.clone();
    url.pathname = "/login";
    url.searchParams.set("from", pathname);
    return NextResponse.redirect(url);
  }
  
  if (token && isAuthRoute) {
    const url = request.nextUrl.clone();
    url.pathname = "/dashboard";
    return NextResponse.redirect(url);
  }
  
  if (token && !userRole && !isAuthRoute) {
    const response = NextResponse.redirect(new URL("/login", request.url));
    response.cookies.delete("access_token");
    response.cookies.delete("user_role");
    return response;
  }
  
  if (token && userRole) {
    const hasAccess = canAccessRoute(userRole, pathname);
    
    if (!hasAccess) {
      const url = request.nextUrl.clone();
      url.pathname = "/403";
      return NextResponse.redirect(url);
    }
  }
  
  return NextResponse.next();
}

export const config = {
  matcher: [
    "/((?!api|_next/static|_next/image|favicon.ico|.*\\..*|public).*)",
  ],
};