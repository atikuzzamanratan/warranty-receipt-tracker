# Software Requirements Specification (SRS)
## Warranty Keeper

**Version:** 1.0  
**Status:** Proposed baseline  
**Publisher:** Lokoj Tech  
**Platform:** Android first  
**Primary implementation baseline:** Flutter + Dart

## 1. Introduction

### 1.1 Purpose
This SRS defines the requirements for Warranty Keeper, a mobile application that helps users record purchased products, store receipt and warranty evidence locally, calculate warranty expiry dates, and receive reminders before coverage expires.

### 1.2 Product vision
Make it easy for individuals and households to know what they bought, where they bought it, what warranty coverage they have, and when that coverage ends.

### 1.3 Intended audience
- Product owner and business stakeholders
- UI/UX designers
- Flutter/mobile developers
- QA engineers
- Any AI or human coding agent implementing the product

### 1.4 Definitions
- **Product record:** A saved item purchased by the user.
- **Purchase date:** Date the user bought the product.
- **Warranty duration:** Length of warranty, represented in months or years, or as a manually entered expiry date.
- **Warranty expiry:** Last date of the recorded warranty period, based on the app's documented date rule.
- **Receipt attachment:** User-provided photo or document associated with a product.
- **Local notification:** Notification scheduled on the user's device without a backend.

## 2. Product scope

### 2.1 In scope for MVP
1. Add, edit, view and delete product records.
2. Store product name, category, brand, model, serial number (optional), seller/store and purchase details.
3. Enter warranty duration or a manually specified expiry date.
4. Calculate and display warranty expiry and remaining time.
5. Attach receipt and warranty-card images from camera or gallery, subject to platform permissions.
6. Schedule local reminders before expiry.
7. Search, sort and filter records.
8. Show active, expiring soon, expired and no-warranty/unknown statuses.
9. Support English and Bangla.
10. Store all core records locally and operate offline.
11. Offer local export/backup if approved for MVP; otherwise schedule it for a later release.
12. Support AdMob and optional one-time Pro entitlement, subject to final commercial decisions.

### 2.2 Out of scope for MVP
- User accounts and sign-in.
- Cloud synchronization or remote database.
- Automatic receipt OCR or AI extraction.
- Automatic warranty registration with manufacturers.
- Manufacturer service-center integrations.
- Online product price tracking.
- Shared family accounts or multi-device synchronization.
- Claims that the app validates authenticity or legal warranty eligibility.
- Automatic email/SMS/WhatsApp reminders.
- Subscription billing unless explicitly approved later.

## 3. User classes
- **Individual user:** Records household purchases and tracks warranty coverage.
- **Power user:** Maintains many products, attachments and custom reminders; may purchase Pro.
- **Guest/offline user:** Uses all essential record-management features without creating an account.

## 4. Functional requirements

### FR-01 — Onboarding
- The app shall provide a short introduction explaining product records, attachments and reminders.
- The app shall allow users to skip onboarding.
- The app shall not require account creation.
- Notification permission shall be requested in context, after explaining the benefit, not blindly on first launch.

### FR-02 — Product record creation
The user shall be able to create a product record with:
- Product name (required).
- Category (required; selectable from built-in categories, with an optional custom category if feasible).
- Brand (optional).
- Model (optional).
- Serial number (optional; sensitive enough to avoid unnecessary exposure).
- Purchase date (required).
- Purchase price and currency (optional).
- Seller/store name (optional).
- Seller contact details (optional).
- Warranty type/duration or explicit expiry date.
- Notes (optional).
- One or more receipt/warranty attachments, subject to storage limits and product tier.

Validation:
- Product name must not be blank.
- Purchase date must be a valid date and must not be after today unless the user explicitly records a future purchase/pre-order; decide whether future dates are supported and test consistently.
- If duration mode is selected, duration must be positive and use supported units.
- If manual expiry mode is selected, expiry must be a valid date.
- The app must not silently infer an expiry date when warranty terms are unclear.

### FR-03 — Warranty entry modes
The user shall be able to choose:
1. **Duration mode:** Enter a duration in months or years; app calculates expiry from purchase date.
2. **Manual expiry mode:** Enter the expiry date printed or confirmed by the seller/manufacturer.
3. **No warranty / unknown:** Record the product without an expiry date.

Date calculation rules:
- Define and document whether the calculated expiry date is inclusive.
- Add calendar months/years rather than approximating a month as 30 days or a year as 365 days.
- Handle month-end dates safely (e.g. adding one month to a date near the end of a month).
- Store dates in a consistent local-date representation; do not introduce timezone shifts into date-only values.
- The UI should explain that the recorded date is based on the user's entered warranty terms and does not verify manufacturer policy.

### FR-04 — Product record management
- Users shall view product details.
- Users shall edit any saved field.
- Users shall delete a record after confirmation.
- Deleting a record shall also remove its app-managed attachment files and scheduled notifications, unless the user cancels.
- Editing dates or reminder preferences shall reschedule notifications.

### FR-05 — Attachments
- Users shall attach receipt and warranty-card images using supported camera/gallery/file-picker flows.
- Attachments shall be copied into app-private storage rather than relying on unstable temporary picker paths.
- The app shall show attachment thumbnails and allow viewing/removal.
- The app shall handle denied permissions, unavailable camera, unsupported files, low storage and corrupt images gracefully.
- The app shall not transmit attachments to external services.
- Image compression/resizing may be used, but must preserve enough legibility for receipts.
- The app shall document accepted formats and reasonable file-size limits.

