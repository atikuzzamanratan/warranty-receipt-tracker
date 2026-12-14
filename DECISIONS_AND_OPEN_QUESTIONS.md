# Product Decisions and Open Questions

This document tracks decisions that must be confirmed by the product owner. Do not invent answers.

| Topic | Proposed baseline | Status |
|---|---|---|
| Working name | Warranty Keeper | Confirmed for development |
| Publisher | Lokoj Tech | Confirmed from project context |
| Platform | Android first | Confirmed for Phase 1 |
| Framework | Flutter + Dart | Confirmed (3.47.7 / 3.13.5) |
| Languages | English + Bangla | Confirmed scaffolding |
| Backend | None in MVP | Proposed |
| Login | None in MVP | Proposed |
| Local database | Drift + SQLite | Confirmed for Phase 1 |
| Attachment storage | App-private files | Recommended |
| Reminder offsets | 30, 7 and 1 days | Proposed |
| Expiring-soon threshold | 30 days | Proposed |
| Default notification time | Local 09:00; configurable in Settings | Temporary baseline for Phase 6–7 |
| Default currency | BDT (settings-selectable) | Temporary baseline for Phase 7 |
| Support email | support@lokojtech.com (copy-only in Settings) | Temporary baseline for Phase 7 |
| Warranty duration units | Months and years | Proposed |
| Expiry date inclusivity | Expiry day is still Active (inclusive); Expired starts the next calendar day | Temporary baseline for Phase 2 |
| Month-end arithmetic | Calendar months/years; clamp to last day of target month (e.g. Jan 31 + 1m → Feb 28/29) | Temporary baseline for Phase 2 |
| Free record limit | 25 (temporary) | Temporary baseline for Phase 8 |
| Free attachment limit | 5 per product (temporary) | Temporary baseline for Phase 8 |
| Pro price | Shown by Play; not hardcoded | Temporary baseline for Phase 8 |
| Pro product ID | `com.lokojtech.warrantykeeper.pro` | Temporary baseline for Phase 8 |
| Pro entitlements | Unlimited records/attachments, no ads; backup still Phase 9 | Temporary baseline for Phase 8 |
| Ads | AdMob test banner on Home + My stuff only | Temporary baseline for Phase 8 |
| Backup/restore | Local `.wkbackup` zip export/import (merge or replace); available to Free + Pro for data ownership | Temporary baseline for Phase 9 |
| Minimum Android version | Verify current Flutter/plugin and Play requirements | Open |
| Package/application ID | `com.lokojtech.warrantykeeper` | Confirmed for development; reconfirm before Play |

## Decisions required before implementation
1. Confirm final app name.
2. Confirm whether backup/restore is required in MVP.
3. Confirm reminder offsets and notification time.
4. Confirm free and Pro limits/entitlements.
5. Confirm minimum supported Android version.
6. Confirm whether product price and seller contact fields are needed in first release.

## Change log
Add dated entries whenever a decision changes. Update all affected documents together.

### 2026-12-14 — Phase 9 backup + item share
- Local backup format: zip `.wkbackup` with `manifest.json`, `products.json`, `settings.json`, and `attachments/`.
- Export and restore (merge or replace) available to Free and Pro so users can keep their own data.
- Item share: system share sheet with a plain-text product summary (mail/social apps).

### 2026-12-14 — Phase 1 foundation baselines
- Application ID set to `com.lokojtech.warrantykeeper` for development (still confirm before Play release).
- Navigation: 4 tabs (Home, My Products, Reminders, Settings).
- Theme: System / Light / Dark scaffolding included.
- Local database: Drift + SQLite; schema version 1 (meta stub only).
- Routing: go_router.
- Preferences: shared_preferences.
- Remaining commercial and warranty-date rules still open for later phases.

### 2026-12-14 — Phase 8 monetization
- AdMob sample app/banner IDs for development; banners only on Home and My stuff; hidden for Pro / load failure.
- Play Billing via `in_app_purchase`; Pro non-consumable id `com.lokojtech.warrantykeeper.pro` (must exist in Play Console before release).
- Entitlement cache for offline; purchase/restore still refreshes from billing when available.
- Temporary free limits: 25 products, 5 attachments/product — confirm before launch.
- UMP/consent and production AdMob/Play IDs still required before store release.
- Backup remains Pro-oriented but implementation stays Phase 9.

### 2026-12-14 — Phase 7 settings + localization
- Settings: language, theme, default currency, expiring-soon window, reminder time, default reminder offsets, privacy/about/support, version.
- Privacy/about are in-app localized screens (no public policy URL yet).
- Support uses copy-to-clipboard for `support@lokojtech.com` until a public contact is confirmed.
- Pro / billing and backup remain deferred (Phases 8–9).

### 2026-12-14 — Phase 6 reminders
- Local notifications via `flutter_local_notifications` + `timezone` / `flutter_timezone`.
- Default fire time **09:00 local**; offsets remain 30/7/1 (still open for product confirmation).
- Android schedule mode: `inexactAllowWhileIdle` (no exact-alarm permission).
- Education UI before permission request; reconcile on launch/resume + boot receivers in manifest.
- Notification title/body localized at schedule time (EN + Banglish BN).

### 2026-12-14 — Phase 5 attachments + copy tone
- Attachments: `image_picker` + app-private copy via `AttachmentStore` (max 10MB); delete cleans DB rows and files.
- Camera permission declared; gallery uses system picker where available.
- EN/BN strings rewritten for everyday speech; BN uses natural Banglish (Save, Reminder, Warranty, Settings, receipt, etc.) rather than literal translation.

### 2026-12-14 — Phase 4 core UI
- Wired dashboard, product list (search/filter/sort), add/edit form, and details to Drift repository.
- Status chips use text + icon (color supplementary only).
- Domain type renamed to `ProductCategory` to avoid Flutter `Category` annotation clash.
- Attachments UI deferred to Phase 5; reminders scheduling UI deferred to Phase 6.

### 2026-12-14 — Phase 3 persistence
- Schema version bumped to **2** (categories, products, attachments).
- Built-in categories seeded from PRODUCT_SCOPE (stable IDs + localization keys).
- Duration source-of-truth: purchase date + duration; expiry ISO also stored for indexing and recalculated on write/read for duration mode.
- Attachment **files** still out of scope (metadata + relative paths only; file IO in Phase 5).
- Added `uuid` for stable entity IDs.

### 2026-12-14 — Phase 2 warranty date baselines (temporary)
- Expiry inclusivity: coverage includes the expiry calendar day (`Active` on that day; `Expired` from the next day).
- Month-end: add calendar months/years; if the day-of-month is missing, clamp to the last day of the target month.
- Future purchase dates: allowed by the domain (pre-order); callers may still warn in UI later.
- Expiring-soon default threshold used in status helper: 30 days (settings may override later).
- Product owner may revise these rules; update tests and this log together if changed.
