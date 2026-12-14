# Product Scope and MVP Definition

## 1. Product proposition
Warranty Keeper is a personal purchase organizer and warranty reminder. It is not a warranty provider, manufacturer portal, accounting tool or cloud document vault.

## 2. Primary user problem
People often lose receipts, forget purchase dates, cannot quickly find warranty details, or remember warranty expiry only after a product fails.

## 3. Value proposition
- Keep product purchase information in one place.
- Keep receipt and warranty-card evidence accessible.
- See which warranties are active, expiring soon or expired.
- Receive advance local reminders.

## 4. MVP feature priorities

### P0 — Must have
- Product add/edit/view/delete.
- Product name, category and purchase date.
- Warranty duration and manual expiry modes.
- No-warranty/unknown state.
- Expiry calculation and status.
- Local database persistence.
- Dashboard and product list.
- Search and basic filters.
- English and Bangla.
- Local notifications with permission handling.
- Basic settings.
- Unit and widget tests for critical functionality.

### P1 — Should have
- Receipt/warranty photo attachments.
- Multiple attachments per product.
- Sorting options.
- Dark mode.
- Local backup and restore.
- Custom categories.
- Pro entitlement and ad integration, after core app quality is proven.

### P2 — Later
- OCR to extract receipt fields (on-device preferred if feasible).
- Product warranty registration links.
- Manufacturer/service-center directory.
- Household sharing or sync (requires a separate privacy/backend decision).
- Web companion.
- Additional export formats.

## 5. Suggested categories
- Mobile phones
- Computers and laptops
- TVs and home entertainment
- Home appliances
- Kitchen appliances
- Furniture
- Vehicles and accessories
- Tools and equipment
- Fashion and accessories
- Other

Categories must be localizable and users should be able to select Other. Custom categories can be added if implementation cost is reasonable.

## 6. User stories
- As a user, I want to add a product so I can remember when and where I bought it.
- As a user, I want to enter warranty duration or expiry date so the app can track coverage.
- As a user, I want to attach a receipt photo so I can find proof of purchase later.
- As a user, I want a reminder before warranty expiry so I have time to contact the seller.
- As a user, I want to search for a product so I can find its details quickly.
- As a user, I want to see expired and active warranties separately.
- As a user, I want to use the app without an account or internet connection.
- As a user, I want to export my records so I can keep a personal backup (if included in the release).

## 7. Key product decisions
- No backend in MVP.
- No login in MVP.
- No cloud sync in MVP.
- Product records and attachments are local.
- Reminder delivery depends on Android permissions and OS behavior.
- User-entered warranty data is informational and not independently verified.

## 8. Monetization hypothesis
Potential model:
- Free: basic record limit, basic reminders, limited attachment capacity, banner ad.
- Pro: unlimited records, more attachments, advanced reminder controls, export/backup, no ads.

Do not finalize record limits, prices or feature gating until competitor and user research is completed. Avoid making the free tier so restrictive that the app is not useful.
