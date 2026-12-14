# Security and Privacy Requirements

## 1. Data handling
Warranty Keeper stores purchase records and attachments locally in app-private storage. No server upload is part of the MVP.

Potentially sensitive fields include serial numbers, seller phone numbers, addresses, receipts and purchase prices. Collect only fields that are useful and optional where possible.

## 2. Storage
- Store structured data in the app's private database.
- Store attachments in app-private files.
- Do not store sensitive attachments in public shared folders by default.
- Use platform-supported file pickers and scoped storage.
- Handle temporary files and cleanup safely.
- Consider encryption at rest only after assessing threat model, key management, performance and backup implications; do not claim encryption unless implemented and verified.

## 3. Permissions
- Request only permissions required for a user-initiated feature.
- Prefer system photo picker/document picker over broad storage access.
- Request camera permission only when user chooses to capture a photo.
- Request notification permission in context.
- Explain why permissions are needed.

## 4. Logging
Never log:
- Receipt or warranty-card images or OCR text.
- Serial numbers.
- Seller phone numbers or addresses.
- Purchase notes.
- Billing purchase tokens or secrets.

## 5. Third-party SDKs
Ads and billing SDKs may collect data under their own policies. Before release:
- Review current SDK data practices.
- Complete Google Play Data safety disclosures accurately.
- Link a privacy policy.
- Do not state that the app collects no data if an SDK collects data.

## 6. Backup and sharing
- Sharing/export must be initiated by the user.
- Show a clear confirmation before creating a backup.
- Explain that exported files may contain personal purchase information.
- Do not automatically upload backups.
- Use safe archive extraction and validate file paths.

## 7. Privacy policy topics
The public privacy policy should explain:
- Data stored locally.
- Whether any data leaves the device through ads/billing SDKs.
- Permissions and their purpose.
- User control over deletion and backups.
- Support contact.
- Retention and deletion behavior.
Do not publish a generic policy that conflicts with actual SDK behavior.
