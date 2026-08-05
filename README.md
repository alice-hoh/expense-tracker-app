# 💰 Expense Tracker

A full-featured personal finance app built with **Flutter** — designed to
demonstrate clean architecture, state management, local persistence, and thoughtful UI/UX.

## ✨ Features

- **Dashboard** — animated gradient balance card, income/expense summary, quick date filters
  (Today / Week / Month / 3 Months / Year / All Time)
- **Add / Edit / Delete transactions** — expense or income, with category, date picker,
  payment method, optional note, and recurring-transaction flag
- **20 built-in categories** (Food, Transport, Shopping, Bills, Entertainment, Health,
  Groceries, Coffee, Education, Salary, Freelance, Investment, and more) each with its
  own icon and color
- **Statistics** — interactive pie chart (spending by category, tap to highlight),
  6-month income vs. expense bar chart, savings-rate insight card
- **Budgets** — set a monthly limit per category, live progress bars, over-budget warnings
- **Search & filter** — search by title/note, filter by category or date range
- **Swipe-to-delete** transaction list with undo-friendly UX
- **Dark mode** — system / light / dark, persisted
- **Multi-currency** — pick from $, €, £, ¥, ₹, RM, A$
- **Local persistence** — everything is saved on-device via `shared_preferences`
  (no backend required, works offline)
- **Seeded demo data** on first launch so the app looks alive immediately (great for demos/interviews)

## 🏗️ Architecture

```
lib/
├── main.dart                     # App entry point, theming, provider wiring
├── models/
│   ├── category.dart             # ExpenseCategory model + icon registry + defaults
│   └── transaction.dart          # ExpenseTransaction model + PaymentMethod enum
├── providers/
│   └── transaction_provider.dart # ChangeNotifier: CRUD, filtering, analytics, persistence
├── screens/
│   ├── root_shell.dart           # Bottom nav shell (Home / Stats / Budget / Settings)
│   ├── home_screen.dart          # Dashboard + transaction list
│   ├── add_transaction_screen.dart
│   ├── transaction_detail_screen.dart
│   ├── statistics_screen.dart    # fl_chart pie + bar charts
│   ├── budget_screen.dart
│   └── settings_screen.dart
├── widgets/
│   ├── balance_card.dart
│   ├── transaction_tile.dart
│   ├── category_picker.dart
│   └── budget_progress_tile.dart
├── theme/
│   └── app_theme.dart            # Material 3 light/dark themes
└── utils/
    └── formatters.dart           # Currency & date formatting helpers
```

This follows a simple, interview-friendly layering: **Model → Provider (state/business
logic) → Screens/Widgets (presentation)**. `TransactionProvider` is the single source of
truth; every screen listens to it via `provider`/`Consumer`/`context.watch`, so the UI is
always reactive to state changes and persisted automatically.

## 🚀 Getting Started

```bash
flutter pub get
flutter run
```

Requires Flutter 3.19+ (Dart 3.3+). Works on Android, iOS, macOS, Windows, Linux, and Web
since it only depends on `shared_preferences` for storage (no native SQL dependency).

## 🧠 Talking points for interviews

- **State management**: `provider` + `ChangeNotifier`, no boilerplate, easy to explain in 30 seconds.
- **Persistence strategy**: JSON-encoded lists in `SharedPreferences` — simple, cross-platform,
  and easy to swap for `sqflite`/Hive/a REST backend later since it's isolated in one class.
- **Serialization**: every model has `toJson`/`fromJson`, and icons/colors are stored as
  string keys / int values so they survive persistence cleanly.
- **Derived state, not stored state**: totals, category breakdowns, and budget progress are
  all computed getters on the provider — no risk of them drifting out of sync with the
  underlying transaction list.
- **UX details that matter**: swipe-to-delete with confirmation, empty states, relative
  date labels ("Today", "Yesterday"), a splash screen while data loads, and seeded demo data
  so the app never looks empty in a live demo.

## 📦 Possible extensions

- Cloud sync (Firebase/Supabase) — swap the persistence layer in `TransactionProvider`
- Export to CSV/PDF
- Recurring-transaction auto-generation
- Multi-account / shared wallets
- Biometric lock
