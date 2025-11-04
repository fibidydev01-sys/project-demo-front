# 🚀 Quick Reference - Module Collector

## One-Liner Commands

```bash
# Run Master Script (Interactive Menu)
bash scripts/collect-master.sh

# Collect Single Module
bash scripts/collect-module-01-konflik.sh      # Konflik
bash scripts/collect-module-02-perkara.sh      # Perkara
bash scripts/collect-module-03-klien.sh        # Klien
bash scripts/collect-module-04-dokumen.sh      # Dokumen
bash scripts/collect-module-05-tugas.sh        # Tugas
bash scripts/collect-module-06-sidang.sh       # Sidang
bash scripts/collect-module-07-tim.sh          # Tim
bash scripts/collect-module-08-laporan.sh      # Laporan
bash scripts/collect-module-09-auth.sh         # Auth
bash scripts/collect-module-10-dashboard.sh    # Dashboard
bash scripts/collect-module-11-core.sh         # Core

# Make All Executable
chmod +x scripts/*.sh
```

---

## Module Cheat Sheet

| # | Module | Key Files | Output |
|---|--------|-----------|--------|
| 01 | Konflik | konflik.* | module-01-konflik.txt |
| 02 | Perkara | perkara.*, catatan.*, tim-perkara.* | module-02-perkara.txt |
| 03 | Klien | klien.* | module-03-klien.txt |
| 04 | Dokumen | dokumen.*, dokumen-upload/edit-form | module-04-dokumen.txt |
| 05 | Tugas | tugas.*, assign-task-dialog | module-05-tugas.txt |
| 06 | Sidang | sidang.*, upcoming-sidang-card | module-06-sidang.txt |
| 07 | Tim | user.*, tim.*, team components | module-07-tim.txt |
| 08 | Laporan | log-aktivitas.*, widgets | module-08-laporan.txt |
| 09 | Auth | auth.*, user.*, middleware | module-09-auth.txt |
| 10 | Dashboard | layouts, widgets, cards | module-10-dashboard.txt |
| 11 | Core | utils, config, ui, shared | module-11-core-infrastructure.txt |

---

## Common Use Cases

### 🎯 Collect Backend-Related Modules
```bash
bash scripts/collect-master.sh
# Select: 1,2,3,4,5,6,7,8,9  (All feature modules)
```

### 🎨 Collect Frontend-Only
```bash
bash scripts/collect-master.sh
# Select: 10,11  (Dashboard + Core)
```

### 🔐 Collect Auth System
```bash
bash scripts/collect-module-09-auth.sh
bash scripts/collect-module-07-tim.sh  # User management
```

### 📊 Collect Complete Case Management
```bash
bash scripts/collect-master.sh
# Select: 1,2,4,6  (Konflik, Perkara, Dokumen, Sidang)
```

---

## Output Locations

```
collections/modules/
├── module-01-konflik.txt               # ~500-1000 lines
├── module-02-perkara.txt               # ~800-1500 lines (with extras)
├── module-03-klien.txt                 # ~500-1000 lines
├── module-04-dokumen.txt               # ~600-1200 lines (with extras)
├── module-05-tugas.txt                 # ~600-1200 lines (with extras)
├── module-06-sidang.txt                # ~500-1000 lines
├── module-07-tim.txt                   # ~600-1200 lines (with extras)
├── module-08-laporan.txt               # ~400-800 lines
├── module-09-auth.txt                  # ~700-1400 lines (with extras)
├── module-10-dashboard.txt             # ~800-1500 lines
└── module-11-core-infrastructure.txt   # ~2000-4000 lines (largest)
```

---

## File Extensions Collected

- `.ts` - TypeScript files
- `.tsx` - React TypeScript files
- `.js` - JavaScript files
- `.jsx` - React JavaScript files
- `.css` - Stylesheets

**Excluded:**
- `*.spec.ts` - Test files
- `*.spec.tsx` - Test files
- `*.test.ts` - Test files
- `*.test.tsx` - Test files
- `.gitkeep` - Git placeholder

---

## Troubleshooting Quick Fixes

### ❌ Error: Project path not found
```bash
# Edit each script, update line:
PROJECT_ROOT="d:/PROJECT/FIRMA-HUKUM/client/src"
```

### ❌ Permission denied
```bash
chmod +x scripts/*.sh
```

