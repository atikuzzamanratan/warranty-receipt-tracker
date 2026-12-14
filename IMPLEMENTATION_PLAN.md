# Implementation Plan

## Phase 0 — Repository and requirements inspection
Deliverables:
- Existing project inventory.
- Current architecture and dependency review.
- Confirmed product decisions and open questions.
- Risk register.
- Approved implementation plan.

Do not edit code during initial inspection.

## Phase 1 — Project foundation
- Confirm Flutter/Dart versions and Android configuration.
- Establish app theme, localization and navigation.
- Establish database and migration strategy.
- Add test infrastructure.

Exit criteria: app builds; foundation tests pass.

## Phase 2 — Warranty domain logic
- Implement date-only model and calendar arithmetic.
- Implement warranty modes and status calculation.
- Implement validation.
- Add unit tests for month-end, leap-year and expiry boundaries.

Exit criteria: domain logic fully tested without UI/plugin dependency.

## Phase 3 — Product data and persistence
- Implement product/category/attachment models.
- Implement repositories and database.
- Implement create/read/update/delete.
- Add migration tests.

Exit criteria: records persist across restart and migrations preserve data.

## Phase 4 — Core UI
- Dashboard.
- Product list, search, filters and sort.
- Add/edit form.
- Product details.
- Empty/error/loading states.

Exit criteria: core workflows work with local data.

## Phase 5 — Attachments
- Camera/gallery/file picker.
- Copy to app-private storage.
- Preview, remove and cleanup.
- Storage/error handling.

Exit criteria: attachments survive restart and delete safely.

## Phase 6 — Reminders
- Permission education and request.
- Schedule/cancel/reschedule.
- Reconciliation on app lifecycle/reboot where supported.
- Localized notification content.

Exit criteria: reminder tests and device QA pass.

## Phase 7 — Settings and localization
- English and Bangla.
- Theme and currency settings if approved.
- Reminder preferences.
- Privacy/about/support screens.

Exit criteria: no untranslated user-facing strings in supported languages.

## Phase 8 — Monetization
Only after product quality is stable:
- Integrate AdMob test ads.
- Implement Pro entitlement and Play Billing.
- Restore purchases.
- Verify policy and consent requirements.

Exit criteria: test ad and billing flows pass; app remains usable when unavailable.

## Phase 9 — Backup/export
Implement only if approved for MVP:
- Versioned backup format.
- Export and restore.
- Validation and safe merge/replace.
- Tests for corrupt and incompatible backups.

## Phase 10 — QA and release
- Full regression.
- Accessibility and device testing.
- Privacy/Data safety review.
- AAB build and internal testing.
- Store listing preparation.

## Agent execution rules
- Work one phase at a time.
- Before each phase, summarize intended changes.
- Do not rewrite the entire project.
- Do not remove existing features without explicit approval.
- Run formatter, analyzer and relevant tests after each phase.
- Report exact commands and actual results.
- Stop at phase boundaries and wait for approval.
- Do not commit, push or publish unless explicitly requested.
