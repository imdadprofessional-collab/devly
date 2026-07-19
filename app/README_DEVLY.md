# Devly app — build notes

Flutter app implementing the screens from `../design/ui-ux-concept.html`. This
note explains what's real vs. stubbed so it's obvious what's left before this
is a shippable product — see `../docs/03-tech-architecture.md` for the full
plan.

## Run it

```
flutter pub get
flutter run -d <device>   # an Android emulator/device, once the Android SDK is set up
```

No backend account is required to run and click through the whole app —
everything below is either real local logic or an honest stub.

## What's real

- **Full navigation flow**: track picker → daily goal → home (path/IDE/ranks/profile
  tabs) → lesson → certificate, via `go_router` (`lib/routing/app_router.dart`).
- **Interactive lesson engine**: `lib/features/lesson/lesson_screen.dart` loads
  real lesson content from `assets/content/python_basics_unit1.json` (schema
  matches `docs/03-tech-architecture.md` §3), renders syntax-highlighted code
  with a tappable blank, validates the selected answer, and awards XP.
- **Progress state**: `lib/state/progress_provider.dart` (Riverpod) tracks XP,
  streak, and completed lessons in memory; the learning path screen reflects it
  live (locked/current/done nodes update as you complete lessons).
- **Syntax highlighter**: `lib/theme/code_highlighter.dart`, a small
  Python-flavored tokenizer good enough for lesson-sized snippets.
- **Design system**: `lib/theme/tokens.dart` + `app_theme.dart` port the exact
  palette/type tokens from the UI/UX concept, including the light-onboarding /
  dark-core-app split. Fonts (Sora, JetBrains Mono) are bundled as assets, not
  fetched at runtime — offline-safe by default.
- **IDE "Run"** (`lib/features/ide/ide_screen.dart`) is a real, editable
  code editor (syntax-highlighted while you type, via a custom
  `TextEditingController`) that actually calls a Piston-compatible execution
  service through `PistonExecutionRepository` — see "What's stubbed" below
  for why it shows an explainer instead of output out of the box.

## What's stubbed (and why)

Firebase is the chosen backend and its client + server code is written
(`lib/services/firebase/`, `firestore.rules`, `../functions/`) — but none of
it is deployed or wired into the running app yet, because it's blocked on a
real Firebase project (needs a human Google login — see
`docs/03-tech-architecture.md` "Provisioning the real project"). Until then:

- **IDE "Run"** calls a real, tested HTTP client (`PistonExecutionRepository`,
  see `lib/services/execution/README.md`) — but no execution service is
  deployed yet (`EXECUTION_SERVICE_URL` is unset by default), so it shows an
  honest "not configured" message rather than fake output. See
  `../execution-service/README.md` for the two ways to stand one up.
- **"Ask AI"** panels are static copy, not a live call to the `askAiTutor`
  Cloud Function (written, typechecked, not deployed — see `../functions/`).
- **Paywall "Start free trial"** shows an explanatory snackbar instead of
  starting a real purchase — needs RevenueCat + Play Billing, plus the
  `revenueCatWebhook` function (also written, not deployed) to sync entitlement.
- **Leaderboard** is fixed demo data — the `onXpWrite` function that would
  maintain a real one is written but not deployed.
- **No persistence** — progress resets on app restart. `CloudProgressRepository`
  (Firestore-backed, matching `ProgressState`) exists but isn't called from
  `ProgressNotifier` yet — see `lib/services/firebase/README.md` for the
  exact activation steps once a real project exists.
- **Certificate "Share"** shows a snackbar instead of a real share sheet/export.

## Content

Three Unit-1 "Getting Started" tracks exist, each 12 lessons ending in a
capstone project that unlocks the certificate screen:

- `assets/content/python_basics_unit1.json`
- `assets/content/javascript_basics_unit1.json`
- `assets/content/html_css_basics_unit1.json`

The track picked in onboarding drives which one loads — see
`contentPathForTrack()` / `trackDisplayName()` in `lib/data/content_repository.dart`
and `activeUnitProvider` in `lib/state/progress_provider.dart`, which every
screen (path, lesson, certificate) watches instead of a hardcoded track.
`lib/theme/code_highlighter.dart`'s `highlightCode()` is track-aware too
(Python/JS share a tokenizer with different keyword sets; HTML/CSS gets its
own lightweight tag/attribute/property tokenizer) — see
`test/code_highlighter_test.dart` for the coverage on each.

SQL is on the roadmap (`docs/01-product-strategy.md` Phase 2) but has no
content yet, so it's shown disabled ("Soon") in onboarding rather than
silently falling back to Python content under a "SQL Path" label.

Beyond Unit 1 (units 2+ for each track, and the SQL track itself) still needs
writing — same JSON schema, new files under `assets/content/`, wire a new
path into `_trackContentPaths` in `content_repository.dart`.

## Platforms enabled

`android` and `linux` (Linux is dev/CI-only, for headless verification — see
`linux/runner/my_application.cc`, which is deliberately sized like a phone
window, not a desktop app). Run `flutter create --platforms=ios .` later to
add iOS once that's actually on the roadmap.
