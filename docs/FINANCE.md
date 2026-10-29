# Farm finance

Selecting **Analytics** in the existing bottom navigation opens the new dashboard
directly. The intermediate feature-card menu has been removed. The original
bottom navigation and other app screens are preserved. Market Prices, Farm
Records, and Weather remain accessible from their existing Home/drawer entries.
Home's **Income Tracker** shortcut opens the income, buyer and sales workflow.
The **Cost Analysis** shortcut opens the cost planning screen directly. Both
screens use the existing app's available width, adapt to desktop and mobile,
and provide a back button to Home without a separate navigation bar.

Preview just the new dashboard with isolated, labeled demo data:

```powershell
flutter run -d chrome -t lib/analytics_preview.dart
```

Run the finance module independently of Firebase setup:

```powershell
flutter run -d chrome -t lib/finance_preview.dart
```

Start with **Explore demo** in an empty ledger, or add a **Harvest**, create a
buyer under **Buyers**, then **Add sale** from Income. Demo data never overwrites
an existing ledger. Clear demo before entering real records.

## Working features

- Buyer creation/editing, preferred crops, exclusive payment terms, notes and
  contact import from an exported `.vcf` file.
- Sales linked to a buyer and harvest, quantity validation, automatic totals,
  date/time, payment methods, Paid/Pending/Credit status, drafts and sale editing.
  Pending sales can be marked paid from transaction details or reminders.
- Month selection, paid earnings, receivables, weekly charts, transaction history,
  buyer rankings and CSV export. Drafts do not consume harvests or affect reports.
- Analytics period filters, harvest trends, revenue, recorded costs, profit, ROI,
  crop rankings, local insights and PDF export.
- Editable cost assumptions, projected revenue, five-month profit forecast,
  observed plant/loss/health values, payment reminders and a PDF cost plan.
- Manual entry of harvests and expenses. **Import farm records** imports the
  current account's locally cached kg harvests and LKR costs, avoiding duplicates.

## Data and integration boundaries

The ledger is persisted locally with an account-specific SharedPreferences key.
It does not sync buyers or sales to Firestore. The standalone preview uses its
own local ledger. Cloud synchronization requires a separately agreed schema and
tested access rules.

Revenue includes finalized sales; paid income excludes pending and credit sales.
Analytics uses actual recorded expenses. Cost Analysis uses plan assumptions,
which are separate from actual spending. All finance amounts are LKR; imported
ETB records are excluded rather than treated as rupees.

The forecast distributes revenue across five months (12%, 8%, 19%, 27%, 34%)
and costs equally. Red bars represent projected losses. This is an estimate,
not a prediction from a trained model.

The health score is an optional user-recorded observation from 0 to 10. Insights
are calculated from the ledger and do not call a remote AI model. In the main
Analytics tab the AI navigation opens the existing crop assistant. In the
standalone preview it opens a local ledger summary. Designer navigation opens
cost planning; Calendar shows sales and harvest counts for a selected date.

## Verification

```powershell
flutter test test/features/finance test/features/market_prices
```

Rendering tests write five review images under `build/finance-review/`.
