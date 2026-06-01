# QuizMaster

A timed multiple-choice quiz app built with Flutter (Material 3). **Fully
offline** — no backend, no accounts, no internet required.

- Pick a category, answer 10 randomized questions with a 15-second timer each.
- Correct answers light up green, wrong ones red, and the quiz auto-advances.
- Scores are saved to a per-device leaderboard.
- 5 categories · 56 questions · system/light/dark themes · haptics + optional sounds.

## Downloads

Prebuilt artifacts are published on the
[**Releases page**](../../releases) — APK (Android), zipped web bundle, and
a Windows zip. They're produced automatically by GitHub Actions on every
tag push (`v*.*.*`). Note that the Android APK is signed with Flutter's debug
key, so it's sideload-only (not Play-Store ready).

## Tech stack

- **Flutter** (latest stable) / **Dart 3**
- **provider** for state management
- **shared_preferences** for local leaderboard + theme persistence
- **audioplayers** for optional sound effects
- Material 3 with a seeded indigo color scheme

## Project layout

```
lib/
  main.dart                # entry point; sets up MultiProvider + MaterialApp
  app_theme.dart           # Material 3 light/dark themes
  models/                  # QuizCategory, Question, Score (with fromJson)
  services/
    quiz_data_service.dart # loads questions.json, reads/writes scores
    sound_service.dart     # optional correct/wrong sounds
  providers/
    quiz_provider.dart     # ChangeNotifier; timer + scoring + state machine
    theme_mode_provider.dart # cycles + persists system/light/dark
  screens/                 # home, quiz, results, leaderboard
  widgets/                 # answer tile, progress bar, timer ring, etc.
assets/
  questions.json           # 5 categories, 56 questions — bundled into the APK
  sounds/                  # drop correct.mp3 / wrong.mp3 here for SFX
```

## Setup

If you just want to install the app, grab the latest APK from the
[**Releases**](../../releases) page — no setup needed.

If you want to build from source:

### 1. Install Flutter

Follow https://docs.flutter.dev/get-started/install for your OS, then verify:

```sh
flutter doctor
```

### 2. Scaffold platform folders

```sh
flutter create .
```

Adds `android/`, `ios/`, `web/`, `windows/` folders around the existing
`lib/` and `pubspec.yaml`.

### 3. Run

```sh
flutter pub get
flutter run               # pick a device when prompted
flutter run -d chrome     # web
flutter run -d windows    # Windows desktop
```

## How it works

- **Home screen** loads categories from `assets/questions.json` via
  `QuizDataService.fetchCategories()` and lets the user pick one.
- **Quiz screen** asks `QuizProvider.startQuiz()`, which fetches up to 10
  questions for the category, shuffles them client-side, and runs a 1-second
  timer that counts down from 15. Picking an option or letting the timer hit
  zero reveals the correct answer (green) and any wrong selection (red),
  then auto-advances after ~1.2s.
- **Results screen** shows score / total, percent, and time taken, plus
  inputs to save the score.
- **Leaderboard** reads the top 10 (or top 10 in a category) from
  shared_preferences, sorted by score desc. Pull-to-refresh.

The data layer (`lib/services/quiz_data_service.dart`) is the single seam
between the app and storage — swap it out if you ever want to move to a real
backend like Supabase or Firebase.

## Sound effects

The app plays a short sound on correct/wrong answers (and timeouts). Files
are **not bundled** — you supply your own:

1. Drop two short clips (`.mp3`, `.wav`, or `.ogg`) at:
   - `assets/sounds/correct.mp3`
   - `assets/sounds/wrong.mp3`
2. `flutter pub get` and rebuild. (`assets/sounds/` is already registered in
   `pubspec.yaml`.)

If you skip this, the `SoundService` methods just no-op — the app still
works, just silently. To disable sounds at runtime, set
`SoundService.instance.enabled = false;`.

## Customizing the question bank

Edit `assets/questions.json` directly. Each question needs:

| field           | example                          |
|-----------------|----------------------------------|
| id              | unique integer                    |
| category_id     | FK into `categories[].id`         |
| question_text   | `What is 2 + 2?`                  |
| option_a..d     | `3`, `4`, `5`, `22`               |
| correct_option  | `A` / `B` / `C` / `D`             |
| difficulty      | `easy` / `medium` / `hard`        |

Add new categories the same way under the `categories` array, then add
questions that reference the new `category_id`. Rebuild the app — they'll
show up on next launch.

## Releases

Tagging a `v*.*.*` ref triggers `.github/workflows/build.yml` to build an
Android APK, a web bundle, and a Windows zip, then publishes them all on
GitHub Releases. Cut a new release:

```sh
git tag v0.1.2
git push origin v0.1.2
```

About 6 minutes later your artifacts are downloadable at
`github.com/YOUR_USER/quizmaster/releases/tag/v0.1.2`.
