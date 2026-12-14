# Monetization Requirements

## 1. Commercial hypothesis
Proposed model: free app supported by non-intrusive banner advertising, with an optional one-time Pro purchase.

This is a hypothesis to validate, not a guaranteed revenue forecast.

## 2. Free tier — proposed
- Product records up to a configurable limit.
- Basic warranty tracking.
- Basic local reminders.
- A limited number of receipt/warranty attachments.
- Banner ads on appropriate non-critical screens.

The free tier must remain genuinely useful. Do not place ads on forms, notification permission prompts, critical error dialogs or purchase flows.

## 3. Pro tier — proposed
- Unlimited product records.
- Higher or unlimited attachment capacity subject to device storage.
- Advanced/custom reminder schedules.
- Local backup and restore.
- Remove advertisements.

Confirm final entitlements before implementation. Avoid gating users' ability to view or export their own essential data.

## 4. Purchase model
- One-time non-consumable purchase, if approved.
- Support purchase restoration.
- Handle pending, cancelled, failed, refunded and unavailable states.
- Clearly display whether Pro is active.
- Do not rely only on a locally stored boolean as proof of purchase.
- Use the platform billing library's supported entitlement verification flow.
- If the device is offline, handle cached entitlement state transparently and securely.

## 5. Advertising
- Use a maintained Google Mobile Ads integration.
- Use test ad IDs during development.
- Never click or encourage users to click ads.
- Follow current Google Play and AdMob policies.
- Obtain consent where required by applicable regulations and SDK requirements.
- Keep ads visually separate from app controls and content.

## 6. Pricing
Do not hardcode proposed prices in code or documents as final. Research local and international willingness to pay, competitor pricing, Play billing availability and taxes before launch.

## 7. Analytics
No analytics SDK is required for MVP. Add analytics only with explicit product-owner approval and an updated privacy/data-safety review.
