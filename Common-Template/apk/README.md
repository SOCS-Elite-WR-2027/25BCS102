# THIRUVILA – Festival & Function Planner

---

## 1. App Name
**THIRUVILA – Festival & Function Planner** (`thiruvila-1.0.0.apk`)

- **Package ID:** `com.thiruvila.thiruvila`
- **Version:** `1.0.0+1`
- **APK File:** `Common-Template/apk/thiruvila-1.0.0.apk` (**51.15 MB**)
- **Platforms Supported:** Android & Web (responsive for mobile phones, tablets, and desktops)

---

## 2. Description
**THIRUVILA** is a modern, traditional Indian festival-themed mobile application built with Flutter to help households plan, coordinate, and manage festivals and family functions easily without last-minute stress.

Whether organizing **Pongal, Diwali, Tamil New Year (Puthandu), Weddings, Birthday Celebrations, Housewarming Ceremonies (Grihapravesam), Baby Showers (Valaikappu),** or **Family Functions**, THIRUVILA brings event countdowns, 7-category preparation checklists, family member task assignments, shopping lists, guest RSVP management, smart reminders, and visual budget tracking into one offline-first household app.

---

## 3. Top 5 Features
1. **Festival & Function Countdown Dashboard**
   - Branded **THIRUVILA** home page with a custom-painted brass *Kuthuvilakku* lamp emblem and mango-leaf *thoranam* border.
   - Live hero countdown showing remaining days, readiness progress bar, quick-action buttons, and upcoming events grid.
2. **7-Category Task Checklists & Family Member Assignment**
   - Dedicated checklists for *House Cleaning, Shopping, Decorations, Sweets & Food, Guest Arrangements, Traditional Rituals,* and *Event-Day Preps* (with optional auto-generated starter checklists per event type).
   - Assign tasks to family members (Amma, Appa, Akka, Thambi, Patti, etc.), track individual completion progress bars, and trigger automatic task completion notifications.
3. **Smart Shopping List with Budget Sync**
   - Event-scoped lists categorized into *Groceries, Decorations, Clothing, Gifts,* and *Other Essentials* with quantities, estimated prices (₹), and purchased toggles.
   - One-tap **Log to Budget Expenses** converts purchased shopping items directly into tracked expenses.
4. **Visual Budget Management & Charts**
   - Set total budgets per event, record estimated vs. actual expenses across *Food, Shopping, Decorations, Gifts,* and *Other Arrangements*, and monitor remaining or over-budget balances.
   - Custom-painted **Donut Pie Chart** (category breakdown) and **Estimated vs. Actual Bar Chart** with utilization gauge.
5. **Guest RSVP Management & Smart Reminder System**
   - Maintain guest contacts, headcounts, dietary/seating/pickup arrangements, and one-tap RSVP status switching (`Pending`, `Invited`, `Confirmed`, `Declined`) with live confirmed headcount totals.
   - Auto-generated smart alerts for approaching event dates, urgent pending tasks, unpurchased shopping items, ≥85% budget warnings, pending RSVPs, plus custom reminders and activity notifications.

---

## 4. Sequence of Coding
The project was developed step by step in a clean, modular sequence:

