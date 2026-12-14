# Android Release and Google Play Checklist

Copied and expanded from project `RELEASE.md` for release packaging.

## 1. Before release

- [ ] Confirm final product name, package/application ID, publisher identity
- [ ] Confirm app icon (`images/`), screenshots (`screenshots/`), feature graphic (`feature-graphic/`)
- [ ] Confirm store listing copy in `STORE_LISTING.md`
- [ ] Publish `privacy-policy.php` and set the public HTTPS URL
- [ ] Set supported Android SDK levels (Flutter/plugin + current Play rules)
- [ ] Configure version name / version code (`pubspec.yaml` + Android)
- [ ] Configure **release signing** securely (do not commit keystores or passwords)
- [ ] Replace AdMob **test** IDs with production IDs
- [ ] Confirm Play Billing product ID and Pro entitlements
- [ ] Implement / verify UMP / consent where required
- [ ] Complete Play **Data safety** form (`DATA_SAFETY.md`)
- [ ] Complete ads declaration and content rating
- [ ] Verify target audience and Families policy applicability
- [ ] Verify restore-purchases with license testers

## 2. Build

- [ ] `dart format` / analyzer clean
- [ ] All automated tests pass
- [ ] Build Android App Bundle (AAB)
- [ ] Smoke-test release build on device
- [ ] Offline: CRUD, backup export/import, reminders UI
- [ ] Notifications on supported Android versions
- [ ] Check app size and cold start

## 3. Store listing

- [ ] Title, short description, full description
- [ ] App icon (512×512 PNG for Play Console)
- [ ] Phone screenshots (see `screenshots/README.md`)
- [ ] Feature graphic 1024×500 if required
- [ ] Privacy policy URL
- [ ] Support email / website

Do **not** claim guaranteed notification delivery or verified warranty eligibility.

## 4. Testing and rollout

- [ ] Internal testing track first
- [ ] Purchase flow with Play test accounts
- [ ] Upgrade / entitlement / data migration smoke
- [ ] Review crash/ANR
- [ ] Staged rollout when ready
- [ ] Rollback / hotfix plan noted

## 5. Post-release

- [ ] Monitor crash and ANR
- [ ] Review user feedback
- [ ] Prioritize data safety and reminder reliability
- [ ] Keep Android / Play / SDK compatibility current
- [ ] Update privacy disclosures when SDKs or data practices change
