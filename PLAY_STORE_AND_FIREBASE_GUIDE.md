# FreshDrop — 100% Free Firebase Setup & Google Play Store Publishing Guide

Zero PHP, zero MySQL, zero monthly server cost! FreshDrop runs on the **Firebase Spark (Free) Plan** + **free OpenStreetMap/OSRM road routing** + **free peer-to-peer WebRTC calling**.

---

## Part 1: Set Up Your Free Firebase Server (5 Minutes)

1. Go to [https://console.firebase.google.com](https://console.firebase.google.com) and click **Add project** (name it `freshdrop`). Disable Google Analytics if you want it even simpler (it's free either way).
2. **Enable Firebase Authentication (Free):**
   - Left menu → **Build → Authentication → Get started**
   - Under **Sign-in method**, enable **Email/Password**.
   - *(Optional)* Enable **Google Sign-In** too.
3. **Create Cloud Firestore Database (Free Spark Tier):**
   - Left menu → **Build → Firestore Database → Create database**
   - Pick location **`asia-south1` (Mumbai)** for fastest speed across India.
   - Start in **Production mode**.
4. **Deploy Security Rules & Indexes (Protects Phone Numbers!):**
   - In your terminal inside `freshdrop_flutter/`:
     ```bash
     npm install -g firebase-tools
     firebase login
     firebase use --add   # pick your freshdrop project
     firebase deploy --only firestore:rules,firestore:indexes
     ```
   - Alternatively, copy-paste the contents of `firestore.rules` into **Firebase Console → Firestore → Rules → Publish**.
   - Notice: `users_private/{uid}` is locked so **Delivery Boys can NEVER read Customer phone numbers**, and **Customers can NEVER read Delivery Boy phone numbers**!

---

## Part 2: Connect This Flutter App to Your Firebase Project

1. Install FlutterFire CLI once:
   ```bash
   dart pub global activate flutterfire_cli
   ```
2. Run inside `freshdrop_flutter/`:
   ```bash
   flutterfire configure
   ```
   - Select your `freshdrop` Firebase project.
   - Select **android**, **ios**, and **web**.
   - This automatically replaces `lib/firebase_options.dart` and places `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`.
3. Add your first **Admin** account:
   - In **Firebase Console → Authentication → Users**, click **Add user** (e.g. `admin@yourbrand.com`). Copy its **UID**.
   - In **Firestore Database → Data**, create collection `users` → document ID = that **UID**, with fields:
     - `name`: `"Admin"` (string)
     - `email`: `"admin@yourbrand.com"` (string)
     - `role`: `"super_admin"` (string)
   - To create a **Delivery Boy** account, add them in Auth and set `role: "rider"` in `users/{uid}` (and create `riders/{uid}` with `name`, `vehicleNo`, `isOnline: true`).
4. **Seed Products & Water Tankers (1 Click!):**
   - Open the app → sign in as **Admin** → go to **Stock & TDS** → tap **Seed DB**.
   - This populates all 6 water jar/bottle products, 4 tanker sizes (2000L, 5000L, 10000L, 12000L), and initial TDS readings (`92 ppm`).

---

## Part 3: Run Your App & Free Live Admin Web Panel

### Run Locally
```bash
cd freshdrop_flutter
flutter pub get
flutter run -d chrome      # Admin Web Panel + Customer + Rider
flutter run -d android     # Android phone / emulator
```

### Host Your Admin Web Panel FREE on Firebase Hosting (`https://your-project.web.app`)
```bash
flutter build web --release
firebase deploy --only hosting
```
Your Admin Web Panel is now live on HTTPS **forever for ₹0/month** on Firebase's free tier!

---

## Part 4: Build & Publish on Google Play Store (`.aab`)

### Step A — Create Your Release Signing Key (One Time!)
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
> **IMPORTANT:** Back up `upload-keystore.jks` and passwords safely! Never commit them to Git.

Copy `android/key.properties.example` to `android/key.properties` and fill in your real passwords and file path.

### Step B — Build Signed Play Store App Bundle (`.aab`)
```bash
flutter pub get
flutter build appbundle --release
```
Your Play Store file is created at:
`build/app/outputs/bundle/release/app-release.aab`

*(Before every update release, bump `version: 1.0.1+2` inside `pubspec.yaml`.)*

### Step C — Upload to Google Play Console
1. Create a Google Play Developer account at [https://play.google.com/console](https://play.google.com/console) *(one-time USD \$25 fee)*.
2. Click **Create app** → Name: **FreshDrop** → App → Free.
3. Fill required store listing items:
   - App icon: `512 × 512 px` (`assets/img/logo.png`)
   - Feature graphic: `1024 × 500 px`
   - Phone screenshots (2–8 screenshots of Home, Water Tanker booking, Exact Road Tracking, Masked Call screen).
4. **Data Safety & Permissions Disclosure (important for approval!):**
   - **Location (Approximate & Precise):** Used to pin delivery addresses and show exact live road route for water jars & tankers.
   - **Audio / Microphone:** Used **only** during user-initiated private WebRTC in-app calls between customer and delivery partner (not recorded or stored).
   - **Personal Info (Name, Email, Phone):** Email/Name for account auth; Phone stored privately in `users_private` and hidden from other users.
5. **Privacy Policy URL:** Host a simple 1-page Privacy Policy on your free Firebase Hosting site (e.g. `https://your-project.web.app/privacy.html`).
6. Go to **Testing → Internal testing** (or **Closed testing** — required for new personal Play Console accounts: 12 testers opted in for 14 days) → Upload `app-release.aab` → **Roll out** → then submit for **Production** review!

---

## Free Cloud Builds (No Android Studio / No Mac Required!)
Push `freshdrop_flutter/` to GitHub and `.github/workflows/build_flutter.yml` automatically builds:
- `FreshDrop-PlayStore-AAB` (`app-release.aab`)
- `FreshDrop-Android-APK` (`app-release.apk`)
- `FreshDrop-iOS-IPA` (`FreshDrop-iOS-unsigned.ipa`)
- `FreshDrop-Firebase-Web` (`build/web/`)
