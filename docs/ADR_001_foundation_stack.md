# ADR 001 — Phase 1 foundation stack

**Status:** Accepted for Phase 1  
**Date:** 2026-12-14

## Context
Warranty Keeper is a greenfield Flutter Android app. Phase 1 must establish buildable foundations without product domain logic.

## Decision
- Framework: Flutter 3.47.x / Dart 3.13.x
- Application ID: `com.lokojtech.warrantykeeper`
- Kotlin/Android namespace remains `com.lokojtech.warranty_keeper` (from project scaffold)
- Local database: Drift + SQLite (`sqlite3_flutter_libs`), schema v1 meta stub
- Preferences: `shared_preferences`
- Routing: `go_router` with 4-tab `StatefulShellRoute`
- Localization: Flutter gen-l10n, English + Bangla ARB
- Theme: Material 3 light/dark + system mode

## Consequences
- Product/attachment tables arrive in Phase 3 via versioned Drift migrations
- Notifications, ads, billing, and backup packages are deferred
- Application ID should not change after Play Console / billing setup
