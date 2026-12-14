# Phone screenshots

Add Play Console phone screenshots here before release.

## Requirements (typical)

- JPEG or 24-bit PNG (no alpha)
- Min length for any side: **320px**
- Max length for any side: **3840px**
- Aspect ratio roughly between **16:9** and **9:16**
- Provide **2–8** screenshots for the primary phone form factor

Exact rules can change — check current Play Console guidance when uploading.

## Suggested file names

```text
01-home.png
02-my-stuff.png
03-add-item.png
04-item-details.png
05-reminders.png
06-settings.png
```

## How to capture

1. Run a release or profile build on a mid-size phone (or emulator with a common resolution, e.g. 1080×2400).
2. Use English locale for the primary listing; optional Bangla set for localization listing later.
3. Prefer real sample data (a few items with receipts), not empty states only.
4. Hide debug banners (`flutter run --release` or profile).

Place final images in this folder; do not commit oversized RAW camera dumps.
