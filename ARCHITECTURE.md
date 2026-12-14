# Architecture and Technical Design

## 1. Goals
- Offline-first.
- Small, maintainable codebase.
- Independently testable warranty/date logic.
- Safe local persistence and attachment management.
- Clear boundaries around notifications, ads and billing.
- Avoid agent-specific assumptions.

## 2. Recommended baseline
- Language/framework: Dart + Flutter.
- Local relational storage: SQLite through a maintained Flutter data layer (e.g. Drift or another well-supported option).
- Preferences: lightweight local key-value storage.
- State management and routing: choose based on repository conventions; for a new project, use a consistent, maintained approach and document the decision.
- Notifications: a maintained local-notification package compatible with supported Android versions.
- Attachments: Android image picker/camera/file APIs; copy selected files to app-private storage.
- Ads: Google Mobile Ads SDK/plugin, only after core functionality is stable.
- Billing: Google Play Billing integration through a maintained Flutter package, only after entitlement rules are finalized.
- Localization: Flutter localization with ARB files or an equivalent maintainable approach.

These are recommendations, not hard requirements. A coding agent must inspect the repository and verify current package compatibility before adding dependencies.

## 3. Suggested feature-first structure
```text
lib/
  app/
    app.dart
    router/
    theme/
    localization/
  core/
    database/
    errors/
    files/
    notifications/
    monetization/
    utils/
  features/
    dashboard/
      data/
      domain/
      presentation/
    products/
      data/
      domain/
      presentation/
    warranties/
      domain/
      presentation/
    reminders/
      data/
      domain/
      presentation/
    settings/
      data/
      domain/
      presentation/
```

The exact structure may differ, but UI, domain rules, persistence and platform integrations must remain separated.

## 4. Domain layer
Core entities:
- Product
- WarrantyDetails
- Attachment
- ReminderPreference
- AppSettings

Core use cases:
- CreateProduct
- UpdateProduct
- DeleteProduct
- GetProduct
- ListProducts
- SearchProducts
- CalculateWarrantyExpiry
- DetermineWarrantyStatus
- ScheduleProductReminders
- CancelProductReminders
- ExportBackup / RestoreBackup (if included)

Warranty date logic must not depend on widgets, database APIs or notification plugins.

## 5. Data layer
- Use a local database for structured records.
- Store attachment bytes as app-private files; store relative paths and metadata in the database.
- Use transactions for record and attachment metadata updates.
- Keep schema migrations versioned and tested.
- Use repository interfaces if they improve testability; avoid abstraction for its own sake.

## 6. Date-only handling
Purchase and expiry dates are calendar dates, not instants.
- Avoid serializing date-only values as local midnight UTC timestamps if that can shift the date across timezones.
- Store normalized date components or ISO `YYYY-MM-DD`.
- Use calendar arithmetic for months and years.
- Define month-end behavior and expiry inclusivity once, then test it.

## 7. Notification boundary
Expose a small service interface for:
- Permission status/request.
- Schedule one or more reminders for a product.
- Cancel reminders for a product.
- Reconcile all reminders from database records.

Keep notification IDs stable and deterministic or persist a stable mapping. Do not derive IDs from mutable fields without a collision-safe strategy.

## 8. Monetization boundary
Ads and billing must be optional integrations behind services. The app must remain usable if SDK initialization fails, network is absent, or billing is unavailable.

## 9. Error handling and observability
- Present actionable, localized user messages.
- Log technical errors without logging receipt content, serial numbers or personal purchase details.
- Never log secrets or purchase tokens.
- Avoid silent failure for save, attachment copy, backup or reminder scheduling.

## 10. Dependency policy
- Check package maintenance, Android compatibility, license and privacy implications.
- Pin compatible versions using the package manager's lockfile.
- Do not add a package for functionality already supported by the platform or existing project.
- Record important choices in a short architecture decision log.
