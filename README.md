# TODO Application

A Flutter to-do app with a date timeline. Add, edit, complete, and delete tasks stored in Cloud Firestore. The app supports Arabic and English, and light and dark themes.

| Task list | Settings |
| --- | --- |
| ![Task list](screenshots/1.jpg) | ![Settings](screenshots/2.jpg) |

## Run locally

Use Flutter stable and a Firebase project with Cloud Firestore enabled. For Android, replace `android/app/google-services.json` with the config for your own test project. For iOS, add that project's `GoogleService-Info.plist` to `ios/Runner` in Xcode. Running on the web also requires a registered web app and explicit Firebase options at initialization.

```sh
flutter pub get
flutter run
```

Firestore starts online and uses its SDK cache when available. This demo has no sign-in and is not set up for private, per-user tasks. Use a test project for development; don't open production Firestore rules to make the demo work.

## Checks

```sh
flutter analyze
flutter test
```

CI also checks the Android debug build. The model, startup, and task list tests do not contact a live Firebase project.
