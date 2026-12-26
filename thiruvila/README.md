# THIRUVILA – Festival & Function Planner

A modern, responsive Flutter mobile & web application designed to help Indian households plan and organize festivals and family functions easily without last-minute stress.

---

## 1. App Name
**THIRUVILA – Festival & Function Planner**

- **Package ID:** `com.thiruvila.thiruvila`
- **Version:** `1.0.0+1`
- **Release APK:** `../Common-Template/apk/thiruvila-1.0.0.apk` (**51.15 MB**)

---

## 2. Description
**THIRUVILA** brings event countdowns, 7-category preparation checklists, family member task assignments, shopping lists, guest RSVP management, smart reminders, and visual budget tracking into one offline-first household app. It supports **Pongal, Diwali, Tamil New Year (Puthandu), Weddings, Birthday Celebrations, Housewarming Ceremonies (Grihapravesam), Baby Showers (Valaikappu),** and **Family Functions**.

---

## 3. Top 5 Features
1. **Home Countdown Dashboard** — Custom-painted brass *Kuthuvilakku* emblem, *thoranam* border, live countdown banner, readiness progress bar, quick-action buttons, and upcoming events grid.
2. **7-Category Checklists & Family Assignment** — *House Cleaning, Shopping, Decorations, Sweets & Food, Guest Arrangements, Traditional Rituals,* and *Event-Day Preps* with auto-generated starter templates, member assignments, progress tracking, and task completion notifications.
3. **Shopping List with Budget Sync** — Categorized items (*Groceries, Decorations, Clothing, Gifts, Other Essentials*) with quantity, estimated price (`₹`), purchased toggle, and one-tap sync to budget expenses.
4. **Visual Budget Tracking & Charts** — Editable event budgets, estimated vs. actual expenses across 5 categories, remaining/over-budget indicators, and custom-painted **Donut** and **Bar** charts.
5. **Guest Management & Smart Reminders** — Guest contacts, headcounts, arrangements, one-tap RSVP status (`Pending`, `Invited`, `Confirmed`, `Declined`), auto-generated alerts (dates, urgent tasks, shopping, budget ≥85%, RSVPs), and custom reminders.

---

## 4. Sequence of Coding
1. Scaffolded Flutter project (`android,web`) and added `shared_preferences`, `crypto`, and `intl`.
2. Designed Maroon, Gold, Cream, and Marigold Orange Material 3 light & dark themes (`lib/theme/app_theme.dart`).
3. Built data models, enums, and JSON codecs (`lib/models/models.dart`) plus starter checklists & demo seed data (`lib/data/seed_data.dart`).
4. Implemented salted SHA-256 local authentication and offline-first persistence (`lib/data/local_database.dart`).
5. Created central `AppState` (`ChangeNotifier`) in `lib/state/app_state.dart`.
6. Painted custom branding (`ThiruvilaLogo`, `ThoranamBorder`, `KolamBackgroundPainter`) and budget charts (`lib/widgets/`).
7. Built `AuthScreen`, responsive `AppShell`, and all feature screens (`lib/screens/`).
8. Added unit and responsive widget tests (`test/widget_test.dart`), verified zero lint issues and zero overflows on desktop (`1280×900`) and mobile (`390×844`).
9. Added `kotlin.incremental=false` in `android/gradle.properties` (cross-drive cache fix), built Web (`build/web`) and Android APK (`51.15 MB`), and copied the APK to `Common-Template/apk/`.

---

## 5. Technical Aspects
- **SDK:** Flutter `3.44.5` (stable), Dart `3.12.2`
- **Packages:** `shared_preferences: ^2.3.5`, `crypto: ^3.0.6`, `intl: ^0.20.2`, `cupertino_icons: ^1.0.8`
- **State & Storage:** `ChangeNotifier` + `shared_preferences` offline-first JSON store (isolated per user)
- **Security:** Random salt + SHA-256 password hashing
- **Charts & Graphics:** Custom `CustomPainter` Donut & Bar charts, custom vector emblem
- **Demo Account:** `family@thiruvila.in` / `thiruvila123`

---

## 6. Outcomes
- Centralized household planning across all festival stages.
- Clear family task ownership with instant completion notifications.
- Real-time budget visibility and RSVP headcount accuracy.
- Verified builds: `flutter analyze` (0 issues), `flutter test` (3/3 passed), Web release succeeded, Android APK `51.15 MB`.

---

## 7. How It Reaches the End User (End User ku Epadi Poi Seruthu)
- **Direct APK Sharing:** Share `Common-Template/apk/thiruvila-1.0.0.apk` via WhatsApp, Drive, or USB for offline Android installation.
- **Web Deployment:** Host `build/web` on Firebase Hosting, Netlify, Vercel, or GitHub Pages for instant browser access across mobile, tablet, and desktop.
- **Google Play Store:** Sign with a production keystore and publish an App Bundle (`flutter build appbundle --release`).

---

## 8. Workflow
```mermaid
flowchart TD
    A["Open THIRUVILA App"] --> B["Login / Register / Demo Family"]
    B --> C["Home Dashboard"]
    C --> D["Create / Select Event"]
    D --> E["Tasks & Family Assignment"]
    D --> F["Shopping List"]
    D --> G["Guest RSVP List"]
    D --> H["Budget & Expense Charts"]
    E --> I["Smart Alerts & Custom Reminders"]
    F --> H
    G --> I
    H --> I
    I --> J["Saved Locally Across Logins"]
```

---

## 9. Feature Enhancements
- Real-time cloud sync (Firebase / Supabase) for multi-device family collaboration.
- Native push notifications and Google Calendar integration.
- Tamil (`தமிழ்`) and regional language support with voice input.
- Digital invitation generator with WhatsApp RSVP sharing.
- Receipt attachment uploads and PDF/Excel budget exports.
- Panchangam / auspicious timing (*Muhurtham*) and AI checklist/budget suggestions.

---

## Run & Build

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # Web / desktop preview
flutter run                              # Connected Android device
flutter build apk --release              # Build Android APK
```

See the full APK documentation at [Common-Template/apk/README.md](../Common-Template/apk/README.md).
