# Firma Hukum - Module Collector Scripts

## 📋 Daftar Isi
- [Overview](#overview)
- [Struktur File](#struktur-file)
- [Cara Penggunaan](#cara-penggunaan)
- [Deskripsi Module](#deskripsi-module)
- [Output Files](#output-files)
- [Tips & Troubleshooting](#tips--troubleshooting)

---

## 🎯 Overview

Kumpulan script bash modular untuk mengumpulkan source code berdasarkan module dari aplikasi Firma Hukum. Setiap module dapat dijalankan secara independen atau bersamaan melalui master script.

### ✨ Fitur Utama
- **Modular**: Setiap module memiliki script terpisah
- **Fleksibel**: Jalankan satu module atau semua sekaligus
- **Terorganisir**: Output terpisah per module
- **Skip Tests**: Otomatis skip file test/spec
- **Statistics**: Tampilkan jumlah file dan baris code

---

## 📁 Struktur File

```
scripts/
├── collect-master.sh                    # Master script (run all atau select)
├── collect-module-01-konflik.sh         # Module 01: Konflik
├── collect-module-02-perkara.sh         # Module 02: Perkara
├── collect-module-03-klien.sh           # Module 03: Klien
├── collect-module-04-dokumen.sh         # Module 04: Dokumen
├── collect-module-05-tugas.sh           # Module 05: Tugas
├── collect-module-06-sidang.sh          # Module 06: Sidang
├── collect-module-07-tim.sh             # Module 07: Tim
├── collect-module-08-laporan.sh         # Module 08: Laporan
├── collect-module-09-auth.sh            # Module 09: Auth
├── collect-module-10-dashboard.sh       # Module 10: Dashboard
├── collect-module-11-core.sh            # Module 11: Core Infrastructure
└── README-MODULE-COLLECTOR.md           # Dokumentasi ini

collections/modules/                      # Output directory
├── module-01-konflik.txt
├── module-02-perkara.txt
├── module-03-klien.txt
├── module-04-dokumen.txt
├── module-05-tugas.txt
├── module-06-sidang.txt
├── module-07-tim.txt
├── module-08-laporan.txt
├── module-09-auth.txt
├── module-10-dashboard.txt
└── module-11-core-infrastructure.txt
```

---

## 🚀 Cara Penggunaan

### 1. Setup Awal

```bash
# Pastikan berada di directory project
cd d:/PROJECT/FIRMA-HUKUM/client

# Buat folder untuk scripts (jika belum ada)
mkdir -p scripts

# Copy semua script ke folder scripts/
# Pastikan PROJECT_ROOT di setiap script sudah benar

# Berikan permission execute
chmod +x scripts/*.sh
```

### 2. Menggunakan Master Script (Recommended)

```bash
# Jalankan master script
bash scripts/collect-master.sh
```

**Menu yang akan muncul:**
```
╔═══════════════ FEATURE MODULES ══════════════════╗
 1. Konflik Module (Conflict of Interest)
 2. Perkara Module (Case Management)
 3. Klien Module (Client Management)
 4. Dokumen Module (Document Management)
 5. Tugas Module (Task Management)
 6. Sidang Module (Court Hearing)
 7. Tim Module (Team Management)
 8. Laporan Module (Reports & Analytics)
 9. Auth Module (Authentication)
10. Dashboard Module (Main Dashboard)
11. Core Infrastructure (Config, Utils, Shared)
╠═══════════════ QUICK OPTIONS ════════════════════╣
12. Collect ALL Modules (Sequential)
13. Custom Selection (Multiple Modules)
╠══════════════════════════════════════════════════╣
 0. Exit
╚══════════════════════════════════════════════════╝
```

### 3. Menjalankan Module Individual

```bash
# Contoh: Hanya collect module Perkara
bash scripts/collect-module-02-perkara.sh

# Contoh: Hanya collect module Auth
bash scripts/collect-module-09-auth.sh
```

### 4. Custom Selection

```bash
# Pilih option 13 di master script, lalu input:
1,2,5,11

# Akan collect module: Konflik, Perkara, Tugas, dan Core
```

---

## 📦 Deskripsi Module

### Module 01: Konflik (Conflict of Interest)
**File yang di-collect:**
- `app/(dashboard)/konflik/` - All pages
- `types/entities/konflik.ts` - Entity definition
- `types/dto/konflik.dto.ts` - DTO types
- `lib/api/konflik.api.ts` - API calls
- `lib/hooks/use-konflik.ts` - Custom hooks
- `lib/stores/konflik.store.ts` - Zustand store
- `lib/schemas/konflik.schema.ts` - Zod validation
- `components/forms/konflik-form.tsx` - Form component
- `components/tables/konflik-table.tsx` - Table component

### Module 02: Perkara (Case Management)
**File yang di-collect:**
- Semua file standard module (seperti Konflik)
- `components/cards/perkara-card.tsx` - Card component
- **Additional:**
  - `components/forms/catatan-form.tsx` - Case notes
  - `lib/api/catatan.api.ts`
  - `types/entities/catatan.ts`
  - `types/dto/catatan.dto.ts`
  - `lib/schemas/catatan.schema.ts`
  - `components/forms/tim-perkara-form.tsx` - Team assignment
  - `types/entities/tim-perkara.ts`
  - `types/dto/tim-perkara.dto.ts`

### Module 03: Klien (Client Management)
**File yang di-collect:**
- Semua file standard module
- `components/cards/klien-card.tsx` - Card component
- Profile pages: `app/(dashboard)/klien/profile/`

### Module 04: Dokumen (Document Management)
**File yang di-collect:**
- Semua file standard module
- **Additional:**
  - `components/forms/dokumen-upload-form.tsx` - Upload form
  - `components/forms/dokumen-edit-form.tsx` - Edit form
  - `components/shared/dokumen-preview.tsx` - Preview component
  - `components/shared/file-icon.tsx` - File icon helper

### Module 05: Tugas (Task Management)
**File yang di-collect:**
- Semua file standard module
- `components/cards/tugas-card.tsx` - Card component
- **Additional:**
  - `components/modals/assign-task-dialog.tsx` - Task assignment
  - `components/widgets/task-list.tsx` - Task widget

### Module 06: Sidang (Court Hearing)
**File yang di-collect:**
- Semua file standard module
- **Additional:**
  - `components/cards/upcoming-sidang-card.tsx` - Upcoming hearings

### Module 07: Tim (Team Management)
**File yang di-collect:**
- `app/(dashboard)/tim/` - All pages
- `types/entities/user.ts` - User entity
- `types/dto/users.dto.ts` - User DTOs
- `types/entities/tim-perkara.ts` - Team entity
- `types/dto/tim-perkara.dto.ts` - Team DTOs
- `lib/api/tim.api.ts` - API calls
- `components/forms/tim-perkara-form.tsx` - Team form
- **Additional:**
  - `components/tim/` - All team components
  - `components/modals/add-team-member-dialog.tsx`
  - `components/modals/edit-user-dialog.tsx`
  - `components/shared/user-avatar.tsx`

### Module 08: Laporan (Reports & Analytics)
**File yang di-collect:**
- `app/(dashboard)/laporan/` - All report pages
- `types/entities/log-aktivitas.ts` - Activity log entity
- `types/dto/log-aktivitas.dto.ts` - Log DTOs
- `lib/api/log.api.ts` - API calls
- **Additional:**
  - `components/widgets/statistics-widget.tsx` - Stats widget
  - `components/widgets/recent-activity.tsx` - Activity widget

### Module 09: Auth (Authentication)
**File yang di-collect:**
- `app/(auth)/` - Login & Register pages
- `types/auth.ts` - Auth types
- `types/entities/user.ts` - User entity
- `lib/api/auth.api.ts` - Auth API
- `lib/hooks/use-auth.ts` - Auth hook
- `lib/stores/auth.store.ts` - Auth store
- `lib/schemas/auth.schema.ts` - Auth validation
- **Additional:**
  - `components/providers/auth-provider.tsx` - Auth provider
  - `components/shared/user-nav.tsx` - User navigation
  - `components/shared/user-avatar.tsx` - Avatar component
  - `components/shared/role-guard.tsx` - Role protection
  - `app/api/auth/set-cookie/route.ts` - API route
  - `middleware.ts` - Auth middleware
  - `lib/config/rbac.ts` - RBAC config

### Module 10: Dashboard (Main Dashboard)
**File yang di-collect:**
- `app/(dashboard)/page.tsx` - Main dashboard page
- `app/(dashboard)/layout.tsx` - Dashboard layout
- `app/dashboard/page.tsx` - Alternative route
- `app/dashboard/layout.tsx` - Alternative layout
- `components/layouts/` - All layout components
- `components/widgets/` - All widget components
- **Card Components:**
  - `components/cards/stats-card.tsx`
  - `components/cards/upcoming-sidang-card.tsx`
  - `components/cards/perkara-card.tsx`
  - `components/cards/tugas-card.tsx`
  - `components/cards/klien-card.tsx`
- **Configuration:**
  - `lib/config/navigation.ts` - Navigation config
  - `lib/config/constants.ts` - App constants
- **Additional Pages:**
  - `app/403/page.tsx` - Forbidden page
  - `app/not-found.tsx` - 404 page

### Module 11: Core Infrastructure
**File yang di-collect:**
- **Root Level:**
  - `app/layout.tsx` - Root layout
  - `app/page.tsx` - Home page
  - `app/providers.tsx` - App providers
  - `app/globals.css` - Global styles
  - `app/favicon.ico` - Favicon
  - `middleware.ts` - Middleware
- **Shared Components:**
  - `components/shared/` - All shared components
  - `components/modals/` - All modal components
  - `components/tables/table-pagination.tsx`
  - `components/forms/form-field-wrapper.tsx`
- **Utils & Config:**
  - `lib/utils/` - All utility functions
  - `lib/config/` - All config files
- **Base Types:**
  - `types/api.ts` - API types
  - `types/enums.ts` - Enum definitions
  - `types/index.ts` - Type exports
  - `types/entities/base.ts` - Base entity
- **API Client:**
  - `lib/api/client.ts` - Axios client setup
- **UI Library:**
  - `components/ui/` - All shadcn/ui components
- **Common Hooks:**
  - `lib/hooks/use-debounce.ts`
  - `lib/hooks/use-filter.ts`
  - `lib/hooks/use-media-query.ts`
  - `lib/hooks/use-mobile.ts`
  - `lib/hooks/use-pagination.ts`
  - `lib/hooks/use-toast.ts`
- **Store Config:**
  - `lib/stores/index.ts`
  - `lib/stores/ui.store.ts`
- **Schema Index:**
  - `lib/schemas/index.ts`
- **Additional:**
  - `app/(dashboard)/pengaturan/` - Settings pages

---

## 📄 Output Files

### Format Output
```
================================================
FIRMA HUKUM CLIENT - MODULE XX: [MODULE_NAME]
Generated: [Date]
Module: [Description]
================================================

================================================
FILE: [relative/path/to/file.tsx]
================================================

[File content here]


================================================
FILE: [next/file.ts]
================================================

[Next file content]

...

================================================
END OF MODULE XX: [MODULE_NAME]
================================================
```

### Lokasi Output
```
collections/modules/
├── module-01-konflik.txt
├── module-02-perkara.txt
└── ... (11 files total)
```

---

## 💡 Tips & Troubleshooting

### Update PROJECT_ROOT
Jika path project berbeda, edit di setiap script:
```bash
PROJECT_ROOT="d:/PROJECT/FIRMA-HUKUM/client/src"
```

### Permission Denied
```bash
chmod +x scripts/*.sh
```

### Script Not Found (Master)
Pastikan semua script ada di folder yang sama dengan master script.

### File Tidak Ter-collect
Check apakah:
1. File ada di lokasi yang benar
2. Extension file sesuai (ts, tsx, js, jsx, css)
3. Bukan file test (*.spec.ts, *.test.tsx)

### View Statistics
Setiap script akan menampilkan:
- ✓ Jumlah file yang di-collect
- ✓ Total baris code
- ✓ Ukuran file output

### Exclude File Tertentu
Edit fungsi `should_skip_file()` di script:
```bash
should_skip_file() {
    local filename=$1
    [[ "$filename" == ".gitkeep" ]] && return 0
    [[ "$filename" == *.spec.ts ]] && return 0
    [[ "$filename" == "your-file.ts" ]] && return 0  # Add this
    return 1
}
```

---

## 🔧 Customization

### Menambah Extension File
Edit loop `for ext in` di fungsi `collect_folder_if_exists()`:
```bash
for ext in ts tsx js jsx css scss; do  # Tambah scss
```

### Mengubah Output Format
Edit bagian `cat > "$OUTPUT_FILE"` di fungsi `main()`:
```bash
cat > "$OUTPUT_FILE" << EOF
================================================
YOUR CUSTOM HEADER
================================================
EOF
```

---

## 📊 Coverage Matrix

| Module | Routes | Types | API | Hooks | Store | Schema | Forms | Tables | Cards | Extra |
|--------|--------|-------|-----|-------|-------|--------|-------|--------|-------|-------|
| 01-Konflik | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | - | - |
| 02-Perkara | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | Catatan, Tim |
| 03-Klien | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | Profile |
| 04-Dokumen | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | - | Upload, Preview |
| 05-Tugas | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | Assign, Widget |
| 06-Sidang | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | - | Upcoming |
| 07-Tim | ✓ | ✓ | ✓ | - | - | - | ✓ | - | - | User Mgmt |
| 08-Laporan | ✓ | ✓ | ✓ | - | - | - | - | - | - | Widgets |
| 09-Auth | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | - | - | - | Provider, Guard |
| 10-Dashboard | ✓ | - | - | - | - | - | - | - | ✓ | Layouts, Widgets |
| 11-Core | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | - | Utils, UI Lib |

---

## 📝 Changelog

### v3.0 - Modular Architecture
- Split script menjadi 11 module terpisah
- Tambah master script untuk orchestration
- Improved documentation

### v2.0 - Original Version
- Single monolithic script
- All modules in one file

---

## 🤝 Contributing

Jika ada module baru atau perubahan struktur:
1. Duplicate script template (e.g., `collect-module-01-konflik.sh`)
2. Update module number dan nama
3. Sesuaikan file collection paths
4. Update master script untuk include module baru
5. Update README ini

---

## 📧 Support

Jika ada pertanyaan atau issue:
- Check dokumentasi ini terlebih dahulu
- Review structure folder di `Folder map`
- Test dengan single module dulu sebelum run all

---

**Generated for Firma Hukum Project**  
**Version: 3.0**  
**Last Updated: 2025**