# Testing and Quality Assurance

## 1. Testing principles
- Test business/date rules independently from UI and plugins.
- Use deterministic clocks in tests; avoid tests depending on the actual current date.
- Test on representative Android versions and screen sizes.
- Verify offline behavior.
- Never report a test as passed unless it was executed and passed.

## 2. Unit tests
Required coverage:
- Duration-to-expiry calculations.
- Month-end behavior.
- Leap-year and leap-day handling.
- Expiry inclusivity rule.
- Active/expiring/expired status.
- No-warranty and unknown states.
- Reminder offset generation.
- Invalid input validation.
- Search/filter/sort logic.
- Backup manifest and validation logic if included.
- Entitlement rules independent of billing plugin.

## 3. Widget tests
- Dashboard empty and populated states.
- Product list and filters.
- Add/edit form validation.
- Warranty mode switching.
- Expiry preview updates.
- Attachment list state.
- Settings and language switching.
- Permission-denied UI.
- Pro state UI.

## 4. Integration tests
- Create product -> restart app -> record remains.
- Add attachment -> restart app -> attachment remains accessible.
- Edit expiry -> old notifications cancelled and new ones scheduled.
- Delete product -> record, attachments and reminders cleaned up.
- Search/filter with a realistic dataset.
- Backup and restore if implemented.
- Airplane-mode core workflow.
- Purchase flow using official test environment only.

## 5. Manual QA checklist
- Fresh install.
- Upgrade from previous version if applicable.
- English and Bangla.
- Light/dark themes if supported.
- Small and large screen sizes.
- Long product names and Bangla wrapping.
- Denied camera/photo/notification permissions.
- Device low storage.
- Corrupt or unsupported attachment.
- App killed/restarted.
- Device reboot.
- Timezone change.
- Date boundary cases.
- Ad unavailable.
- Billing unavailable or pending.
- Accessibility and screen reader smoke test.

## 6. Release gates
Do not release until:
- No known data-loss issue.
- No critical crash in core flows.
- Database migration tests pass.
- Warranty/date calculations pass.
- Notification behavior and limitations are documented.
- Privacy policy and Play Data safety disclosures match implementation.
- Release build installs and runs.
