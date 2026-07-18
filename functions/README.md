# Devly Cloud Functions

Three functions, matching the architecture in `../docs/03-tech-architecture.md` §1–2:

- **`askAiTutor`** — callable function, the only thing allowed to hold the
  Anthropic API key. Requires App Check + auth, enforces a per-user daily
  quota (5/day free, 200/day Pro) stored on `users/{uid}.aiUsage`, then
  calls Claude Sonnet 5 with a system prompt that keeps it in "explain,
  don't just answer" mode (see `docs/01-product-strategy.md`'s AI-native
  positioning).
- **`onXpWrite`** — Firestore trigger on `users/{uid}` writes. Maintains
  `leaderboards/global` (top 50 by XP) as a single denormalized document so
  the client never queries across all users (`firestore.rules` denies
  clients write access to `leaderboards/*` entirely — only this function,
  via the Admin SDK, touches it).
- **`revenueCatWebhook`** — HTTPS endpoint RevenueCat calls on subscription
  events; verifies a shared-secret bearer token, flips `users/{uid}.isPro`.

Typechecks and builds clean today (`npm run build` — verified in this repo's
dev environment with Node 22) but **isn't deployed anywhere**, because it
has nowhere to deploy to yet — see the "Provisioning the real project" steps
in `../docs/03-tech-architecture.md`.

## Local setup (once you have a real Firebase project)

```
cd functions
npm install
```

Two secrets need setting before `askAiTutor` / `revenueCatWebhook` will
actually work (never put these in code or `.env` files that get committed):

```
firebase functions:secrets:set ANTHROPIC_API_KEY
firebase functions:secrets:set REVENUECAT_WEBHOOK_SECRET
```

The second value also has to be pasted into RevenueCat's dashboard under
Project Settings → Webhooks, as the same bearer token — RevenueCat needs to
know it too, it's a shared secret, not something it derives.

## Deploy

```
firebase deploy --only functions,firestore:rules
```

(`firebase.json` at the repo root already points `firestore.rules` at
`app/firestore.rules` and wires this directory's `npm run build` as the
predeploy step, so this one command from the repo root handles both.)

## Local testing

```
npm run serve   # firebase emulators:start --only functions
```

Pair with the Firestore and Auth emulators (see `firebase.json`
`emulators` block) to exercise `onXpWrite` and `revenueCatWebhook` without
touching production data — point the Flutter app at the emulator suite via
`FirebaseFirestore.instance.useFirestoreEmulator(...)` /
`FirebaseAuth.instance.useAuthEmulator(...)` for that session, per the
[FlutterFire emulator docs](https://firebase.google.com/docs/emulator-suite/connect_and_prototype).
