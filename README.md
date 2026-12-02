# BuildTrack — Construction Project Management & Financial Tracking System

> **Tagline:** Manage Projects. Track Every Rupee.  
> **Currency:** Indian Rupees (₹)

BuildTrack is an enterprise-grade construction management and financial accounting software engineered specifically for the Indian construction and contracting sector. It delivers a dual-interface architecture backed by a single, synchronized Supabase PostgreSQL database.

---

## 1. Application Interfaces

1. **Windows Admin Application (Desktop)**
   - Tailored for company directors, managing partners, and project accountants.
   - Comprehensive multi-module dashboard, client management, project financial ledgers, supervisor treasury transfers, audit trails, and multi-format CSV reporting.
   - Responsive sidebar desktop layout with collapsible navigation and fast keyboard-friendly data tables.

2. **Android Supervisor Application (Mobile)**
   - Tailored for site supervisors, site civil engineers, and foremen in the field.
   - Fast site-level material and labor purchase logging, camera/gallery receipt capture, assigned site list, and personal advance passbook.
   - Resilient hybrid offline caching for low-connectivity construction sites.

---

## 2. Key Accounting & Financial Principles

- **Fund Transfers are Treasury Advances, NOT Construction Expenses**:
  Transferring money to a supervisor does not inflate project costs or reduce company net worth. Only actual purchases (materials, equipment rentals, contractor labor) count as construction expenses.
- **Audited Supervisor Balance Ledger Formula**:
  $$\text{Outstanding Balance} = \text{Transfers Received} - \text{Expenses Accounted} - \text{Cash Returned} + \text{Adjustments}$$
  *(Negative balances are visually highlighted with review alerts).*
- **Strict 15% Construction Target Profit Calculation**:
  $$\text{Target Construction Profit} = \text{Agreed Construction Cost} \times 0.15$$
- **Planning & Designing Isolation**:
  Architectural design fees, structural consultant fees, soil testing, and sanction approval costs are tracked in a dedicated ledger and strictly segregated from site construction expenses.

---

## 3. Technology Stack & Architecture

- **Framework**: Flutter 3.x (Dart 3.x) targeting Windows Desktop and Android Mobile.
- **State Management**: BLoC / Cubit (`flutter_bloc: ^8.1.6`).
- **Routing**: Declarative GoRouter (`go_router: ^14.8.1`) with role-based auth redirects.
- **Backend & Database**: Supabase PostgreSQL with 14 normalized tables, SQL views, triggers, and Row Level Security (RLS).
- **Storage**: Supabase Storage (`receipts` bucket with signed and public access policies).
- **Form & Image Handling**: `image_picker: ^1.1.2`, `file_picker: ^8.1.7`, `intl: ^0.20.2` (en_IN currency & date formats), `csv: ^6.0.0`.

```
lib/
├── core/
│   ├── config/       # Supabase configuration & env definitions
│   ├── routing/      # GoRouter declarative router with role guards
│   ├── theme/        # BuildTrack design tokens (#0B1F3A, #1677FF, #22C55E)
│   ├── utils/        # INR CurrencyFormatter, CsvExporter, DebugLogger
│   └── widgets/      # StatCard, StatusBadge, LoadingIndicator, EmptyState
├── data/
│   ├── models/       # ProfileModel, ProjectModel, ExpenseModel, etc.
│   └── repositories/ # BuildTrackRepository, StorageRepository
├── features/
│   ├── auth/         # AuthCubit, AuthState, LoginScreen (Demo Quick-Switch)
│   ├── admin/        # Desktop Shell & 12 Specialized Modules
│   └── supervisor/   # Mobile Shell & 8 Mobile Site Screens
└── screens/          # SplashScreen with BuildTrack branding
```

---

## 4. Modules & Screen Breakdown

### Windows Admin Application (12 Modules)
1. **Dashboard**: Company available cash, client payments received, total construction cost, 15% target profit, supervisor-held funds, recent transactions, recent purchases, and project-by-project performance table.
2. **Client Management**: Add, edit, search, and archive clients. View payment history, total project receivables, and client statements.
3. **Project Management**: Project registry, agreed construction cost, supervisor assignment, status tracking, and project creation modal.
4. **Project Financial Detail**: Dedicated ledger page showing client payments received, actual construction expenses, planning & design fees, budget balance, and 15% target profit.
5. **Supervisor Management**: Create supervisors, assign employee codes (`BT-SUP-xxx`), manage phone numbers, view active sites, and monitor outstanding wallet balances.
6. **Client Payments**: Record partial and milestone payments, payment methods (NEFT, RTGS, UPI, Cheque, Cash), reference numbers, and project attribution.
7. **Company Accounts**: Overhead income and expense ledger (office rent, utility bills, staff travel, stationery) computing available company liquid cash.
8. **Supervisor Fund Transfers**: Issue advances to supervisors without requiring project lock-in. Record cash returns and audit adjustments.
9. **Expenses & Purchases**: Master site purchases ledger. Filter by project, supervisor, category, and date. View receipt photos in a pop-up modal and flag suspicious entries.
10. **Planning & Designing Costs**: Segregated tracking for architectural drawings, structural engineering, and municipal sanctions.
11. **Profit Calculation**: Clear separation of 15% target margin vs realized cash performance.
12. **Reports & Exports**: Multi-tab report builder with date range filters and 1-click CSV download for accounting.
13. **Settings**: Company profile, INR currency configuration, and default category registry.

