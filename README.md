# Bug Tracker

A Flutter app for tracking software bugs. Each user logs in and gets their own list of bugs, saved online with Firebase.

## Screenshots

<img src="screenshots/login.png" width="220"> <img src="screenshots/list.png" width="220"> <img src="screenshots/details.png" width="220"> <img src="screenshots/dashboard.png" width="220">

## Features

- Register and login with email and password (Firebase Authentication)
- Bugs are saved online per user (Cloud Firestore) and update in real time
- Add a bug with a title and severity (Low, Medium, High)
- Bug details with description, status (Open, In Progress, Fixed) and steps to reproduce
- Edit and delete bugs
- Search by title and filter by status, with a count on each filter
- Dashboard with status counts and severity bars
- Security rules so users can only read and write their own bugs
- Unit tests for the bug model

## Built with

- Flutter and Dart
- GetX for state management and navigation
- Firebase Authentication and Cloud Firestore

## Project structure

```
lib/
├── main.dart
├── models/        Bug model
├── controllers/   AuthController, BugController (GetX)
└── screens/       login, bug list, bug details, dashboard
test/              unit tests
```

## How to run

1. Install Flutter: https://docs.flutter.dev/get-started/install
2. Clone the project and run `flutter pub get`
3. Create your own Firebase project with Email/Password login and Cloud Firestore
4. Connect it with `flutterfire configure`, which creates `lib/firebase_options.dart`
5. Run `flutter run`

Firestore rules used:

```
match /users/{userId}/bugs/{bugId} {
  allow read, write: if request.auth != null && request.auth.uid == userId;
}
```

## Tests

```
flutter test
```

## Planned

- Forgot password
- Attach screenshots to a bug
- Assign bugs and add comments