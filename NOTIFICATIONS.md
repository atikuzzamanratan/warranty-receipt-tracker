# Local Notification Requirements

## 1. Purpose
Notify users before a recorded warranty expiry date so they have time to locate the receipt or contact the seller.

## 2. Default behavior
Proposed default offsets:
- 30 days before expiry.
- 7 days before expiry.
- 1 day before expiry.

These are product defaults to confirm, not fixed assumptions. Users should be able to disable reminders and choose supported offsets.

## 3. Scheduling rules
- Do not schedule a reminder for a date/time already in the past.
- Do not schedule reminders for no-warranty or unknown-expiry records.
- Use the user's local timezone and a configurable local notification time.
- Reschedule after expiry date, reminder settings, timezone or relevant app configuration changes.
- Cancel all pending reminders for a product when deleted or reminders are disabled.
- Use stable unique notification identifiers.
- On app launch/resume and supported reboot/update events, reconcile scheduled notifications against database state.

## 4. Permissions
- Explain the value before requesting notification permission.
- Handle permission granted, denied, permanently denied and not-yet-requested states.
- If denied, keep in-app expiry status visible.
- Provide instructions/link to system notification settings when appropriate.
- Follow Android version-specific requirements, including exact alarm behavior only if the chosen implementation truly needs it.

## 5. Reliability and user communication
Android may defer or suppress notifications due to user settings, battery management, device vendor behavior, permission state or OS restrictions. The app must not promise guaranteed exact-time delivery.

## 6. Notification content
Example:
- Title: `Warranty ending soon`
- Body: `Your [Product name] warranty expires in 7 days.`
Use localized templates. Avoid including serial numbers, receipt details or other sensitive data.

## 7. Testing
Test:
- Every configured offset.
- Expiry dates near today.
- Past offsets.
- Leap day and month-end dates.
- Permission denied and later granted.
- Editing expiry date.
- Deleting product.
- Reboot/restart reconciliation where supported.
- Timezone and daylight-saving changes where applicable.
