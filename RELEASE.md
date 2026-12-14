# Android Release and Google Play Checklist

## 1. Before release
- Confirm final product name, package/application ID and publisher identity.
- Confirm app icon, screenshots, feature graphic and store listing.
- Set supported Android SDK levels based on current Play requirements and dependency compatibility.
- Configure app version name and version code.
- Configure release signing securely.
- Never commit keystores, passwords, API secrets or private service credentials.
- Verify privacy policy URL and support contact.
- Complete Google Play Data safety form accurately.
- Complete ads declaration and content rating.
- Verify target audience and Families policy applicability.
- Verify billing products and purchase restoration if Pro is enabled.

## 2. Build
- Run formatter and static analysis.
- Run all automated tests.
- Build an Android App Bundle (AAB) for Play Console.
- Install and smoke-test the release build.
- Verify app behavior with no internet.
- Verify notifications on supported Android versions.
- Check app size and startup performance.

## 3. Store listing
Prepare:
- App title.
- Short description.
- Full description.
- App icon.
- Phone screenshots.
- Feature graphic if required.
- Privacy policy.
- Support email/website.

Do not claim guaranteed notification delivery or verified warranty eligibility.

## 4. Testing and rollout
- Use internal testing first.
- Test purchase flow with Play test accounts.
- Verify upgrade behavior and data migration.
- Review crash/ANR reports.
- Use staged rollout where appropriate.
- Keep a rollback/hotfix plan.

## 5. Post-release
- Monitor crash and ANR metrics.
- Review user feedback.
- Prioritize data safety and reminder reliability issues.
- Maintain compatibility with current Android and Play requirements.
- Update privacy disclosures when SDKs or data practices change.
