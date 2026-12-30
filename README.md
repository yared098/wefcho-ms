# Wefcho-MS

**Offline-first Warehouse & Point-of-Sale Management System for Ethiopian SMBs.**

Wefcho-MS is a desktop application built with Flutter that lets shops, warehouses, and distributors manage their entire operation **without an internet connection**. Every product, sale, stock movement, and customer credit is stored locally in SQLite — no cloud account required, no monthly subscription. Optional Google Drive backup keeps data safe.

---

## ✨ Features

### Inventory management
- **Products** — SKU, barcode, category, unit, cost price, selling price, minimum stock level, image
- **Categories** — flat, org-friendly grouping
- **Stock movements** — every change recorded with type (in / out / adjust / transfer / damage), qty, reason, timestamp, and user
- **Warehouse** — multi-location stock view, per-location quantities
- **Low-stock alerts** — automatic notification when quantity drops below minimum

### Sales
- **Point of sale** — fast checkout with receipt
- **Customers** — full contact record, purchase history
- **Payments** — cash, bank transfer, mobile money
- **Customer credits** — track outstanding balances with due dates and status

### Reports
- **Sales summary** — per receipt, per date range
- **Sales by product** — best sellers ranked by revenue
- **Inventory valuation** — current stock value at cost
- **Customer credit report** — who owes what, when it's due
- **Export formats:** CSV, Excel (`.xlsx`), PDF
- **Print-ready PDFs** — receipts and reports formatted for A4

### Backup
- **Local export** — every report can be saved to the file system
- **Google Drive backup** (optional) — sign in with Google, back up the SQLite database + app preferences to the user's own `appDataFolder`
- **Restore** — pull the latest backup from Google Drive onto any machine

### User management & roles
- Three built-in roles: **Admin**, **Warehouse Manager**, **Accountant**
- Per-module permissions: view / create / edit / delete
- Secure login with hashed passwords
- Account enable / disable

### Workers & attendance
- Keep employee records separately from application login accounts, with job title, monthly salary, optional phone, and optional photo
- Record daily present or absent attendance by date
- Estimate monthly pay by deducting monthly salary ÷ calendar days in the month for each recorded absence

### 🌍 Localization — 5 languages

Wefcho-MS speaks **Ethiopia's main languages**. The entire UI can be switched live from the Login screen or **Settings → Language** — no restart needed.

| Code | Language | Native name |
|------|----------|-------------|
| `en` | English | English |
| `am` | Amharic | አማርኛ |
| `om` | Oromo | Afaan Oromoo |
| `so` | Somali | Soomaali |
| `ti` | Tigrinya | ትግርኛ |

- Every screen, button, label, and error message is translated
- Language preference is saved per user and restored on next launch
- Login page shows the language switcher before authentication, so first-time users can pick their language immediately
- RTL-ready infrastructure for future Arabic support

### Interface
- Clean desktop UI — sidebar navigation, keyboard-first
- Real-time stock updates
- Responsive layout (works on 1366×768 and up)
- Light **and** dark theme

---

## 🧑‍💼 Roles & permissions

| Role | Products | Categories | Stock | Sales | Customers | Reports | Users | Settings |
|---|---|---|---|---|---|---|---|---|
| **Admin** | View · Add · Edit · Delete | View · Add · Edit · Delete | View · Create | View · Create · Delete | View · Add · Edit · Delete | View · Export | View · Add · Edit · Delete | View · Edit · Backup |
| **Warehouse Manager** | View · Add · Edit | View · Add · Edit | View · Create | View (read-only) | View | View · Export | — | View (backup only) |
| **Accountant** | View | View | View | View | View · Add · Edit | View · Export | — | View |

**Notes:**

- Only **Admin** can create/edit/delete **users** and change **role permissions**
- **Warehouse Manager** can add/edit products but cannot create or void sales
- **Accountant** has read access to all data and can add customer credit notes, but cannot modify products or stock
- Permissions are enforced **server-side** in the repository layer — not just hidden in the UI

### Creating the first user

On first launch, the **Setup Wizard** runs:

1. Enter business name, currency, timezone
2. Create the **admin** account (username + password)
3. Optionally add other users (warehouse manager, accountant) from **Settings → Users**

The admin account is mandatory — it cannot be deleted or demoted.

---

