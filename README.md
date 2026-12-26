# habit_fire

Upwork portfolio demo: a small **Flutter + Riverpod + Firebase Auth + Cloud Firestore** habit tracker.

Sign in with email/password, then add, complete, and delete habits. The same account sees the same list on another device.

Architecture notes: [`docs/architecture.md`](docs/architecture.md).

## Screenshots

<p>
  <img src="docs/screenshots/01-login.jpg" alt="Login page" width="220" />
  <img src="docs/screenshots/02-empty.jpg" alt="Empty habit list" width="220" />
  <img src="docs/screenshots/03-add-habit.jpg" alt="Add habit dialog" width="220" />
  <img src="docs/screenshots/04-list.jpg" alt="Habit list with one item marked done" width="220" />
  <img src="docs/screenshots/05-wrong-password.jpg" alt="Wrong email or password message" width="220" />
</p>

## Features

- Email/password register, sign in, and sign out
- Auth gate: signed-out users see the login page; signed-in users see Home
- Per-user habits in Firestore at `users/{uid}/habits/{id}`
- Visible errors for wrong password, network failure, and permission issues

## Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) (stable) with Windows desktop and/or Android support
- A Firebase project with:
  - Authentication → Email/Password enabled
  - Cloud Firestore created
  - Rules that only allow a signed-in user to read/write their own `users/{uid}/habits/{habitId}` path

This repo is already wired to Firebase project **`habit-fire-b9d04`** via FlutterFire (`lib/firebase_options.dart`, `android/app/google-services.json`).

If you use a different Firebase project, install the official CLIs and reconfigure:

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
flutterfire configure --project=<your-project-id> --platforms=android,windows
```

Use only official Flutter, Dart, pub.dev, and Firebase channels.

## Setup

```bash
git clone https://github.com/l13768270803-lang/habit_fire.git
cd habit_fire
flutter pub get
```

## Run

Windows:

```bash
flutter run -d windows
```

Android (device or emulator):

```bash
flutter devices
flutter run -d <android-device-id>
```

## Demo path

1. Register with an email and password (at least 6 characters).
2. Add a habit.
3. Mark it done, then delete it.
4. Sign out, sign in again, and confirm the list is still there.

## Check

```bash
flutter analyze
flutter test
```
