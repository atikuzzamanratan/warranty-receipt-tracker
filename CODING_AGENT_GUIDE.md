# Coding Agent Guide — Agent-Neutral

## 1. Role - DONE
Act as a senior Flutter engineer, mobile application architect and QA engineer. Implement Warranty Keeper according to this documentation and the approved project decisions.

This guide is intentionally independent of any specific coding agent, IDE, model, prompt syntax or automation framework.

## 2. Source of truth - DONE
Read these documents before implementation:
1. `README.md`
2. `SRS.md`
3. `PRODUCT_SCOPE.md`
4. `ARCHITECTURE.md`
5. `DATA_MODEL.md`
6. `NOTIFICATIONS.md`
7. `SECURITY_PRIVACY.md`
8. `MONETIZATION.md`
9. `UI_UX.md`
10. `TESTING_QA.md`
11. `IMPLEMENTATION_PLAN.md`
12. `RELEASE.md`

If documents conflict, do not guess. Identify the conflict and ask the product owner to decide. Record approved changes in the relevant documents.

## 3. Mandatory workflow
### First task: inspect only - DONE
Before editing:
- Inspect repository structure and current Git status.
- Identify framework/language versions and current dependencies.
- Identify existing architecture, screens, persistence, tests and build configuration.
- Identify existing user data and migration risks.
- Compare implementation with this specification.
- Report missing information, risks and proposed changes.

Do not modify code during this first inspection.

### After approval
- Implement one phase at a time using `IMPLEMENTATION_PLAN.md`.
- Prefer small, reviewable changes.
- Preserve working code and existing user data.
- Ask before introducing major dependencies or changing architecture.
- Run relevant tests after each meaningful change.
- Stop at each phase boundary and report results.

## 4. Engineering rules
- Keep core warranty calculations independent of Flutter widgets and plugins.
- Treat purchase/expiry as calendar dates, not timezone-sensitive instants.
- Use calendar arithmetic for month/year durations.
- Define month-end and inclusive-expiry behavior and test it.
- Use safe, versioned database migrations.
- Keep attachments in app-private storage.
- Handle notification permission denial gracefully.
- Keep core workflows offline.
- Localize all user-facing strings in English and Bangla.
- Do not hardcode rates, prices, reminder claims or purchase entitlement assumptions.
- Avoid unnecessary dependencies.
- Do not log personal purchase data or receipt contents.
- Never claim tests, builds or manual checks passed unless actually executed.

## 5. Change management
Before a change that affects schema, navigation, data format, monetization or app identity:
- Explain the impact.
- Identify migration or compatibility risks.
- Propose a safe approach.
- Wait for approval if the change is significant.

Never silently:
- Delete user data.
- Replace the database.
- Remove a feature.
- Change package/application ID.
- Change billing products.
- Publish a release.
- Commit or push to remote Git.

## 6. Definition of done
A phase is complete only when:
- Its acceptance criteria are met.
- Code is formatted.
- Static analysis has been run.
- Relevant automated tests have been run.
- Known issues are listed.
- Documentation is updated.
- No unrelated changes are included.

## 7. Required reporting format
At the end of each phase, report:
1. Summary of work.
2. Files created/modified/deleted.
3. Architecture or dependency decisions.
4. Commands executed.
5. Test/build results (actual results only).
6. Known issues and risks.
7. Next phase proposal.
8. Whether product-owner approval is required.

## 8. First prompt to use with any coding agent
```text
Read CODING_AGENT_GUIDE.md and all project documentation.

This is an inspection-only task. Do not edit, create, delete, format or migrate any source files.

Inspect the existing repository, current Git status, framework versions, dependencies, architecture, screens, local storage, notification setup, monetization setup and tests.

Compare the current project with the Warranty Keeper requirements. Identify:
- What already exists.
- What is missing.
- What conflicts with the specification.
- Data-loss and migration risks.
- Dependencies that need compatibility verification.
- Open product decisions.

Return a phased implementation proposal with affected files/modules, test plan and risks. Do not begin implementation until I approve the proposal.
```

## 9. Follow-up implementation prompt
```text
I approve the implementation plan. Implement only the next approved phase from IMPLEMENTATION_PLAN.md.

Follow CODING_AGENT_GUIDE.md and the SRS. Make the smallest safe changes, preserve existing data and functionality, and do not start later phases.

Run formatting, static analysis and relevant tests. Report files changed, commands run, actual results, known issues and the next proposed phase. Stop and wait for approval.
```