### FR-06 — Dashboard
The dashboard shall show:
- Total recorded products.
- Active warranties.
- Warranties expiring soon.
- Expired warranties.
- A short list of upcoming expiries.
- A clear action to add a product.
- Empty-state guidance for new users.

Counts must be calculated from local records and reflect current dates when the app resumes.

### FR-07 — Search, filter and sort
Users shall be able to:
- Search by product name, brand, model or seller.
- Filter by category and warranty status.
- Sort by purchase date, expiry date, product name and recently updated.
- Clear all filters easily.

### FR-08 — Warranty status
At minimum, support:
- Active.
- Expiring soon.
- Expired.
- No warranty.
- Unknown/not entered.

The default “expiring soon” window should be configurable in settings or set to a documented product default (proposed default: 30 days). Status must be derived from dates and must not be stored as a permanent value that becomes stale.

### FR-09 — Local reminders
- Users shall be able to enable/disable reminders per product.
- The app shall support a proposed default reminder schedule of 30, 7 and 1 day before expiry.
- Users shall be able to choose from supported reminder intervals in settings or per product.
- Reminders shall be scheduled locally.
- The app shall request notification permission when required by the Android version.
- The app shall handle permission denial and explain how to enable notifications in system settings.
- Notifications shall include a product name and expiry context, without exposing unnecessary sensitive details.
- Notifications shall be cancelled or rescheduled when a product is deleted or its expiry changes.
- The app shall reconcile/reschedule reminders after app updates, device reboot where supported, and relevant OS lifecycle events.
- The app shall not claim guaranteed exact-time delivery.

### FR-10 — Settings
Settings shall include:
- Language: System, English, Bangla.
- Theme: System, Light, Dark (if included in approved design).
- Default currency for optional price display.
- Reminder defaults.
- Expiring-soon threshold.
- Privacy information.
- About, support and app version.
- Pro status and restore purchase action where billing is enabled.

### FR-11 — Backup and export
**Recommended MVP decision:** Provide local backup/restore if time permits; otherwise make it a clearly defined post-MVP feature.

If implemented:
- Export records and metadata into a documented portable format.
- Include attachments in a packaged archive or a clearly specified folder structure.
- Use Android's Storage Access Framework or an equivalent safe user-mediated file flow.
- Validate backup structure before restore.
- Show a clear warning before restore if it will replace or merge data.
- Never silently overwrite existing records.
- Version the backup format to support future migrations.
- Do not upload backups to a remote service.

### FR-12 — Monetization
- Free tier and Pro entitlements shall be configurable through a central entitlement service.
- Ads shall not block essential actions or obscure important warranty information.
- Pro purchase shall be a one-time non-consumable purchase if supported and approved.
- Provide restore-purchases functionality.
- Handle pending, cancelled, failed, refunded and unavailable purchase states.
- Core offline functionality must remain usable if ads or billing services are unavailable.

### FR-13 — Localization
- All user-facing strings shall be localized.
- English and Bangla are required for MVP.
- Dates and numbers shall use locale-aware formatting.
- Do not concatenate translated fragments to form sentences.
- Category names, reminder text, validation messages and accessibility labels must be translated.
- Avoid hardcoded UI text.

## 5. Non-functional requirements

### NFR-01 — Offline operation
All product record, warranty calculation, search, filtering and local reminder-management features shall work without internet access, except services explicitly requiring network connectivity (ads and billing).

### NFR-02 — Performance
- Dashboard and list should load smoothly with at least 1,000 lightweight product records on a representative mid-range Android device.
- Image loading should be lazy and thumbnails should be cached locally.
- Avoid blocking the UI thread with image processing or large backup operations.

### NFR-03 — Reliability
- Persist changes safely.
- Handle app restarts without data loss.
- Reschedule notifications when needed.
- Database migrations must preserve user data.
- Use transactional operations for multi-step database updates where appropriate.

### NFR-04 — Privacy and security
- No account or server is required.
- Keep records and attachments in app-private storage.
- Do not log receipt content, serial numbers, seller contact information or other personal purchase details.
- Use secure platform APIs for file selection and sharing.
- Clearly disclose any third-party SDK data collection for ads and billing.

### NFR-05 — Accessibility
- Support scalable text and screen readers.
- Maintain sufficient contrast.
- Do not rely on color alone to communicate warranty status.
- Use touch targets appropriate for mobile use.
- Provide labels for icons and attachment actions.

### NFR-06 — Maintainability
- Separate UI, domain rules, persistence and platform integrations.
- Keep warranty/date calculations independently testable.
- Avoid unnecessary dependencies.
- Document key architectural decisions.

## 6. Acceptance criteria
The MVP is acceptable when:
1. A user can create, edit, view and delete a product record.
2. Warranty expiry is calculated correctly for month/year durations, including month-end edge cases.
3. Manual expiry and no-warranty modes work.
4. Attachments remain available after app restart.
5. Dashboard counts and statuses update correctly as dates change.
6. Search, filters and sorting work.
7. Reminders can be scheduled, changed and cancelled; permission denial is handled.
8. Core functionality works in airplane mode.
9. English and Bangla UI strings are complete.
10. Existing data survives app upgrades and schema migrations.
11. Automated tests cover domain rules and critical flows.
12. A release-mode Android build can be produced and installed.
