<?php
/**
 * Warranty Keeper — Privacy Policy
 * Host this file on your public HTTPS site and paste the URL into Play Console
 * and release-docs/STORE_LISTING.md.
 *
 * Update when SDKs, permissions, or data practices change.
 */
declare(strict_types=1);

$appName = 'Warranty Keeper';
$publisher = 'Lokoj Tech';
$supportEmail = 'support@lokojtech.com';
$packageId = 'com.lokojtech.warrantykeeper';
$lastUpdated = '2026-12-14';
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Privacy Policy — <?= htmlspecialchars($appName, ENT_QUOTES, 'UTF-8') ?></title>
  <style>
    :root {
      --ink: #12211e;
      --muted: #3d524c;
      --bg: #f4f7f6;
      --card: #ffffff;
      --accent: #0f6b5c;
      --line: #d5e0dc;
    }
    * { box-sizing: border-box; }
    body {
      margin: 0;
      font-family: "Segoe UI", system-ui, -apple-system, sans-serif;
      line-height: 1.55;
      color: var(--ink);
      background: linear-gradient(180deg, #e7f1ee 0%, var(--bg) 240px);
    }
    main {
      max-width: 720px;
      margin: 0 auto;
      padding: 2.5rem 1.25rem 4rem;
    }
    header {
      background: var(--card);
      border: 1px solid var(--line);
      border-radius: 16px;
      padding: 1.5rem 1.25rem;
      margin-bottom: 1.5rem;
    }
    h1 {
      margin: 0 0 0.35rem;
      font-size: 1.75rem;
      color: var(--accent);
    }
    .meta { color: var(--muted); font-size: 0.95rem; }
    section {
      background: var(--card);
      border: 1px solid var(--line);
      border-radius: 16px;
      padding: 1.25rem;
      margin-bottom: 1rem;
    }
    h2 {
      margin: 0 0 0.75rem;
      font-size: 1.15rem;
    }
    p, li { color: var(--ink); }
    ul { padding-left: 1.2rem; }
    a { color: var(--accent); }
    footer {
      margin-top: 1.5rem;
      color: var(--muted);
      font-size: 0.9rem;
    }
  </style>
</head>
<body>
<main>
  <header>
    <h1>Privacy Policy</h1>
    <p class="meta">
      <?= htmlspecialchars($appName, ENT_QUOTES, 'UTF-8') ?>
      (<?= htmlspecialchars($packageId, ENT_QUOTES, 'UTF-8') ?>)<br>
      Publisher: <?= htmlspecialchars($publisher, ENT_QUOTES, 'UTF-8') ?><br>
      Last updated: <?= htmlspecialchars($lastUpdated, ENT_QUOTES, 'UTF-8') ?>
    </p>
  </header>

  <section>
    <h2>1. Overview</h2>
    <p>
      <?= htmlspecialchars($appName, ENT_QUOTES, 'UTF-8') ?> is an offline-first Android app
      that helps you keep purchase records, warranty dates, and receipt photos on your device.
      This version does <strong>not</strong> create an account and does <strong>not</strong>
      provide cloud sync from <?= htmlspecialchars($publisher, ENT_QUOTES, 'UTF-8') ?>.
    </p>
  </section>

  <section>
    <h2>2. Data we store on your device</h2>
    <p>Depending on what you enter, the app may store locally:</p>
    <ul>
      <li>Item details (name, category, brand, model, serial number, notes)</li>
      <li>Purchase information (date, price, shop name, phone, address)</li>
      <li>Warranty settings and reminder preferences</li>
      <li>Photos or files you attach (for example receipts or warranty cards)</li>
      <li>App settings such as language, theme, and default reminder options</li>
      <li>A local cache of Pro entitlement status for offline use</li>
    </ul>
    <p>
      These records stay in app-private storage on your phone unless <strong>you</strong>
      export a backup, share an item summary, or uninstall the app.
    </p>
  </section>

  <section>
    <h2>3. Permissions</h2>
    <ul>
      <li><strong>Notifications</strong> — only so the app can show local reminders before a warranty end date you saved. Delivery depends on your phone’s settings and battery features.</li>
      <li><strong>Camera / photos</strong> — only when you choose to capture or pick an attachment. We do not scan your gallery in the background.</li>
      <li><strong>Internet</strong> — used for optional ads (free plan), Google Play Billing (Pro), and related Google services—not for uploading your item database to <?= htmlspecialchars($publisher, ENT_QUOTES, 'UTF-8') ?> servers.</li>
    </ul>
  </section>

  <section>
    <h2>4. Sharing, backup, and export</h2>
    <p>
      Sharing an item or exporting a backup is always user-initiated. Backup files may include
      purchase details and receipt photos. We do not automatically upload backups.
      Only share backup files with people or services you trust.
    </p>
  </section>

  <section>
    <h2>5. Advertising and purchases (third parties)</h2>
    <p>
      On the free plan, banner ads may appear on some list screens via
      <strong>Google Mobile Ads (AdMob)</strong>. Optional <strong>Pro</strong> uses
      <strong>Google Play Billing</strong>. Those Google services may collect and process
      device and usage data under their own privacy policies. We do not sell your warranty
      records.
    </p>
    <p>
      Review Google’s policies for Ads and Play for current details. Where required by law
      or Google policy, consent / messaging may be shown before personalized ads.
    </p>
  </section>

  <section>
    <h2>6. Children’s privacy</h2>
    <p>
      <?= htmlspecialchars($appName, ENT_QUOTES, 'UTF-8') ?> is not directed at children.
      Do not use the app to store a child’s personal information.
    </p>
  </section>

  <section>
    <h2>7. Retention and deletion</h2>
    <ul>
      <li>You can archive or permanently delete items and their photos inside the app.</li>
      <li>Uninstalling the app removes its private local storage on that device.</li>
      <li>Copies you previously exported or shared are outside the app’s control.</li>
    </ul>
  </section>

  <section>
    <h2>8. Changes</h2>
    <p>
      We may update this policy when features or SDK practices change. The “Last updated”
      date at the top will change when we do. Continued use after an update means you
      accept the revised policy.
    </p>
  </section>

  <section>
    <h2>9. Contact</h2>
    <p>
      Questions about privacy:
      <a href="mailto:<?= htmlspecialchars($supportEmail, ENT_QUOTES, 'UTF-8') ?>">
        <?= htmlspecialchars($supportEmail, ENT_QUOTES, 'UTF-8') ?>
      </a>
    </p>
  </section>

  <footer>
    © <?= date('Y') ?> <?= htmlspecialchars($publisher, ENT_QUOTES, 'UTF-8') ?>.
    This page describes the Android app <?= htmlspecialchars($appName, ENT_QUOTES, 'UTF-8') ?>.
  </footer>
</main>
</body>
</html>
