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

Not checked on this branch: the app running against Firestore (that needs a Firebase project and
network), and the web build, because the project has no `web/` directory. A web build would also
need a Firebase web app registration, which is a change to the project's Firebase console.
