# UI/UX Requirements

## 1. Design direction
- Modern, minimal, trustworthy and practical.
- Designed for quick entry and retrieval, not complex inventory management.
- Use clear labels understandable to non-technical users.
- Use restrained colors and consistent spacing.
- Warranty states must include text/icon labels; color is supplementary only.

## 2. Main navigation
Recommended bottom navigation:
1. Home
2. My Products
3. Reminders
4. Settings

A prominent Add Product action should be available from Home and My Products. If the final information architecture favors fewer tabs, Reminders can be a dashboard section.

## 3. Screen requirements

### 3.1 Onboarding
- 2–3 concise slides maximum.
- Explain product records, receipt storage and expiry reminders.
- Skip option.
- Do not request notification permission until the user enables or creates a reminder.

### 3.2 Home dashboard
Display:
- Greeting or neutral app title.
- Summary cards: Total products, Active warranties, Expiring soon, Expired.
- Upcoming expiry list sorted by nearest date.
- Add Product call to action.
- Helpful empty state with a sample explanation, not fake saved data.

### 3.3 Product list
- Search field.
- Category/status filter.
- Sort control.
- Product rows/cards with name, brand/category, expiry date and status.
- Empty and no-results states.
- Efficient scrolling for large lists.

### 3.4 Add/Edit Product
Suggested form sections:
1. Product information: name, category, brand, model, serial number.
2. Purchase information: date, price/currency, seller/store.
3. Warranty: duration mode, manual expiry mode, no warranty/unknown.
4. Reminders: enabled toggle and reminder schedule.
5. Attachments: receipt and warranty-card images.
6. Notes.

UX rules:
- Clearly distinguish required and optional fields.
- Use date pickers.
- Show calculated expiry preview immediately when duration/date changes.
- Explain date calculation in plain language.
- Preserve entered data if attachment selection is cancelled.
- Avoid a very long single form where possible; use logical sections.

### 3.5 Product details
Display:
- Product name and image/attachment preview if present.
- Brand, model and serial number where entered.
- Purchase date, price and seller.
- Warranty type, duration and expiry.
- Remaining days or expired status.
- Attachments.
- Reminder status.
- Notes.
- Edit and delete actions.

### 3.6 Reminders
- Upcoming reminders sorted by date.
- Product name and expiry date.
- Permission status and a route to system settings when disabled.
- Empty state when no reminders exist.

### 3.7 Settings
- Language.
- Theme, if supported.
- Currency preference.
- Default reminder schedule.
- Expiring-soon threshold.
- Backup/restore if implemented.
- Pro and restore purchase.
- Privacy policy, support and app version.

## 4. Form and validation behavior
- Inline validation near the relevant field.
- Do not clear the form after validation errors.
- Confirm destructive deletion.
- Warn before leaving a form with unsaved changes.
- Use understandable error messages and provide a recovery action where possible.

## 5. Localization and accessibility
- English and Bangla.
- Avoid text embedded in images.
- Support dynamic text size.
- Screen-reader labels for icon-only controls.
- Adequate contrast in light and dark themes.
- Status labels must not depend on color alone.
- Test Bangla text wrapping on smaller devices.

## 6. Visual states to design
- First launch / empty dashboard.
- Dashboard with records.
- Empty product list.
- Search results and no results.
- Add/edit form with each warranty mode.
- Attachment picker and attachment preview.
- Active, expiring soon, expired, no-warranty and unknown states.
- Notification permission denied.
- Storage full or attachment failure.
- Pro purchase unavailable/failure/pending.
- Backup validation error, if backup is implemented.
