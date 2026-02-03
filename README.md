# LoweryLedger iOS

Native iOS app for LoweryLedger — a future-first financial engine.

## Overview

This is the iOS companion to [LoweryLedger](https://github.com/tslowery78/LoweryLedger), bringing the same planning-first philosophy to mobile:

1. **Plan** — Define expected future expenses and income
2. **Ingest** — Sync transactions from your bank
3. **Reconcile** — Match actuals to plans
4. **Forecast** — See your projected net worth over time

## Features (Planned)

### MVP
- [ ] Net Worth forecast graph
- [ ] View planned vs actual spending
- [ ] Quick transaction entry
- [ ] Category spending breakdown
- [ ] Bank sync via SimpleFIN

### Phase 2
- [ ] Drag & drop reconciliation
- [ ] Transaction splitting
- [ ] Budget bucket gauges
- [ ] Push notifications for large transactions

### Phase 3
- [ ] Apple Watch complication (daily balance)
- [ ] Widgets (spending summary, upcoming bills)
- [ ] Siri shortcuts ("How much did I spend on groceries?")

## Tech Stack

- **UI**: SwiftUI
- **Architecture**: MVVM with async/await
- **Networking**: URLSession + Codable
- **Local Storage**: SwiftData (iOS 17+)
- **Charts**: Swift Charts
- **Auth**: Clerk (via web auth flow)

## API Integration

Connects to the LoweryLedger Next.js API:

| Endpoint | Purpose |
|----------|---------|
| `/api/plans` | Fetch/create/update plans |
| `/api/transactions` | Transaction management |
| `/api/analytics/buckets` | Budget gauge data |
| `/api/bank-sync/sync` | Trigger bank sync |

## Project Structure

```
LoweryLedger/
├── App/
│   └── LoweryLedgerApp.swift
├── Features/
│   ├── Dashboard/
│   │   ├── DashboardView.swift
│   │   └── NetWorthChart.swift
│   ├── Plans/
│   │   ├── PlansListView.swift
│   │   └── PlanDetailView.swift
│   ├── Transactions/
│   │   ├── TransactionsView.swift
│   │   └── TransactionRow.swift
│   └── Analytics/
│       ├── SpendingView.swift
│       └── BudgetGauges.swift
├── Services/
│   ├── APIClient.swift
│   ├── AuthService.swift
│   └── SyncService.swift
├── Models/
│   ├── Plan.swift
│   ├── Transaction.swift
│   └── Category.swift
└── Shared/
    ├── Theme.swift
    └── Extensions/
```

## Getting Started

1. Open `LoweryLedger.xcodeproj` in Xcode
2. Set your API base URL in `Config.swift`
3. Run on simulator or device

## Requirements

- iOS 17.0+
- Xcode 15+

## Related

- [LoweryLedger Web](https://github.com/tslowery78/LoweryLedger) — Next.js web app
- [SideQuest Forge](https://sidequestforgestudio.com) — Studio website

## License

MIT
