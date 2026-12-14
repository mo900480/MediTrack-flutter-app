# MediTrack

MediTrack is a responsive Flutter health organizer for medication schedules,
appointments, and medical records. It also searches the live OpenFDA drug-label
API. It is an organizer and information tool, not a medical advice or
prescribing application.

## Features

- Email/password sign-up, sign-in, password reset, and sign-out with Firebase
  Authentication.
- Per-user, real-time medicines and appointments in Cloud Firestore.
- Medicine and appointment create, edit, and delete operations.
- Daily local medicine reminders on Android for medicines with `Daily`
  frequency. Other frequency choices are saved but do not receive automatic
  reminders; the app shows this limitation. Reminder notification IDs are
  derived consistently from the corresponding Firestore document IDs.
- Medical-record upload and deletion through Firebase Storage. Uploads use
  in-memory bytes, so the same flow supports Android and Web; files are limited
  to 20 MB.
- OpenFDA drug-label search with encoded queries, typed results, empty/error
  states, and retry.
- Provider state management, responsive Material 3 screens, loading states,
  empty states, and retryable data-load errors.
- Firebase security rules in `firestore.rules` and `storage.rules`.

Web intentionally does not schedule local notifications. Medicines, their
reminder times, Firebase data, and file uploads remain available; the operating
system notification feature is Android-only.

## Requirements

- Flutter stable and Dart (the project is tested with Flutter 3.47.5 / Dart
  3.13.4).
- Google Chrome for Web.
- For Android builds: Android SDK, Java 17, and accepted Android SDK licenses.
- A Firebase project for authentication, Firestore, and Storage features.
- Node.js/npm and Firebase CLI only if you want to deploy the checked-in
  Firebase rules from the command line.

## Run in Web or Android

From the project directory:

```shell
flutter pub get
flutter run -d chrome
```

With an Android device or emulator connected:

```shell
flutter run -d android
```

Build commands:

```shell
flutter build web
flutter build apk --debug
```

The Web build itself works before Firebase is configured and shows a setup
screen. Authentication, Firestore, and Storage operations require your own
Firebase project and its generated app options.

## Connect your Firebase project

No Firebase credentials or project IDs are included. The checked-in
`lib/firebase_options.dart` is an explicit placeholder, not a working
configuration. Complete these steps:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. In **Authentication → Sign-in method**, enable **Email/Password**.
3. Create a **Cloud Firestore** database.
4. Create/enable the default **Cloud Storage** bucket.
5. Install and sign in to Firebase CLI if you plan to deploy rules:

   ```shell
   npm install -g firebase-tools
   firebase login
   ```

6. Install FlutterFire CLI and configure the Android and Web apps:

   ```shell
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=android,web
   ```

   Select your Firebase project. For Android, register the application ID
   `com.example.meditrack`; for Web, register a Web app. FlutterFire replaces
   the placeholder with your project-specific `lib/firebase_options.dart`.
   Do not substitute made-up values. If you choose a different Android
   application ID, update `android/app/build.gradle.kts` and register that
   same ID in Firebase.

7. Select your Firebase project for the Firebase CLI and deploy the included
   per-user rules:

   ```shell
   firebase use --add
   firebase deploy --only firestore:rules,storage
   ```

   Alternatively, publish `firestore.rules` in the Firestore Rules tab and
   `storage.rules` in the Storage Rules tab. Review and test rules before
   production use. They restrict data and files to the authenticated owner;
   Storage also rejects files larger than 20 MB.

8. Restart the app:

   ```shell
   flutter run -d chrome
   ```

   You can also use `flutter run -d android`. The app has no dependency on
   `google-services.json`; FlutterFire-generated Dart options configure both
   targets.

The placeholder causes a clear Firebase setup screen rather than a crash.
Authentication, medicines, appointments, and records are unavailable until
Firebase is configured and the rules are deployed.

## Application structure

```text
lib/
  models/       Typed medicine, appointment, and OpenFDA models
  providers/    Provider state for API search
  screens/      Authentication, home, medicines, appointments, records, search
  services/     Firebase, notifications, and OpenFDA integration
  widgets/      Shared retry/error state
test/           Model, API, reminder-ID, and startup tests
firestore.rules
storage.rules
```

## API and error behavior

Medicine search uses OpenFDA's drug-label endpoint. Search terms are escaped
for the label query and URL-encoded as query parameters. Missing label fields
are shown as “Not listed”; a 404 is treated as an empty result. Timeouts,
unavailable connections, malformed JSON, and other HTTP errors have visible
error states and retry actions. FDA label data may be incomplete or unsuitable
for an individual's care.

## Notifications

Android requests notification permission and uses the device's timezone for
daily schedules. Reminders use inexact scheduling so no exact-alarm permission
is requested. Android can delay inexact reminders according to OS power
policies. Web safely skips local notification initialization and scheduling.

## Requirements/bonus status

The core guidelines' connected screens, modular structure, Firebase
integration, live API, typed models, Provider state management, responsive
layouts, and error/retry states are implemented in source. Firebase-backed
features still require your Firebase setup and cannot be verified against a
real project until then.

No optional advanced bonus is claimed: this project does not implement chat,
video calling, Cloud Functions/FCM, on-device AI/ML, or an equivalent advanced
feature. Local Android reminders are not FCM push notifications.

## Validation before submission

Run the following commands from the project root on a machine with Flutter and
the Android toolchain installed:

```shell
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

Do not report a command as passed until it has completed successfully on your
machine. Firebase end-to-end flows must also be tested with your own configured
Firebase project and published security rules. Test account creation, sign-in,
password reset, sign-out, medicine CRUD, appointment CRUD, record upload/delete,
API success/no-result/offline/timeout behavior, and Android reminder delivery.

## Medical disclaimer

MediTrack does not diagnose, prescribe, or check drug interactions. Do not
start, stop, or change a medicine based on this app or OpenFDA label text.
Confirm medical decisions with a licensed clinician or pharmacist.