### ❌ No files collected
```bash
# Check if files exist:
ls -la d:/PROJECT/FIRMA-HUKUM/client/src/app/(dashboard)/konflik/

# Check script permissions:
ls -l scripts/
```

### ❌ Master script can't find module scripts
```bash
# Ensure all scripts in same directory:
ls scripts/collect-module-*.sh

# Check script naming pattern matches:
collect-module-01-*.sh  # Must follow this pattern
```

---

## Statistics Commands

```bash
# Count total lines in output
wc -l collections/modules/module-01-konflik.txt

# Count files collected
grep -c "^FILE:" collections/modules/module-01-konflik.txt

# See file size
du -h collections/modules/module-01-konflik.txt

# List all outputs
ls -lh collections/modules/

# Total size of all collections
du -sh collections/modules/
```

---

## Path Structure Quick Reference

```
src/
├── app/
│   ├── (auth)/              → Module 09
│   ├── (dashboard)/         → Modules 01-08, 10
│   ├── api/auth/            → Module 09
│   ├── layout.tsx           → Module 11
│   └── providers.tsx        → Module 11
├── components/
│   ├── cards/               → Modules with cards
│   ├── forms/               → All feature modules
│   ├── layouts/             → Module 10
│   ├── modals/              → Module 11
│   ├── shared/              → Module 11
│   ├── tables/              → All feature modules
│   ├── tim/                 → Module 07
│   ├── ui/                  → Module 11
│   └── widgets/             → Modules 08, 10
├── lib/
│   ├── api/                 → All modules
│   ├── config/              → Modules 09, 10, 11
│   ├── hooks/               → All modules
│   ├── schemas/             → All modules
│   ├── stores/              → All modules
│   └── utils/               → Module 11
├── types/
│   ├── dto/                 → All modules
│   ├── entities/            → All modules
│   ├── api.ts               → Module 11
│   ├── auth.ts              → Module 09
│   └── enums.ts             → Module 11
└── middleware.ts            → Modules 09, 11
```

---

## Master Script Menu Navigation

```
Enter Choice:
  1-11    → Run specific module
  12      → Run ALL modules sequentially
  13      → Custom selection (comma-separated)
  0       → Exit

Custom Selection Examples:
  1,2,3   → Konflik, Perkara, Klien
  9,10,11 → Auth, Dashboard, Core
  2,4,6   → Perkara, Dokumen, Sidang
```

---

## Performance Tips

### ⚡ Fast Collection (Small Modules)
```bash
# Modules 01, 03, 06, 08 are smaller
bash scripts/collect-module-01-konflik.sh    # ~30 sec
bash scripts/collect-module-06-sidang.sh     # ~30 sec
```

### 🐌 Slow Collection (Large Modules)
```bash
# Module 11 is largest (2000+ files in ui/)
bash scripts/collect-module-11-core.sh       # ~2-3 min
```

### 🎯 Best Practice
```bash
# Test with single module first
bash scripts/collect-module-01-konflik.sh

# Then run all if successful
bash scripts/collect-master.sh  # Select 12
```

---

## Integration with AI Tools

### For Claude/ChatGPT
```bash
# Collect specific module
bash scripts/collect-module-02-perkara.sh

# Upload: collections/modules/module-02-perkara.txt
# Prompt: "Review this Perkara module code..."
```

### For Code Review
```bash
# Collect related modules
bash scripts/collect-master.sh  # Select 1,2,4

# Combine outputs if needed
cat collections/modules/module-01-konflik.txt \
    collections/modules/module-02-perkara.txt \
    collections/modules/module-04-dokumen.txt \
    > collections/case-management-system.txt
```

---

## Version Check

```bash
# Check script version
head -n 5 scripts/collect-master.sh

# Should show:
# ============================================================================
# FIRMA HUKUM - MASTER MODULE COLLECTOR
# Centralized script to run individual module collectors
# ============================================================================
```

---

## Emergency Commands

```bash
# Kill all running collection scripts
pkill -f "collect-module"

# Remove all outputs
rm -rf collections/modules/*.txt

# Reset permissions
chmod 755 scripts/*.sh

# Re-run specific failed module
bash scripts/collect-module-XX-name.sh
```

---

**Last Updated: 2025**  
**Quick Reference v3.0**