### Android Supervisor Application (8 Screens)
1. **Splash Screen**: Brand logo with the tagline *"Manage Projects. Track Every Rupee."*
2. **Login Screen**: Secure authentication with 1-click test credentials.
3. **Dashboard**: Wallet balance card (alerted if negative), funds received vs spent, quick "Add Expense" button, and recent purchase cards.
4. **Assigned Projects**: Direct access to site locations and client details assigned to the logged-in supervisor.
5. **Add Expense**: Quick field entry for materials/labor, quantity × unit price auto-calculator, direct lump-sum mode for labor payments, camera/gallery receipt capture, and notes.
6. **Expense History**: Personal expense stream with search, date filters, and receipt previews.
7. **Passbook / Fund History**: Chronological record of advances received, expenses claimed, cash returns, and running balance.
8. **Supervisor Profile**: Account credentials, assigned site count, passbook standing, and secure sign out.

---

## 5. Supabase Setup & Database Migration

### Step 1: Execute Schema Migration
In your Supabase project dashboard, open the **SQL Editor** and run:
- `supabase/migrations/20261025_001_initial_schema.sql`

This script automatically creates:
- 14 relational tables with constraints and foreign keys.
- Audited PostgreSQL Views: `v_supervisor_fund_balances` and `v_project_financial_overview`.
- Row Level Security (RLS) policies for Admin and Supervisor isolation.
- Automatic profile trigger on user signup (`handle_new_user`).
- Storage bucket `receipts` with authenticated upload and read policies.

### Step 2: Seed Sample Data
Run:
- `supabase/seed_data.sql`

This loads realistic benchmark data:
- Admin account: `admin@buildtrack.in`
- Supervisor 1: `supervisor1@buildtrack.in` (Vikas Patel)
- Supervisor 2: `supervisor2@buildtrack.in` (Arjun Verma)
- Benchmark test case: ₹50,000 transfer to Vikas Patel with ₹25,000 recorded expenses (Leaving an exact ₹25,000 balance).
- Project 1: Nair Residence Villa (Agreed cost ₹10,00,000; Target profit ₹1,50,000).

---

## 6. How to Run the Applications

### Quick Start (Hybrid Fallback Mode)
If running locally without cloud credentials, BuildTrack includes robust offline repositories pre-loaded with sample construction data:
```bash
# Run on Windows Desktop
flutter run -d windows

# Run on Android Emulator or Device
flutter run -d android
```

### Running with Live Supabase Backend
Pass your Supabase project URL and Anon Key via `--dart-define`:

```powershell
# Windows Admin Application
flutter run -d windows `
  --dart-define=SUPABASE_URL=https://your-project.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpX...

# Android Supervisor Application
flutter run -d android `
  --dart-define=SUPABASE_URL=https://your-project.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpX...
```

---

## 7. Automated Testing & Verification

Run the test suite:
```bash
flutter test
```

### Test Coverage Highlights
- `test/buildtrack_financial_and_workflow_test.dart`:
  - **Benchmark Test Case**: Verifies ₹50,000 transfer minus ₹25,000 expenses equals ₹25,000 balance.
  - **Ledger Equation**: Validates `Transfers - Expenses - Returns + Adjustments`.
  - **Negative Balance Flag**: Confirms negative balances are marked for review.
  - **15% Construction Target Profit**: Validates 15% margin calculation strictly on construction cost.
  - **Currency Formatter**: Verifies Indian numbering format (`₹10,00,000.00`).
  - **CSV Exporter**: Validates standard CSV file generation.
- `test/widget_test.dart`:
  - Validates splash screen branding, tagline rendering, and navigation to the login screen.

---

## 8. Release Builds

```bash
# Windows Desktop Release (.exe)
flutter build windows --release

# Android APK Release
flutter build apk --release

# Android App Bundle (.aab)
flutter build appbundle --release
```