1. **Project Scaffolding & Branding** — Created the Flutter project (`thiruvila`, org `com.thiruvila`, platforms `android,web`), added dependencies (`shared_preferences`, `crypto`, `intl`), and configured app title/labels in `pubspec.yaml`, `web/index.html`, and `AndroidManifest.xml`.
2. **Theme System** — Built traditional Maroon, Antique Gold, Cream, and Marigold Orange Material 3 light & dark themes in `lib/theme/app_theme.dart`.
3. **Data Models & Seed Templates** — Defined all enums and JSON-serializable models (`UserAccount`, `FamilyMember`, `FestivalEvent`, `TaskItem`, `ShoppingItem`, `ExpenseItem`, `GuestItem`, `AppNotification`, `CustomReminder`) in `lib/models/models.dart`, plus starter checklists and realistic demo data (*Thai Pongal 2027*, *New Home Grihapravesam*, *Tamil New Year*) in `lib/data/seed_data.dart`.
4. **Offline-First Local Database** — Implemented multi-user registration/login with salted SHA-256 password hashing, session restore, and isolated JSON persistence per household in `lib/data/local_database.dart`.
5. **Central State Management** — Created `AppState` (`ChangeNotifier`) in `lib/state/app_state.dart` handling CRUD mutations, automatic persistence, live budget/guest analytics, task completion notifications, and dynamic smart alerts.
6. **Custom Brand Graphics & Charts** — Designed `ThiruvilaLogo` (*Kuthuvilakku* emblem), `ThoranamBorder`, `KolamBackgroundPainter`, `ResponsiveBody`, `BudgetDonutChart`, and `EstimatedVsActualChart` inside `lib/widgets/`.
7. **Authentication & Responsive Shell** — Built `AuthScreen` (Login/Register + Demo Family instant access) and `AppShell` (`NavigationBar` + More sheet on mobile, `NavigationRail` on tablet/desktop).
8. **Core Feature Screens** — Implemented `HomeScreen`, `EventsScreen`, `EventDetailScreen` (5-tab hub), `TasksScreen`, `FamilyScreen`, `ShoppingScreen`, `BudgetScreen`, `GuestsScreen`, `NotificationsScreen`, and `ProfileScreen` inside `lib/screens/`.
9. **Testing & Overflow Fixes** — Wrote unit and responsive widget tests in `test/widget_test.dart`, ran `flutter analyze` and `flutter test` across desktop (`1280×900`) and mobile (`390×844`) viewports, and resolved all `RenderFlex` overflows.
10. **Build & Packaging** — Resolved cross-drive Kotlin incremental cache error (`kotlin.incremental=false` in `android/gradle.properties`), built web release (`build/web`) and Android release APK (`thiruvila-1.0.0.apk`, **51.15 MB**), and copied the APK into `Common-Template/apk/`.

---

## 5. Technical Aspects
| Layer | Technology / Details |
| :--- | :--- |
| **Framework & SDK** | Flutter `3.44.5` (stable), Dart `3.12.2` |
| **UI Design System** | Material 3 (`light` & `dark` themes), Maroon / Gold / Cream / Marigold palette, responsive breakpoints (`NavigationBar` < 780px, `NavigationRail` ≥ 780px) |
| **State Management** | Built-in `ChangeNotifier` + `AnimatedBuilder` (`lib/state/app_state.dart`) |
| **Local Persistence** | Offline-first JSON storage via `shared_preferences` (`^2.3.5`, resolved `2.5.6`), isolated per user ID |
| **Security / Auth** | Local multi-user auth with random salt + SHA-256 password hashing via `crypto` (`^3.0.6`, resolved `3.0.8`) |
| **Formatting** | Indian Rupee (`₹`, `en_IN`) currency and date formatting via `intl` (`^0.20.2`, resolved `0.20.3`) |
| **Data Visualization** | Custom `CustomPainter` Donut Chart & Estimated vs. Actual horizontal Bar Chart (zero heavy chart plugin dependencies) |
| **Verification** | `flutter analyze` (0 issues), `flutter test` (3/3 passed), `flutter build web --release` (Wasm dry run succeeded), `flutter build apk --release` (`51.15 MB`) |
| **Demo Credentials** | Email: `family@thiruvila.in` • Password: `thiruvila123` |

---

## 6. Outcomes
- **Stress-Free Household Coordination:** Combines festival countdowns, 7-category checklists, shopping, guests, and budget tracking in a single mobile app.
- **Clear Family Accountability:** Every member can see their assigned tasks, progress percentage, and receive instant completion notifications.
- **Full Financial Visibility:** Real-time budget remaining/over-budget alerts and category charts prevent unexpected overspending.
- **Reliable Offline-First Experience:** Works without internet connectivity; all user data is saved locally and restored automatically when logging back in.
- **Zero-Issue Verified Build:** Passes static analysis (`0 issues`), unit & widget tests on mobile and desktop viewports (`3/3 passed`), builds cleanly for Web, and delivers a ready-to-install Android APK (`51.15 MB`).

---

## 7. How It Reaches the End User (End User ku Epadi Poi Seruthu)
THIRUVILA reaches Indian households through three simple, accessible channels:

