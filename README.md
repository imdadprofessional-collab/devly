# Devly: Learn to Code – Python, JS, HTML

A mobile coding-education app (Android/Play Store first), positioned as a narrower, portfolio-first, AI-native alternative to Mimo.

## Contents

- [`app/`](app/) — the Flutter app itself. Onboarding, the learning path, an interactive fill-in-the-blank lesson engine across three tracks (Python/JavaScript/HTML/CSS, loading real content from `app/assets/content/`), a mobile IDE/playground mock, streaks/XP/leaderboard, the Pro paywall, and the portfolio certificate screen — all running end-to-end on real state (Riverpod). See `app/README_DEVLY.md` for what's wired up vs. stubbed and how to run it.
- [`app/lib/services/firebase/`](app/lib/services/firebase/) + [`functions/`](functions/) — the backend, chosen and built (Firebase: Auth, Firestore, Cloud Functions, App Check, Crashlytics, FCM — see `docs/03-tech-architecture.md` for why), but **not deployed or wired into the running app yet** — it's blocked on a real Firebase project, which needs a human Google login. See the READMEs in both directories for exactly what's ready vs. what's left.
- [`execution-service/`](execution-service/) — the sandboxed code-execution service (self-hosted Piston) backing the IDE's "Run" button. Unlike the Firebase backend, the client side of this **is wired in and tested** (`app/lib/services/execution/`); what's missing is a deployed instance to point it at — see its README for a self-hosted option and a lower-effort closed-beta bridge.
- [`design/ui-ux-concept.html`](design/ui-ux-concept.html) — the original 9-screen UI/UX concept the app UI is built from (open in a browser).
- [`docs/01-product-strategy.md`](docs/01-product-strategy.md) — vision, competitive positioning, target audience, monetization model, content roadmap, success metrics, risks.
- [`docs/02-aso-marketing.md`](docs/02-aso-marketing.md) — Play Store listing copy, keyword strategy, screenshot/video plan, pre-launch through growth-loop marketing plan, budget tiers.
- [`docs/03-tech-architecture.md`](docs/03-tech-architecture.md) — Flutter-based stack decision, architecture, content pipeline, Play Store policy/compliance checklist (billing, data safety, age/kids policy, account deletion, GDPR/CCPA), roadmap and rough team/cost, and the retention/LTV gates that should decide when to scale spend.

## Suggested reading order

1. `docs/01-product-strategy.md` — the "why" and the numbers that actually determine revenue.
2. `design/ui-ux-concept.html` — the "what," as a design concept.
3. `app/` — the "what," as running code.
4. `docs/03-tech-architecture.md` — the "how" and the compliance conditions that gate a real Play Store launch.
5. `docs/02-aso-marketing.md` — how people find it once it's live.