## 🏗 Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Flutter Desktop UI                       │
│  (Material 3, Bloc/Cubit state, go_router navigation)           │
├─────────────────────────────────────────────────────────────────┤
│                         Feature Layer                           │
│  auth · dashboard · inventory · sales · reports · settings      │
│                                                                 │
│  Each feature:                                                  │
│    presentation/  → pages · widgets · bloc                      │
│    domain/        → entities · business rules                   │
│    data/          → repositories · (future: remote)             │
├─────────────────────────────────────────────────────────────────┤
│                        Core Layer                               │
│  database (SQLite via sqflite_common_ffi)                       │
│  di (GetIt service locator)                                     │
│  storage (shared_preferences + file paths)                      │
│  localization · theme · security · navigation                   │
├─────────────────────────────────────────────────────────────────┤
│                    Local Storage (the "cloud" here)             │
│  SQLite database file  (~/.local/share/wefcho-ms/wefcho.db)     │
│  SharedPreferences     (language, theme, session)               │
│  File system           (product images, PDF/Excel exports)      │
└─────────────────────────────────────────────────────────────────┘
```

**Offline by design:**

- All reads and writes hit SQLite directly — there is no network round-trip
- The app works with zero internet connection
- Optional Google Drive backup is the **only** network feature, and it is opt-in
- Data lives in `~/.local/share/wefcho-ms/` (Linux) / `%APPDATA%\wefcho-ms\` (Windows) / `~/Library/Application Support/wefcho-ms/` (macOS)

---

## 🧱 Tech stack

| Layer | Choice | Why |
|---|---|---|
| **UI** | Flutter 3.x (Material 3) | One codebase → Linux, Windows, macOS, mobile later |
| **State** | `flutter_bloc` (Cubit) | Predictable, testable, proven |
| **Database** | `sqflite_common_ffi` (SQLite) | Embedded, zero server, real SQL |
| **DI** | `get_it` + `injectable` | Simple, idiomatic service locator |
| **Navigation** | `go_router` | Declarative, deep-linkable |
| **Local prefs** | `shared_preferences` | Language, theme, small state |
| **Reports** | `pdf` + `excel` + hand-written CSV | Native file export, no server |
| **Cloud backup** | `googleapis` + `googleapis_auth` | User's own Google Drive |
| **Localization** | `flutter_localizations` + ARB files | 5 languages, standard tooling |
| **Files** | `file_selector` | Native file dialog on every OS |
| **Hashing** | `bcrypt` | Password security |

---

## 🚀 Getting started

### Prerequisites

| Tool | Version |
|---|---|
| Flutter | ≥ 3.19 |
| Dart | ≥ 3.3 |
| Linux desktop toolchain | `clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev` |
| SQLite dev libs | `libsqlite3-dev` |
| Google Cloud | *(only if using cloud backup)* |

### Install the Linux toolchain

```bash
sudo apt update
sudo apt install -y \
  clang cmake ninja-build pkg-config \
  libgtk-3-dev liblzma-dev libsqlite3-dev \
  file zenity
```

### Clone & run

```bash
git clone <your-repo-url> wefcho-ms
cd wefcho-ms
flutter pub get
flutter run -d linux
```

### Build a release binary

```bash
flutter build linux --release
# Output: build/linux/x64/release/bundle/wefcho_ms
```

The `bundle/` folder is self-contained — copy it anywhere and run `./wefcho_ms`.

### Windows & macOS

```bash
flutter build windows --release
flutter build macos --release
```

Same code, same database, same features.

---

## 📁 Project structure

```
lib/
├── main.dart                      # Entry point — DI bootstrap + WefchoApp
├── app.dart                        # Root widget
├── core/
│   ├── backup/                     # Google Drive backup, ZIP bundle
│   ├── constants/                  # App-wide constants (module IDs)
│   ├── database/                   # SQLite setup, migrations
│   │   ├── app_database.dart
│   │   ├── database_migration.dart
│   │   └── migrations/
│   ├── di/                         # GetIt registration
│   ├── export/                     # PDF receipt service
│   ├── localization/               # LocaleCubit, supported locales
│   ├── navigation/                 # go_router routes
│   ├── security/                   # Password hashing
│   ├── storage/                    # AppStoragePaths, preferences
│   ├── theme/                      # Light/dark themes, ThemeCubit
│   └── widgets/                    # DesktopShell, placeholders
├── features/
│   ├── auth/                       # Login, setup wizard, user management
│   ├── dashboard/                  # Home screen with KPIs
│   ├── inventory/                  # Products, categories, stock, warehouse
│   ├── notifications/              # In-app alerts (low stock, etc.)
│   ├── reports/                    # Report generation + CSV/Excel/PDF export
│   ├── sales/                      # Sales, customers, payments, credits
│   └── settings/                   # Backup, preferences, app info
└── l10n/                           # ARB files + generated localizations
    ├── app_en.arb                  # English
    ├── app_am.arb                  # አማርኛ (Amharic)
    ├── app_om.arb                  # Afaan Oromoo (Oromo)
    ├── app_so.arb                  # Soomaali (Somali)
    └── app_ti.arb                  # ትግርኛ (Tigrinya)
