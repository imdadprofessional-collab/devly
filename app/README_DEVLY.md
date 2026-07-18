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

## What's stubbed (and why)

These all need an account/service from the "what I need from you" list before
they can be real — see `docs/03-tech-architecture.md` §1 for the specific
services (Firebase/Supabase, Anthropic API, RevenueCat, a sandboxed code-exec
service):

- **IDE "Run"** (`lib/features/ide/ide_screen.dart`) shows fixed demo output,
  not a real interpreter. Wiring this up requires the sandboxed execution
  service — **never execute arbitrary user code unsandboxed**, see the tech doc.
- **"Ask AI"** panels are static copy, not a live Claude API call. Needs the
  AI proxy (server-side, so API keys never ship in the client).
- **Paywall "Start free trial"** shows an explanatory snackbar instead of
  starting a real purchase — needs RevenueCat + Play Billing.
- **Leaderboard** is fixed demo data — needs the backend's user/progress service.
- **No persistence** — progress resets on app restart. Needs the same backend.
- **Certificate "Share"** shows a snackbar instead of a real share sheet/export.

## Content

Only `assets/content/python_basics_unit1.json` exists so far (12 lessons,
Python "Getting Started" unit, ending in a capstone project that unlocks the
certificate screen). JavaScript, HTML/CSS, and the rest of the Python path
from `docs/01-product-strategy.md`'s content roadmap still need writing —
same JSON schema, new files, register them in `pubspec.yaml` assets and add a
loader/provider next to `pythonUnit1Provider` in `lib/state/progress_provider.dart`.

## Platforms enabled

`android` and `linux` (Linux is dev/CI-only, for headless verification — see
`linux/runner/my_application.cc`, which is deliberately sized like a phone
window, not a desktop app). Run `flutter create --platforms=ios .` later to
add iOS once that's actually on the roadmap.
