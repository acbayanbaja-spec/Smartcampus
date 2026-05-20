# SmartSEAIT (Smart Campus stack)

Production-style Flutter + Firebase app: **email/password + Google auth**, **Firestore-backed** attendance (QR), **adaptive quizzes**, **academic risk** scoring, **academic hub**, **FCM + local notifications**, and **tuition records**.

## Prerequisites

- Flutter **stable** (Dart `^3.11`)
- A Firebase project with **Authentication (Email/Password + Google)**, **Cloud Firestore**, and **Firebase Storage** (for profile photos / portfolio uploads) enabled
- Optional: **Firebase Cloud Messaging** for push (foreground handling + local notifications are wired)

## 1) Firebase console setup

1. Create a Firebase project at [https://console.firebase.google.com](https://console.firebase.google.com).
2. Add Android / iOS / Web apps as needed.
3. Enable **Authentication → Sign-in method → Email/Password** and **Google**.
4. Under **Authentication → Settings → Authorized domains**, add your **custom web domain** (and `localhost` for dev) so the same users can sign in on web and mobile.
5. Create **Cloud Firestore** in production or test mode (see rules below).
6. Create **Firebase Storage** (default bucket is fine) for profile photos / files.
7. (Optional) Enable **Cloud Messaging** for your apps.

### Google Sign-In extras

- **Android**: In Firebase Console → Project settings → Your Android app, add **SHA-1** (and SHA-256) from your keystore so Google Sign-In returns tokens.
- **Web**: Copy the **Web client ID** (`…apps.googleusercontent.com`) from Project settings (Web app) or Google Cloud Console → Credentials → OAuth 2.0 Client IDs (Web).
  - Put it in `web/index.html` as the `google-signin-client_id` meta `content`, **or** pass `--dart-define=GOOGLE_WEB_CLIENT_ID=…` when running/building web (see `lib/core/constants/oauth_config.dart`).
- **iOS**: Ensure `GoogleService-Info.plist` includes the `REVERSED_CLIENT_ID` URL scheme in `Info.plist` (FlutterFire usually documents this).

## Same account on mobile + web (“like Facebook”)

Use **one Firebase project** for every client (this repo’s `lib/firebase_options.dart` after `flutterfire configure`). Auth identities and Firestore documents (`users/{uid}`, etc.) are keyed by Firebase **UID**, so:

- Build and deploy the **Flutter web** app to your **domain** (Firebase Hosting, Cloudflare, school server, etc.).
- Ship the **mobile** app with the **same** `firebase_options` / `google-services.json` / `GoogleService-Info.plist`.
- Add that **domain** under **Authorized domains** in Firebase Authentication.

Users who tap **Google** or sign in with **email** on either surface end up in the **same project** and see the **same profile data** as long as rules allow it.

## 2) FlutterFire configuration (replaces placeholders)

From the project root:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This overwrites `lib/firebase_options.dart` and downloads the correct `google-services.json` / `GoogleService-Info.plist`.

- **Android `google-services.json`**: Firebase only fills `oauth_client` after you add **SHA certificate fingerprints**. Download the JSON again after adding SHA-1. The repo includes your **Web OAuth client ID** under `services.appinvite_service` as a fallback so Gradle does not complain about empty clients; **`flutterfire configure` or a fresh Firebase download remains the source of truth**.

## Firebase Storage (profile photos & portfolio files)

1. In Firebase Console, open **Storage** and create the default bucket if you have not already.
2. Deploy the checked-in rules:

```bash
firebase deploy --only storage
```

Paths `user_profiles/{userId}/**` allow the signed-in user to read/write their own folder (`storage.rules`).

## 3) Firestore rules (dev-friendly starter)

Tighten this before production. Starter for authenticated users only:

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

**Do not** use `allow read, write: if false;` in development — it blocks the entire app and causes `permission-denied` on every screen. Use the checked-in `firestore.rules` or the snippet above, then deploy rules to your project:

```bash
firebase deploy --only firestore:rules
```

## 4) Firestore indexes (first-run)

Some list queries combine `where` + `orderBy`. If the app logs a **Firestore index URL**, open it once to create the composite index. Typical ones you may need:

- `attendance/{classId}/logs` — `studentId` **ASC** + `timestamp` **DESC**
- `quizzes/{userId}/attempts` — `subjectId` **ASC** + `completedAt` **DESC**
- `users/{userId}/notifications` — `createdAt` **DESC**

## 5) Data model (implemented paths)

- `users/{userId}` — profile (`name`, `email`, `role`, `createdAt`, `enrolledClassIds`, optional `fcmToken`, `photoUrl`, `bio`, `attachmentUrls[]`)
- `users/{userId}/schedule/{id}` — weekly entries
- `users/{userId}/grades/{id}` — grade rows
- `users/{userId}/notifications/{id}` — in-app alerts (risk, etc.)
- `class_sessions/{sessionId}` — timed QR sessions (`classId`, `subjectId`, `teacherId`, `token`, `startsAt`, `endsAt`)
- `class_stats/{classId}` — `totalSessions` counter for attendance rate denominator
- `attendance/{classId}/logs/{sessionId_studentId}` — immutable check-in (`studentId`, `sessionId`, `timestamp`, `status`)
- `questions/{subjectId}/questions/{questionId}` — question bank (`questionText`, `options[]`, `correctAnswer`, `difficulty`)
- `quizzes/{userId}/attempts/{quizId}` — attempts (`score`, `difficulty`, `answers[]`, `completedAt`, `subjectId`)
- `riskAnalysis/{userId}` — `riskLevel`, `attendanceRate`, `scoreAverage`, `notes`, `updatedAt`
- `payments/{userId}` — summary (`balanceDue`, `currency`)
- `payments/{userId}/records/{recordId}` — receipts (`amount`, `description`, `status`, `paidAt`, `createdAt`)
- `subjects/{subjectId}` — catalog
- `announcements/{id}` — campus-wide posts

## 6) First-run demo content

1. Register a user with role **Admin** (demo only — lock this down in production).
2. Open **Admin console** from the home dashboard and tap **Seed demo curriculum** (subjects, CS101 question bank, announcement, and your personal schedule/grades).
3. Register or use a **Student** account (students auto-enroll in `class_cs101` on signup).
4. As **Teacher**, open **Generate class QR** (defaults: `class_cs101` / `cs101`), show the QR to a student device.
5. As **Student**, tap **Scan attendance QR** and scan the JSON payload.

## 7) Run

```bash
flutter pub get
flutter run
```

## 8) Platform notes

- **Android**: `minSdk` is **23** for scanner + Firebase stack. Camera, location, and notification permissions are declared in `AndroidManifest.xml`.
- **iOS**: add `NSCameraUsageDescription`, `NSLocationWhenInUseUsageDescription`, and notification keys in `Info.plist` before shipping.
- **GPS gate** on attendance is optional and uses coordinates in `lib/core/constants/app_constants.dart` (`CampusGeo`).

## 9) Architecture

- **Riverpod** for DI and reactive auth/profile streams
- **GoRouter** for navigation + auth refresh redirects
- **Feature-first** folders under `lib/features/*` with shared `lib/services`, `lib/models`, `lib/widgets`, `lib/core`

## License

Provided as sample/educational code for your SmartSEAIT / campus deployment.
