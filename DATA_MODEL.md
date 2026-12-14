# Data Model and Local Storage

## 1. Principles
- Local-first; no remote data store in MVP.
- Use stable IDs (UUID or collision-safe generated IDs).
- Store dates as date-only values.
- Avoid storing derived warranty status as authoritative data.
- Keep attachment files separate from relational records.
- Version database schema and backup format.

## 2. Product entity

| Field | Type | Required | Notes |
|---|---|---:|---|
| id | string/UUID | Yes | Stable primary key |
| name | string | Yes | Product name |
| categoryId | string | Yes | Built-in or custom category |
| brand | string | No | |
| model | string | No | |
| serialNumber | string | No | Avoid logging |
| purchaseDate | date-only | Yes | ISO date or equivalent |
| purchasePriceMinor | integer | No | Store monetary amount in minor units where practical |
| currencyCode | string | No | ISO 4217 code when supported |
| sellerName | string | No | |
| sellerPhone | string | No | Optional personal data |
| sellerAddress | string | No | Optional |
| warrantyMode | enum | Yes | duration, manualExpiry, none, unknown |
| warrantyMonths | integer | Conditional | Positive integer for duration mode |
| warrantyExpiryDate | date-only | Conditional | For manual expiry or calculated value; distinguish source |
| warrantyNotes | string | No | Terms/conditions entered by user |
| notes | string | No | |
| reminderEnabled | boolean | Yes | Default based on product settings |
| createdAt | timestamp | Yes | Audit field |
| updatedAt | timestamp | Yes | Audit field |

For duration mode, storing both the duration and a derived expiry may be useful for display/performance, but the source-of-truth must be explicit. Prefer recalculating from purchase date + duration when reading or ensure both values are updated atomically.

## 3. Attachment entity

| Field | Type | Required | Notes |
|---|---|---:|---|
| id | string/UUID | Yes | |
| productId | string/UUID | Yes | Foreign key |
| kind | enum | Yes | receipt, warrantyCard, productPhoto, other |
| relativePath | string | Yes | App-private relative path |
| mimeType | string | Yes | |
| fileSizeBytes | integer | Yes | |
| displayName | string | No | |
| createdAt | timestamp | Yes | |

On product deletion, remove related attachment files safely. Handle orphaned files during maintenance/reconciliation.

## 4. Category entity
- id
- localizedNameKey or localized display names
- isBuiltIn
- sortOrder
- createdAt

If custom categories are not in MVP, use a stable enum/key set and localize in the app.

## 5. Reminder preference entity
Can be stored per product or in settings:
- id
- productId (nullable for defaults)
- enabled
- daysBeforeExpiry (e.g. 30, 7, 1)
- notificationTimeLocal
- createdAt
- updatedAt

## 6. App settings
- selectedLanguage: system/en/bn
- themeMode: system/light/dark
- defaultCurrencyCode
- expiringSoonDays
- defaultReminderOffsets
- onboardingCompleted
- proEntitlementCache (non-authoritative; billing provider remains authoritative)

## 7. Indexes
Consider indexes for:
- purchaseDate
- warrantyExpiryDate
- categoryId
- updatedAt
- name/brand search if dataset size requires it

## 8. Migrations
- Increment schema version for every schema change.
- Write migration tests from each supported previous version.
- Preserve records, attachments and user settings.
- Back up or safely stage data before destructive transformations.
- Do not drop old columns/tables until data has been migrated and verified.
- Keep stable IDs when changing calculator/record structure.
- If a migration cannot safely preserve a record, retain the original data and report a recoverable error rather than deleting it.

## 9. Backup format (if implemented)
Recommended archive:
```text
warranty-keeper-backup/
  manifest.json
  products.json
  categories.json
  settings.json
  attachments/
    <attachment-id>.<extension>
```
Manifest should include:
- formatVersion
- appVersion
- exportTimestamp
- recordCount
- attachmentCount

Validate paths to prevent path traversal. Validate file sizes and types. Restore should support merge or replace with explicit user choice.
