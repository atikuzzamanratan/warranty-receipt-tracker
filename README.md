# Warranty Keeper — Project Documentation

## Purpose
Warranty Keeper is an offline-first Android application that helps people organize purchased products, retain receipt/warranty evidence, and track warranty expiry dates with local reminders.

These documents are **coding-agent neutral**. They can be used with OpenCode, Claude Code, Cursor, Codex, Gemini CLI, GitHub Copilot, or another development agent. They describe product requirements and engineering expectations without depending on a particular agent, IDE, prompt format, or orchestration tool.

## Product baseline
- Product name: Warranty Keeper (working name; validate trademark and Play Store availability before release).
- Publisher: Lokoj Tech.
- Initial platform: Android.
- Framework: Flutter and Dart.
- Target users: Consumers in Bangladesh and international markets.
- Languages: English and Bangla.
- Default locale/currency: Bangladesh / BDT where currency display is needed.
- Architecture: Offline-first; no mandatory account, backend, cloud sync, or remote database.
- Monetization: AdMob banner ads plus an optional one-time Pro purchase, subject to policy and market validation.
- Local data: Product records, warranty details, receipt images, reminders, and settings remain on device.
- Connectivity: Core product management and reminders must work offline. Ads and purchase verification may require connectivity.

## Document index
| Document | Purpose |
|---|---|
| `SRS.md` | Functional and non-functional requirements |
| `PRODUCT_SCOPE.md` | MVP scope, exclusions, user stories and release boundaries |
| `UI_UX.md` | Navigation, screens, interaction and accessibility requirements |
| `ARCHITECTURE.md` | Technology-neutral architecture guidance with Flutter baseline |
| `DATA_MODEL.md` | Entities, fields, relationships and storage expectations |
| `NOTIFICATIONS.md` | Reminder rules, scheduling, permissions and reliability |
| `SECURITY_PRIVACY.md` | Local privacy, file handling, backup and data safety |
| `MONETIZATION.md` | Free/Pro model, ads and purchase expectations |
| `TESTING_QA.md` | Test strategy and acceptance criteria |
| `RELEASE.md` | Android build, Play Store and release checklist |
| `IMPLEMENTATION_PLAN.md` | Phased delivery plan |
| `CODING_AGENT_GUIDE.md` | Instructions usable by any coding agent |

## How to use this pack
1. Place these files in the root of the project repository, preferably under a `docs/` folder (keep `CODING_AGENT_GUIDE.md` and `README.md` discoverable at the root if your agent uses repository guidance files).
2. Ask your chosen coding agent to inspect the existing repository and report its current state before editing.
3. Have it propose a technology and implementation plan consistent with these requirements.
4. Approve the plan before allowing source-code changes.
5. Implement one phase at a time and run the required tests after each phase.

## Decisions that must be confirmed before implementation
- Final app name and application ID/package name.
- Free-tier record limit and Pro price/entitlement.
- Exact reminder schedule and whether users can customize it.
- Whether image attachments are stored as copied files in app-private storage (recommended).
- Minimum Android version and supported device range.
- Whether local file backup/restore is included in MVP or a later release.

## Important product rules
- Never promise that a reminder will fire at an exact time on every Android device. Explain notification permission and OS battery/background restrictions where relevant.
- Do not upload receipts or personal purchase data to a server in this offline-first version.
- Do not delete user records or images during migrations.
- Never use product images or logos without appropriate rights; user-supplied receipt/product photos are private user data.
- Do not claim a receipt is legally sufficient proof of purchase; requirements vary by seller and jurisdiction.
