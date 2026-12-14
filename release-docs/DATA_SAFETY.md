# Google Play Data safety — helper notes

Fill the Play Console form from **actual** app + SDK behavior. Review AdMob and Play Billing disclosures before submit. This file is a checklist, not a legal opinion.

## App-collected / app-stored data (MVP)

| Data type (examples) | Collected by app? | Shared off device by app? | Notes |
|---|---|---|---|
| Purchase records, notes, serials, seller contacts | Stored locally | Only if user exports backup or uses Share | No account, no cloud sync in MVP |
| Receipt / warranty photos | Stored in app-private files | Only if user exports backup | User-initiated |
| Notification permission | OS permission | N/A | Local reminders only |
| Camera / photos | Via system picker / camera when user adds attachment | Not uploaded by app | |

## Third-party SDKs (may process data under their policies)

| SDK | When | Typical purpose |
|---|---|---|
| Google Mobile Ads (AdMob) | Free plan; banners on Home / My stuff | Advertising |
| Google Play Billing | Pro purchase / restore | Payments |
| Google UMP / consent (if enabled) | Where required | Consent for ads |

- Use **production** ad unit IDs only in release builds.
- Do not claim “no data collected” if ads or billing SDKs collect data.
- Link the public privacy policy URL (`privacy-policy.php` hosted).

## Ads declaration

- App contains ads: **Yes** (free tier banners)
- Confirm AdMob policies, restricted categories, and Families applicability (this app is not designed for children)

## Content rating

Complete IARC questionnaire honestly (utility / productivity; no UGC social feed in MVP).

## Delete / user control

- User can archive and permanently delete items and photos in-app
- Uninstall removes app-private storage on the device
- Exported `.wkbackup` files are under the user’s control once shared/saved
