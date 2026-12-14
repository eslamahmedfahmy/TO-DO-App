# TODO Application

A Flutter to-do app. You add a task with a title, a description and a date, see the tasks on a
horizontal date timeline, mark them done, edit them and delete them. Tasks live in Cloud Firestore.
The app switches between Arabic and English, and between a light and a dark theme.

### What did I learn?
1. New Widgets
2. Using multiple Providers which depened my understanding of State Management
3. How to work with DateTime.
4. How to make CRUD apps using Local Storage(Firestore)
5. An introduction to Firebase
6. How to organize the code and seprate the UI from logic

### Screenshots

![Alt text](screenshots/1.jpg)
-------------------
![Alt text](screenshots/2.jpg)

These two are phone screenshots from the author's own run, not captures of a web build.

## Requirements

- Flutter stable with Dart SDK `>=3.4 <4.0`
- A Firebase project with Cloud Firestore enabled. The repo carries
  `android/app/google-services.json` for the project the app was built against; to use your own,
  replace that file with yours from the Firebase console.

## Run

```bash
flutter pub get
flutter run
```

Android needs no extra step: the Google Services Gradle plugin reads `google-services.json`.
For iOS, add `GoogleService-Info.plist` to `ios/Runner` from the same Firebase project.

Firestore rules must allow the reads and writes the app makes (`tasks` collection). This is a
demo app with no authentication, so the rules are what keeps the data safe.

## Project layout

```
lib/main.dart                  app entry, Firebase init, providers
lib/models/task_model.dart     the task document and its Firestore mapping
lib/services/                  Firestore reads and writes
lib/providers/                 list and app-config state (Provider)
lib/screens/                   home, add task, edit task
lib/tabs/                      task list, settings (theme, language)
lib/l10n/                      generated localizations (from the .arb files)
```

## Verification

Checked on this branch:

- `flutter analyze`: no issues. The cleanup fixed 74 of them in code, with no new `// ignore`
  comments: the localization imports now point at the generated files in `lib/l10n` instead of the
  removed `flutter_gen` package, the `material_ui` / `cupertino_ui` migration, `WidgetStatePropertyAll`
  and `withValues` instead of the deprecated members, and one pre-existing ignore at the top of
  `task_model.dart` removed because it was no longer needed.
- `flutter test`: 3 tests pass, covering `TaskModel`'s Firestore mapping both ways and its defaults.
  The project had no tests before, so the CI workflow's test step had nothing to run.
- `.github/workflows/flutter.yml` runs pub get, analyze, the tests and a debug APK build; the first
  push is its first real run.

- A web target was added (`web/`, from the same Flutter template) so the app can be built and looked at
  in a browser. The first build failed inside `flutter_slidable` 3.0.0, which uses APIs this Flutter
  removed (`hashValues`, a `primary` parameter), so the dependency moved to 3.1.x. After that
  `flutter build web --release` finishes and writes `build/web`.
- Android was still on the pre-2023 Gradle setup, which current Flutter refuses to build, so CI's APK
  step would have failed. Moved to Gradle 9.5.0 / AGP 9.3.1 / Kotlin 2.4.20 with the same
  applicationId and namespace.

## Dependency notes

- `firebase_core` moved from 2.16 to 4.1.1 and `cloud_firestore` from 4.9.2 to 6.0.2. The old
  `cloud_firestore` 4.9.3 declares custom `BuildConfig` fields, which AGP 9 has disabled by default, so the
  Android build failed with "defaultConfig contains custom BuildConfig fields, but the feature is disabled".
  The app's own code needed no change for the bump; analyzer and tests stayed clean.
- `shared_preferences` moved from 2.2.1 to 2.5.x because `shared_preferences_android` 2.2.1 still registers
  itself with `PluginRegistry.Registrar`, which the current Android embedding removed, so the APK step failed
  with "cannot find symbol".
- `win32` is pinned to 5.15.0 in `dependency_overrides`: the 5.0.9 that `path_provider_windows` and
  `shared_preferences_windows` pull in uses `UnmodifiableUint8ListView`, which this Dart SDK removed, and the
  Android build compiles the Dart code, so it failed on a Windows-only package.
- `flutter_native_splash` moved from 2.3.2 to 2.4.x: 2.3.3 ships an Android library whose AAR metadata does not
  satisfy the current compile SDK ("20 issues were found when checking AAR metadata"), which failed the APK step.
- `flutter_slidable` moved from 3.0.0 to 3.1.x because 3.0.0 uses APIs this Flutter removed (`hashValues`,
  a `primary` parameter), which broke the web build inside the dependency.

## No screenshots, and why

**This README includes no screenshots.** The app talks to Firebase, and `lib/main.dart` calls
`Firebase.initializeApp()` with no options, so a web build has nothing to connect to and renders nothing
until the Firebase project (`to-do-route`, from `android/app/google-services.json`) has a registered web
app and the app is given its config. Registering that web app is a Firebase console change, and it was not
made here, so there is no honest capture to show. Adding it is the one step left:

1. In the Firebase console for `to-do-route`, add a Web app.
2. Copy its config into the app (`flutterfire configure`, or a small init script in `web/index.html`).
3. `flutter build web --release` and capture the screens.

Also not checked on this branch: the app running against Firestore, which needs the same project and
network.
