# AstroVani — Astrotalk-Style Android & Web MVP (₹0/Month Launch Stack)

A complete starter codebase for an Astrotalk-style consultation platform built for **Android + Web** (and ready for future iOS expansion) using a **₹0/month launch stack**:
- **Mobile & Web Frontend:** Flutter (single codebase -> Android APK, Web, and future iOS)
- **Backend & Real-Time Engine:** Node.js + Express + Socket.IO (deploy on Render Free Tier)
- **Database & Auth:** Supabase PostgreSQL (Free Tier — 500 MB DB, 50k MAU)
- **Payments:** Razorpay Flutter SDK (₹0 setup/monthly fee, pay-per-transaction only)
- **Astrology Engine:** Prokerala / FreeAstrologyAPI free tier + built-in offline Vedic Demo Engine + North Indian Lagna Chart renderer
- **One-to-Many Live Streaming:** Real-time Socket.IO live chat + virtual gifts + plug-in container ready for Agora / Cloudflare Stream / YouTube Live embed

---

## Folder Structure

```text
astrotalk_android_mvp/
├── flutter_app/               # Complete Flutter Android + Web app
│   ├── pubspec.yaml
│   ├── android_manifest_reference.xml
│   └── lib/
│       ├── main.dart
│       ├── config/app_config.dart
│       ├── data/mock_data.dart
│       ├── models/models.dart
│       ├── state/app_state.dart
│       ├── services/
│       │   ├── astrology_service.dart
│       │   ├── payment_service.dart
│       │   └── socket_service.dart
│       ├── widgets/north_indian_chart.dart
│       └── screens/
│           ├── login_screen.dart
│           ├── home_shell.dart
│           ├── astrologers_screen.dart
│           ├── chat_screen.dart
│           ├── live_list_screen.dart
│           ├── live_room_screen.dart
│           ├── kundli_screen.dart
│           └── wallet_screen.dart
├── backend_node/              # Node.js + Socket.IO metered billing & live chat server
│   ├── package.json
│   ├── .env.example
│   └── server.js
└── database/
    └── schema.sql             # Paste directly into Supabase SQL Editor
```

---

## Quick Start (Run on Your Android Phone in 5 Minutes — Demo Mode)

The app ships with `AppConfig.demoMode = true` so you can immediately run it, test every screen (Astrologer Listing, Metered 1-on-1 Chat with Timer, One-to-Many Live Room with Chat & Virtual Gifts, Free Kundli with North Indian Chart, Kundli Matching, and Wallet Recharge), and show a working APK to your client before configuring any API keys.

### Step 1: Generate Android & Web Platform Files
Make sure Flutter SDK (3.24+ / 3.50+) and Android Studio are installed, then run:

```bash
flutter create --platforms=android,web --org com.client.astrovani astrovani_project
```

### Step 2: Copy the Starter Code into the Project
Copy `flutter_app/pubspec.yaml` and the entire `flutter_app/lib/` folder into `astrovani_project/` (replacing the default `pubspec.yaml` and `lib/`).

### Step 3: Add Android Internet Permission
Open `astrovani_project/android/app/src/main/AndroidManifest.xml` and ensure these lines exist above `<application>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
```
*(See `flutter_app/android_manifest_reference.xml` for reference.)*

### Step 4: Install Dependencies & Run
```bash
cd astrovani_project
flutter pub get
flutter run          # Runs on connected Android device or emulator
```

### Step 5: Build a Shareable Android APK for Your Client
```bash
flutter build apk --release
```
Your installable APK will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`

To also run the Web version from the same codebase:
```bash
flutter run -d chrome
```

---

## Connecting Real Free-Tier Services (Production Mode)

### 1. Supabase (Free Database & Auth)
1. Create a free project at https://supabase.com.
2. Open **SQL Editor**, paste `database/schema.sql`, and click **Run**.
3. Copy your **Project URL** and **Anon / Publishable Key** into `lib/config/app_config.dart`.

### 2. Render (Free Node.js + Socket.IO Server)
1. Push `backend_node/` to a GitHub repo and connect it to https://render.com as a **Free Web Service**.
2. Set Start Command: `npm start`
3. Add environment variables from `backend_node/.env.example`.
4. Copy your Render URL (e.g., `https://astrovani-api.onrender.com`) into `AppConfig.backendBaseUrl`.

### 3. Razorpay (₹0 Monthly Fee)
1. Create a Razorpay account and copy your Test/Live Key ID (`rzp_test_...`) into `AppConfig.razorpayKeyId`.
2. Add `RAZORPAY_KEY_ID` and `RAZORPAY_KEY_SECRET` to your Render backend environment so payments are cryptographically verified on the server before crediting user wallets.

### 4. Free Astrology API (Prokerala / FreeAstrologyAPI)
1. Sign up for Prokerala (5,000 free credits/mo) or FreeAstrologyAPI (500 free reqs/day).
2. Add credentials to `backend_node/.env`. The backend automatically caches generated Kundlis in Supabase (`kundli_cache` table) so you never pay twice for the same birth details.

### 5. Plugging in Real Live Video (Agora / Cloudflare Stream)
In `lib/screens/live_room_screen.dart`, replace the `_LiveVideoStagePlaceholder` widget with:
- **Agora** (`agora_rtc_engine` — 10,000 free mins/mo) if you want low-latency video + viewer co-hosting, OR
- **Cloudflare Stream / HLS Player** (`video_player` / `chewie`) for pure 1-to-many broadcasting, OR
- **YouTube Live Embed** (`youtube_player_flutter`) for ₹0 video bandwidth during free public sessions.

Finally, flip `AppConfig.demoMode = false` in `lib/config/app_config.dart`.
