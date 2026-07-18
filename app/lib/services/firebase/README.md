# Firebase integration — status

**Not wired into the running app.** `main.dart` never calls
`Firebase.initializeApp()`, and nothing in `lib/features/` imports anything
from this directory yet. Two concrete reasons, not just caution:

1. **No real project exists yet.** `lib/firebase_options.dart` is a
   placeholder with fake keys (see the comment at its top) — provisioning
   the real one needs a human Google login, which can't happen from an
   unattended session. See docs/03-tech-architecture.md, "Provisioning the
   real project," for the exact steps.
2. **`firebase_core` has no Linux desktop implementation**, and this repo's
   only headless verification path (see `app/README_DEVLY.md` "Platforms
   enabled") is a Linux build driven by Xvfb+xdotool. Calling
   `Firebase.initializeApp()` from `main.dart` today would break that
   verification loop entirely — every future change would go unverified
   until real Android device/emulator testing exists. So it stays inert
   until there's a real project *and* a way to test it (Android
   emulator/device).

## What's here

- `auth_repository.dart` — anonymous-first auth (`ensureSignedIn`), with
  `linkWithGoogle`/`linkWithEmail` to upgrade that session to a durable
  credential later without losing its uid/progress.
- `cloud_progress_repository.dart` — Firestore mirror of the app's
  `ProgressState` (see `lib/state/progress_provider.dart`), matching the
  `users/{uid}` document shape in `docs/03-tech-architecture.md` §1.

Both are plain classes with no Riverpod provider wrapper yet, deliberately —
adding `Provider`s for something that can't run yet would just be dead code
to maintain. Add them (and a `.autoDispose` stream provider off
`CloudProgressRepository.watch()`) as part of activation, not before.

## Activating this (once a real project + Android testing exist)

1. Run `flutterfire configure` inside `app/` (or hand-fill
   `lib/firebase_options.dart` from the Firebase console) — replaces the
   placeholder file with real values.
2. In `main.dart`, before `runApp`: `WidgetsFlutterBinding.ensureInitialized()`
   then `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.
3. In `ProgressNotifier` (`lib/state/progress_provider.dart`), replace the
   hardcoded `build()` default with a call to `AuthRepository.ensureSignedIn()`
   then `CloudProgressRepository.watch()`'s first value; have every mutating
   method (`selectTrack`, `setDailyGoal`, `completeLesson`) call the matching
   `CloudProgressRepository` method too (write-through — keep the in-memory
   state as the UI's immediate source of truth, Firestore as the durable
   mirror, same pattern as most offline-first apps).
4. Deploy `functions/` (see its own README) and `app/firestore.rules`
   (`firebase deploy --only firestore:rules,functions`).
5. Re-run this repo's headless verification (`app/README_DEVLY.md`) against
   whatever platform can actually initialize Firebase at that point — Linux
   desktop can't, so this step needs an Android target.
