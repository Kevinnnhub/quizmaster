# QuizMaster

A timed multiple-choice quiz app built with Flutter (Material 3) and Supabase.

- Pick a category, answer 10 randomized questions with a 15-second timer each.
- Correct answers light up green, wrong ones red, and the quiz auto-advances.
- Save your final score to a global leaderboard pulled live from Supabase.

## Downloads

Prebuilt artifacts are published on the
[**Releases page**](../../releases) — APK (Android), zipped web bundle, and
a Windows zip. They're produced automatically by GitHub Actions on every
tag push (`v*.*.*`). Note that the Android APK is signed with Flutter's debug
key, so it's sideload-only (not Play-Store ready).

## Tech stack

- **Flutter** (latest stable) / **Dart 3**
- **Supabase** (PostgreSQL + PostgREST) for questions, categories, and scores
- **provider** for state management
- **Material 3** with a seeded indigo color scheme

## Project layout

```
lib/
  main.dart              # entry point; initializes Supabase
  app_theme.dart         # Material 3 theme
  models/                # Category, Question, Score
  services/              # supabase_service.dart (single source of DB calls)
  providers/             # quiz_provider.dart (ChangeNotifier; timer + scoring)
  screens/               # home, quiz, results, leaderboard
  widgets/               # answer tile, progress bar, timer ring, etc.
supabase/
  schema.sql             # CREATE TABLE + RLS policies
  seed.sql               # 3 categories x 6 questions
```

## Setup

### 1. Create the Supabase project

1. Go to [supabase.com](https://supabase.com) → New Project.
2. Once provisioned, open **Project Settings → API** and copy:
   - **Project URL**
   - **anon public** key

### 2. Create the database schema and seed data

1. In the Supabase dashboard, open **SQL Editor → New query**.
2. Paste the contents of `supabase/schema.sql` and click **Run**.
3. New query again — paste `supabase/seed.sql` and click **Run**.
4. Verify the tables under **Table Editor**: you should see `categories`,
   `questions`, `scores` with rows in the first two.

### 3. Install Flutter

If you don't already have it:

- Windows: <https://docs.flutter.dev/get-started/install/windows>
- macOS:   <https://docs.flutter.dev/get-started/install/macos>
- Linux:   <https://docs.flutter.dev/get-started/install/linux>

Then verify with:

```sh
flutter doctor
```

### 4. Scaffold the platform folders

This repo only ships the cross-platform `lib/` and `supabase/` folders.
From the project root, run:

```sh
flutter create .
```

That adds `android/`, `ios/`, `web/`, `windows/`, etc. without overwriting
`lib/` or `pubspec.yaml`.

### 5. Wire in your Supabase credentials

Credentials live in a **`.env`** file bundled as a Flutter asset (gitignored).
Copy the example and fill it in:

```sh
cp .env.example .env
# then edit .env:
#   SUPABASE_URL=https://YOUR_PROJECT.supabase.co
#   SUPABASE_ANON_KEY=YOUR_ANON_PUBLIC_KEY
```

For **CI / release builds**, the GitHub Actions workflow writes the same `.env`
file on the runner from repo secrets. Add these once at
`https://github.com/YOUR_USER/YOUR_REPO/settings/secrets/actions`:

| Secret name         | Value                                      |
|---------------------|--------------------------------------------|
| `SUPABASE_URL`      | Project URL (e.g. `https://abc.supabase.co`) |
| `SUPABASE_ANON_KEY` | anon public key (the long `eyJ...` string)  |

### 6. Run

```sh
flutter pub get
flutter run            # pick a device when prompted, or:
flutter run -d chrome  # web
flutter run -d windows # desktop
```

## How it works

- **Home screen** loads categories with `SupabaseService.fetchCategories()`
  and lets the user pick one.
- **Quiz screen** asks `QuizProvider.startQuiz()`, which fetches up to 10
  questions, shuffles them client-side, and runs a 1-second timer that
  counts down from 15. Picking an option or letting the timer hit zero
  reveals the correct answer (green) and any wrong selection (red),
  then auto-advances after ~1.2s.
- **Results screen** shows score / total, percent, and time taken, plus
  inputs to save the score.
- **Leaderboard** pulls the top 10 (or top 10 in a category) sorted by
  score desc, with pull-to-refresh.

All loading and error states render `LoadingView` / `ErrorView` widgets so
the app stays usable without internet — you'll see a "Try again" button
instead of a crash.

## Sound effects

The app plays a short sound when you answer correctly and a different one on
wrong answers / timeouts. The audio files are **not bundled** in the repo — you
supply your own so you can pick something you like (and avoid copyright issues).

1. Pick two short clips (`.mp3`, `.wav`, or `.ogg`) — a chime/ding for correct
   and a buzz/thud for wrong. Free options on
   [freesound.org](https://freesound.org), [mixkit.co](https://mixkit.co), etc.
2. Save them as:
   - `assets/sounds/correct.mp3`
   - `assets/sounds/wrong.mp3`
3. `flutter pub get` and rebuild. (No `pubspec.yaml` change needed —
   `assets/sounds/` is already registered.)

If you skip this, the `SoundService` methods just no-op — the app still works,
just without sound. To disable sounds globally at runtime, set
`SoundService.instance.enabled = false;`.

## Customizing the question bank

Add more rows to `questions` via the Supabase Table Editor or another
seed file. Each row needs:

| column         | example                          |
|----------------|----------------------------------|
| category_id    | (FK to `categories.id`)          |
| question_text  | `What is 2 + 2?`                 |
| option_a..d    | `3`, `4`, `5`, `22`              |
| correct_option | `B`                              |
| difficulty     | `easy` / `medium` / `hard`       |

The app fetches up to 10 randomized questions per quiz; if a category has
fewer than 10, you'll just play through whatever is there.

## Troubleshooting

- **"Supabase not configured" screen** — `supabaseUrl` or `supabaseAnonKey`
  is still the placeholder in `lib/services/supabase_service.dart`.
- **Empty leaderboard / categories** — run `supabase/seed.sql` and confirm
  the rows are visible in the Table Editor.
- **`row violates row-level security policy`** when saving a score —
  re-run `supabase/schema.sql`; the policies at the bottom must be applied.
- **CORS errors on web** — in Supabase **Project Settings → API**, add
  your dev origin (e.g. `http://localhost:PORT`) to the allowed list.