1. **Direct Android APK Installation (Current Ready Method):**
   - Share `Common-Template/apk/thiruvila-1.0.0.apk` (**51.15 MB**) via WhatsApp, Google Drive, USB, or GitHub Releases.
   - Users tap the APK on their Android phone, allow *"Install from unknown sources"* if prompted, and start planning immediately — **no internet required** after install.
   - Developer/tester USB install: `adb install -r "Common-Template\apk\thiruvila-1.0.0.apk"`
2. **Web / Browser Access (No Download Needed):**
   - Host the compiled `build/web` folder on **Firebase Hosting, Netlify, Vercel, or GitHub Pages**.
   - Families simply open the link on any phone, tablet, or desktop browser and can even add it to their home screen as a web app.
3. **Google Play Store (Production Release Path):**
   - Configure a release signing keystore (replacing Flutter's default debug signing), build an App Bundle (`flutter build appbundle --release`), and publish on Google Play Store for one-tap updates and automatic reach across Android devices.

*Simple Tamil summary (End User ku Epadi Poi Seruthu):*
> Indha app **APK file** mooliyama direct-a Android phone-la install panna mudiyum (WhatsApp / Drive / USB vazhiya share pannalam). Internet illaamaley offline-la work aagum. Adhe maari **Web link** mooliyama mobile/laptop browser-layum open pannalam. Future-la Play Store release keystore add panni **Google Play Store**-la upload pannaa, ella families-um easy-a download panni use pannalam.

---

## 8. Workflow
```mermaid
flowchart TD
    A["Open THIRUVILA App"] --> B["Login / Register / Demo Family"]
    B --> C["Home Dashboard (Countdown & Quick Actions)"]
    C --> D["Create or Select Festival / Function"]
    D --> E["Auto-Generate 7-Category Starter Checklist"]
    E --> F["Assign Tasks to Family Members"]
    E --> G["Add Shopping Items (5 Categories)"]
    E --> H["Add Guest List & Track RSVP"]
    E --> I["Set Total Budget & Add Expenses"]
    F --> J["Mark Tasks Done -> Completion Notification"]
    G --> K["Mark Purchased -> Sync to Budget Expenses"]
    I --> L["View Donut & Bar Charts + Remaining Budget"]
    H --> M["Track Confirmed Headcount & Arrangements"]
    J --> N["Smart Alerts & Custom Reminders"]
    K --> N
    L --> N
    M --> N
    N --> O["Local Database Persistence (Saved Across Logins)"]
```

---

## 9. Feature Enhancements (Future Scope)
- **Cloud Sync & Real-Time Family Collaboration:** Connect Firebase / Supabase so multiple family members edit the same festival live across different phones.
- **Push Notifications & Calendar Sync:** Schedule native Android alarm notifications and export event dates to Google Calendar.
- **Tamil & Regional Language Support:** Add full bilingual UI (`English` + `தமிழ்`) and additional Indian languages with voice task input.
- **Digital Invitation Cards & WhatsApp Sharing:** Generate traditional kolam-themed invite cards and send RSVP links/reminders directly via WhatsApp.
- **Expense Receipt Uploads & PDF Reports:** Attach vendor bills/receipts, track advance vs. balance payments, and export shareable PDF/Excel festival budgets.
- **Panchangam & Muhurtham Integration:** Display auspicious timings (*Nalla Neram*, *Muhurtham*) and auto-populate yearly Tamil/Indian festival dates.
- **AI Festival Planner Assistant:** Suggest custom checklists, sweet recipes, and realistic budgets automatically based on event type and confirmed guest count.

---

## APK Build & Install Commands

```powershell
# Rebuild release APK from the Flutter project folder
cd "..\..\thiruvila"
flutter build apk --release
Copy-Item "build\app\outputs\flutter-apk\app-release.apk" "..\Common-Template\apk\thiruvila-1.0.0.apk" -Force

# Install on a connected Android device
adb install -r "Common-Template\apk\thiruvila-1.0.0.apk"
```

> **Note:** Release builds currently use Flutter's debug signing config. Configure a production keystore (`android/key.properties`) before publishing to Google Play Store.
