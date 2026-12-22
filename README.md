# Thiruvizha — Function & Festival Planner

A planner for households organising festivals and functions such as Pongal, Diwali and weddings. It is available as a **native Android app** and as a browser version. All data stays on the device; no account or server is needed.

## Android app (native)

Install-ready APKs are in `apk/`:

- `Thiruvizha-v1.0-release.apk` — signed release build (recommended)
- `Thiruvizha-v1.0-debug.apk` — debug build

Transfer an APK to an Android phone/tablet (Android 7.0 / API 24 or newer), allow “Install unknown apps”, and open it. The native project source is in `android/` and uses plain Java + Android SDK views — no WebView and no external UI libraries.

To rebuild:

```bash
cd android
./gradlew assembleRelease      # Windows: gradlew.bat assembleRelease
```

The signed APK is written to `android/app/build/outputs/apk/release/`. The demo signing keystore is `android/app/thiruvizha-release.jks` (store/key password: `android123`) — replace it with your own key before publishing.

## Browser version

Open `index.html` in any modern web browser. To serve it locally instead:

```bash
npx serve .
```

## What it does

- **Multiple celebrations** — create, edit and switch between events, each with its own data.
- **Checklists** — tasks grouped into Deep Cleaning, Shopping, Decorations, Sweets and Guest list, with add/edit/delete, category and status filters, due dates and progress tracking.
- **Task assignment** — add family members and assign each task to a person, with optional due dates and overdue highlighting.
- **Guest list** — record guests, group them, and track Invited / Confirmed / Declined RSVPs.
- **Shared budget** — set one budget, log expenses with category and payer, and see spending, remaining amount and category breakdown.
- **Automatic saving** — changes persist in `localStorage` and two sample celebrations are loaded on first visit.

## Files

- `android/` — native Android project (Java, Android SDK)
- `apk/` — ready-to-install APK files
- `index.html` / `styles.css` / `app.js` — browser version
# 25BCS102
Student repository - Shahana S - 25BCS102