```

Each feature follows the same shape:

```
features/<feature>/
├── data/
│   └── repositories/               # SQLite queries via AppDatabase
├── domain/
│   └── entities/                   # Plain data classes
└── presentation/
    ├── bloc/                        # Cubit + State
    ├── pages/                       # Screens
    └── widgets/                     # Feature-specific widgets
```

---

## 🔐 Authentication & security

- **Passwords** are stored as bcrypt hashes, never plaintext
- **Session** expires after 8 hours of inactivity (configurable)
- **Role-based access control** enforced at the repository layer — the UI hides buttons, but the backend *blocks* unauthorized calls
- **Audit trail** — every stock movement, sale, and user change records who did it and when
- **Google Drive tokens** are stored in SharedPreferences; revoke access from `myaccount.google.com/permissions` at any time

---

## 💾 Data & backup

### Database location

| OS | Path |
|---|---|
| Linux | `~/.local/share/wefcho-ms/wefcho.db` |
| Windows | `%APPDATA%\wefcho-ms\wefcho.db` |
| macOS | `~/Library/Application Support/wefcho-ms/wefcho.db` |

### Manual backup

1. **Settings → Backup** → **Export database** → save the `.db` file anywhere
2. To restore: copy the `.db` back over the file, restart the app

### Cloud backup (optional)

**Settings → Cloud Backup** → **Sign in with Google** → **Backup now**

The app:

1. Creates a consistent SQLite snapshot via `VACUUM INTO`
2. Zips the DB + SharedPreferences into `backup.zip`
3. Uploads to the user's own Google Drive, in the hidden `appDataFolder` space
4. Keeps the 5 most recent backups, deletes the rest

**To restore on a new machine:**

1. Install Wefcho-MS
2. Sign in with the same Google account
3. Click **Restore latest** — data comes back, app restarts

### Google Drive setup (one-time, for developers)

To enable cloud backup, register a Google OAuth client:

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a project, enable the **Google Drive API**
3. Configure the **OAuth consent screen** (External, add test users)
4. Create an **OAuth 2.0 Client ID** (type: Desktop app)
5. Copy the Client ID and Client Secret into `lib/core/backup/google_auth_service.dart`

---

## 📊 Reports

Every report is available in **3 formats** — CSV, Excel, PDF — and can be printed straight from the PDF viewer.

| Report | Data shown | Typical use |
|---|---|---|
| **Sales summary** | Receipt #, date, customer, salesperson, total, paid, method, status | Daily / monthly sales recap |
| **Sales by product** | Product, SKU, unit, qty sold, revenue | Best-seller analysis |
| **Inventory valuation** | Product, SKU, category, qty, cost, selling price, cost value | Stock audit, tax filing |
| **Customer credits** | Customer, phone, total, paid, outstanding, due date, status | Accounts receivable |

**Export location:** `~/.local/share/wefcho-ms/exports/` (or whatever folder the user picks).

---

## 🌍 Localization — full guide

Wefcho-MS is built **bilingual-plus** from day one. The following 5 languages are first-class citizens:

| Code | Language | Native name | Status |
|---|---|---|---|
| `en` | English | English | ✅ Complete |
| `am` | Amharic | አማርኛ | ✅ Complete |
| `om` | Oromo | Afaan Oromoo | ✅ Complete |
| `so` | Somali | Soomaali | ✅ Complete |
| `ti` | Tigrinya | ትግርኛ | ✅ Complete |

**How users switch language:**

1. **Before login** — the Login page has a language dropdown at the bottom of the card
2. **After login** — **Settings → Language**
3. Language is saved per user and restored on next launch

**To add a new language** (for contributors):

1. Copy `lib/l10n/app_en.arb` → `lib/l10n/app_xx.arb`
2. Translate every `"value"` field. Do **not** change the keys
3. Add the locale to `lib/core/localization/supported_locales.dart`
   ```dart
   static const List<Locale> all = <Locale>[
     Locale('en'),
     Locale('am'),
     Locale('om'),
     Locale('so'),
     Locale('ti'),
     Locale('xx'), // ← add your new locale here
   ];
   ```
4. Register the new language's display name in `SupportedLocales.displayNames`
5. Run `flutter gen-l10n` to regenerate the localizations
6. Test with `flutter run -d linux` and switch language in Settings

---

## 🧪 Testing

```bash
flutter test                       # all unit + widget tests
flutter test test/features/        # one feature
flutter analyze                    # static analysis
dart format --output=none --set-exit-if-changed lib/
```

**Test coverage targets:**

- Repositories — 80%+ (SQLite integration tests with in-memory DB)
- BLoC/Cubit — 80%+
- Widgets — critical flows (login, add product, make sale)

---

## 📦 Distribution

### Linux

```bash
flutter build linux --release
```

Zip `build/linux/x64/release/bundle/` and distribute. Users unzip and run `./wefcho_ms`.

For a proper installer:

```bash
# Debian/Ubuntu .deb — using flutter_distributor
flutter pub global activate flutter_distributor
flutter_distributor package --platform linux --targets deb
```

### Windows

```bash
flutter build windows --release
```

Use **MSIX** for a one-click installer:

```bash
flutter pub add msix
dart run msix:create
```

### macOS

```bash
flutter build macos --release
```

Package the `.app` into a `.dmg` with `create-dmg` or use **`flutter_distributor`** for signing + notarization.

---

## 🤝 Contributing

1. Fork the repo
2. Create a branch: `git checkout -b feat/your-feature`
3. Follow the existing folder structure — every feature lives under `lib/features/<name>/`
4. Run `flutter analyze` and `flutter test` before opening a PR
5. Commit style: **Conventional Commits**
   - `feat(inventory): add bulk product import`
   - `fix(sales): correct tax rounding on credit sales`
   - `docs(readme): document warehouse module`
6. Open a PR against `main` with a clear description

---

## 🐛 Troubleshooting

| Symptom | Fix |
|---|---|
| `libsqlite3.so not found` | `sudo apt install libsqlite3-dev` |
| `Failed to load dynamic library` on Linux | `sudo apt install libgtk-3-0 liblzma5` |
| Login page shows "account disabled" | Ask the **Admin** to re-enable your account from **Settings → Users** |
| "Database is locked" error | Another instance of the app is open — close it |
| Reset needed (forgot password) | **Login → Reset app data** (temporary button) — wipes local DB and preferences |
| Google sign-in fails | Check the OAuth **Test users** list in Google Cloud Console, and make sure a default browser is installed |
| `ListToCsvConverter` not found | The project writes CSV by hand in `reports_repository.dart` — no `csv` package is used |
| `FilePickerResult` / `FilePicker.platform` error | Project uses `file_selector` instead of `file_picker` — see `products_page.dart` |
| Reports fail to export to Excel | `sudo apt install libreoffice` (only needed to *open* the `.xlsx` — the export itself has no dependency) |

---

## 🗺 Roadmap

- [ ] **Auto-backup** — 24-hour scheduler on top of Google Drive
- [ ] **Barcode scanner** — `mobile_scanner` on Linux (webcam) and mobile
- [ ] **Mobile companion app** — same codebase, phone-screen layout
- [ ] **Multi-tenant cloud sync** — Postgres + RLS for SaaS version
- [ ] **Telegram bot** — quick stock lookup and sales entries via chat
- [ ] **Purchase orders** — supplier records, receiving workflow
- [ ] **Multi-warehouse transfers** — move stock between locations with two-way accounting
- [ ] **Reports** — profit & loss, cash flow, aging receivables
- [ ] **Truest Express integration** — "Deliver this sale" → pickup request
- [ ] **Ethiopian payments** — Chapa, Telebirr, CBE Birr integration
- [ ] **More languages** — Sidama, Wolaytta, Afar, Harari

---

## 📄 License

*To be decided.* Until then, all rights reserved by the author.

---

## 🙏 Acknowledgements

- **Flutter** and the Dart team
- The **sqflite** and **sqflite_common_ffi** maintainers — rock-solid SQLite for Flutter
- **Ethiopian SMB community** — for the problems worth solving
- The **translators** who helped bring Wefcho-MS to Amharic, Oromo, Somali, and Tigrinya

---

## 📞 Contact

**Built for Ethiopian merchants.**

**Yades Dev**
- 📱 **Phone / WhatsApp / Telegram:** +251 988 107 722
- 📧 **Email:** yades.dev@gmail.com
- 🐛 **Issues:** [github.com/yared098/wefcho-ms/issues](https://github.com/yared098/wefcho-ms/issues)
---

**Wefcho-MS** — *Your warehouse, your data, your rules.*
**Offline. Fast. Secure. In your language.**
