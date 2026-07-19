# Devly — Technical Architecture, Roadmap & Play Store Compliance

## 1. Stack decision

**Client: Flutter (Dart).** Chosen per the earlier decision to target both Android (launch platform) and iOS (later) from one codebase, with performance good enough for a code-editor widget and animated skill-tree path. State management: **Riverpod**. Local persistence/offline lesson cache: **Drift (SQLite)**.

**Backend:** a thin API layer, not a monolith — this app's backend needs are modest (auth, progress sync, subscription entitlement, content delivery, AI proxy) and shouldn't be over-built pre-revenue.

**Decision: Firebase**, over Supabase. Both were viable; Firebase wins here specifically because (a) `flutter_riverpod` + FlutterFire's official Flutter SDKs are the most mature client integration for this stack, (b) Firestore's offline persistence is built in and free, which matters for a "learn on the go, spotty connection" mobile app, and (c) one vendor covers auth, database, functions, crash reporting, and push in a single console/IAM surface — fewer moving pieces for a small team pre-revenue. Supabase's SQL/Postgres would be preferable if the roadmap needed complex relational queries (it doesn't yet — progress and content are both simple documents) or if the team already knew SQL better than NoSQL data-modeling; revisit only if that changes.

**Firebase product lineup (the specific config, not just "use Firebase"):**
- **Auth: anonymous-first.** Every install starts with `signInAnonymously()` — progress starts tracking from lesson 1 with zero signup friction — then prompts to *link* that anonymous identity to Google Sign-In or email/password at a natural moment (after finishing the first lesson, or on an exit-intent "save your progress" prompt). Forcing signup before any value is delivered measurably kills onboarding conversion; linking preserves the anonymous UID's data instead of losing it, so nothing is thrown away when the user upgrades to a real credential.
- **Cloud Firestore**, not Realtime Database — structured documents fit the progress/content model, offline persistence is automatic, and security rules scope per-user access declaratively (see `firestore.rules`).
- **Data model:** `users/{uid}` holds profile + `xp` + `streakDays` + `dailyGoalMinutes` + `selectedTrack` + a `completedLessons` map (`{lessonId: xpAwarded}`). A map field, not a subcollection, is the deliberate choice for MVP scale (a few hundred lessons per user, tops) — it's one document read for the whole path screen instead of N. Move to a subcollection only if per-lesson metadata (timestamps, attempt counts) becomes real product need.
- **Cloud Functions (Node/TypeScript), on the Blaze (pay-as-you-go) plan** — the Spark free plan blocks outbound network calls, which the AI proxy needs to reach the Claude API, so Blaze is a hard requirement, not a nice-to-have. This does mean attaching a billing method in Google Cloud Console; at MVP traffic it should cost close to $0 (Blaze keeps the same free monthly invocation/compute quota Spark has, it just allows *exceeding* it and calling external APIs). Two functions for now: `askAiTutor` (the AI proxy — see §1 AI tutor bullet below) and a Firestore-triggered `onXpWrite` that maintains a small denormalized `leaderboards/global` doc (top 50 by XP) so the client never queries across all users directly.
- **Firebase App Check**, wired to Play Integrity on Android — attached to both Firestore and the callable Functions so only requests from the real, unmodified Devly app can call the (metered, costs-real-money) AI proxy. This is the direct mitigation for the "unlimited AI help must not become unlimited API cost" risk called out below.
- **Firebase Crashlytics**, not a separate Sentry account — since Firebase is now the single vendor, consolidating crash reporting into the same console avoids a second dashboard/IAM setup for no real benefit at this stage.
- **Firebase Cloud Messaging**, driven by Cloud Functions based on streak-at-risk / re-engagement logic (see marketing doc §7) — never client-scheduled local-only reminders, since those can't be tuned or measured centrally.

- **Content delivery:** lessons authored as structured JSON (schema in §3), served from the same backend or a CDN-fronted static bucket — content is small and changes far less often than user data, so it doesn't need the same infrastructure.
- **Code execution sandbox:** never execute user-submitted code on-device unsandboxed or on a shared server process. Use an isolated, rate-limited code-execution service (self-hosted **Piston**, or a managed equivalent) — each run in its own ephemeral container with strict CPU/memory/time limits and no network access. This is a real security requirement, not boilerplate: unsandboxed code execution is a direct path to remote code execution on your own infrastructure. **Built:** `app/lib/services/execution/piston_execution_repository.dart` (tested against Piston's documented API shape) is wired into the IDE playground today, and `execution-service/docker-compose.yml` is the self-hosted Piston deployment — see `execution-service/README.md` for that plus a lower-effort public-instance bridge option for a closed beta. Deliberately kept off the Firebase stack: standing up per-submission container isolation needs a real Docker host, which Cloud Functions/Cloud Run's default sandboxing doesn't allow.
- **AI tutor:** never call the LLM provider directly from the client with an embedded API key — proxy every AI request through the `askAiTutor` Cloud Function so the key stays server-side (as a Functions secret, not committed), so usage/cost can be rate-limited per user (critical for the "unlimited AI help" Pro perk not to become unlimited API cost), and so prompts can be logged for quality/safety review. Use the Claude API (Anthropic) for the tutor — Claude Sonnet 5 for lesson-embedded hints (cheap, fast, good at "explain this error"-style prompts), reserve a stronger model only if a future "build a project with AI" mode needs deeper reasoning.
- **Subscriptions/entitlement:** integrate Google Play Billing via **RevenueCat** rather than raw Billing Library calls — it handles receipt validation, entitlement state, and (when iOS ships) App Store Billing from the same backend logic, which meaningfully reduces subscription-bug surface area. RevenueCat's webhook lands on a small Cloud Function that writes the entitlement flag onto `users/{uid}`.
- **Analytics:** a product analytics tool with funnel/retention cohorting (Amplitude, Mixpanel, or PostHog) *in addition to* Play Console's own stats — Play Console alone cannot answer "what's D7 retention by acquisition channel," which is the single most important number in the strategy doc.

**Provisioning the real project (needs a human with a Google account):** creating the live Firebase project requires an interactive Google OAuth login (`firebase login`) — that can't be done from an unattended coding session, so this step is on you. It's five minutes:
1. [console.firebase.google.com](https://console.firebase.google.com) → Add project → name it (e.g. `devly-app`) → keep Google Analytics on (it's the same Analytics integration referenced above).
2. Add an Android app inside the project using the applicationId `com.devly.devly_app` (matches `app/android/app/build.gradle.kts`) → download `google-services.json` → drop it in `app/android/app/`.
3. Build Settings → Usage and billing → upgrade to **Blaze** (needed for Cloud Functions' outbound network calls, per the AI-proxy requirement above) — a card on file, not a charge, at MVP traffic.
4. Enable: Authentication (Anonymous + Google sign-in methods), Firestore (production mode — the rules in `app/firestore.rules` lock it down, not the default "test mode"), and App Check (register the Android app with Play Integrity).
5. Either install the Firebase CLI + FlutterFire CLI yourself and run `flutterfire configure` inside `app/` (this generates `lib/firebase_options.dart` with real values, overwriting the placeholder committed here), or open Project Settings → General → "Your apps" → Android app and hand me the config values directly and I'll fill in `lib/firebase_options.dart` and wire it into `main.dart`.

Everything else — the repository code, security rules, Cloud Functions source — is already written against this plan (see `app/lib/services/firebase/`, `app/firestore.rules`, `functions/`) and ready to activate the moment real config lands; it deliberately isn't wired into `main.dart` yet so the app keeps working standalone until then.

## 2. Architecture (text diagram)

```
Flutter App (Android → iOS later)
  ├─ Lesson/Editor UI, Skill-tree Path, IDE, Profile, Paywall
  ├─ Local cache (Drift/SQLite) — offline lesson access, queued progress events
  ├─ Firebase App Check (Play Integrity) attached to every Firestore/Functions call
  ├─ Firebase Auth (anonymous → linked Google/email)
  └─ PistonExecutionRepository — IDE "Run" → EXECUTION_SERVICE_URL
        │                              │
        ▼                              ▼
Firebase (Blaze plan)          Code-execution service (execution-service/,
  ├─ Cloud Firestore —         self-hosted Piston — isolated containers,
  │  users/{uid} (profile,     no network, hard resource limits, needs a
  │  xp, streak,               real Docker host, deliberately not on
  │  completedLessons map)     Firebase — see execution-service/README.md)
  │     └─ onXpWrite trigger
  │        → leaderboards/global (denormalized top 50)
  ├─ Cloud Functions
  │     ├─ askAiTutor (callable, rate-limited per user/tier → Claude API)
  │     └─ revenueCatWebhook → writes entitlement flag onto users/{uid}
  ├─ Cloud Messaging — streak-at-risk / re-engagement pushes
  └─ Crashlytics

Cross-cutting: Analytics (Amplitude/PostHog), Content CDN (lesson JSON, §3)
```

## 3. Content pipeline

Lessons are data, not code — this is what makes a 3-track MVP tractable for a small team:

```json
{
  "lesson_id": "py-basics-03-loops-01",
  "track": "python",
  "unit": "loops",
  "type": "fill_blank",
  "prompt": "Loop through a list and print each item.",
  "starter_code": "for item in groceries:\n    print(___)",
  "blanks": [{ "id": 1, "answer": "item", "distractors": ["groceries", "i"] }],
  "expected_output": "eggs\nflour\nolive oil",
  "hint": "The loop variable holds the current item each time through.",
  "xp": 10
}
```

Recommend a lightweight internal authoring tool (even a spreadsheet → JSON exporter for MVP) so curriculum writers don't need to hand-write JSON or touch the app codebase — content velocity is the actual bottleneck on the roadmap in §5, not engineering.

## 4. Play Store — conditions & compliance checklist

These are real gating requirements, not suggestions — missing any of them causes rejection, suspension, or (for the billing rules) account termination.

**Developer account & listing**
- [ ] Google Play Developer account ($25 one-time) — note Google now requires **20 testers opted into a closed test for 14 continuous days** before a new personal developer account can publish to production; plan the beta in §5 around this, it's a hard gate, not optional QA.
- [ ] Privacy Policy URL (publicly hosted, not a placeholder) — required before any release track, including internal testing once the app requests any permission or handles user data.
- [ ] **Data safety section** filled out accurately (what data is collected — email, usage analytics, code snippets sent to AI — whether it's shared with third parties like Anthropic/RevenueCat/analytics vendors, and why). Mismatches between the declared data-safety form and actual app behavior are an active enforcement area — do not under-declare to look better.
- [ ] Content rating via IARC questionnaire — a coding-education app should rate low (Everyone/PEGI 3), but must be completed honestly (e.g., disclose the leaderboard/chat-adjacent social features if any are added later).
- [ ] Target API level compliance (Play requires targeting a recent Android API level — check current requirement at submission time, it moves roughly yearly).

**Billing**
- [ ] All digital subscription purchases **must** go through Google Play's Billing system — you cannot link out to an external checkout for the Pro subscription on Android (this is Play's Payments policy; violating it is a common takedown cause for subscription apps specifically). RevenueCat wraps this correctly if configured per Play's rules.
- [ ] Trial/subscription terms must be disclosed clearly at the point of purchase (price, billing frequency, trial-to-paid conversion date) — this is both a Play policy requirement and increasingly an FTC/consumer-protection expectation in the US and EU ("dark patterns" enforcement has specifically targeted unclear subscription trial disclosures in edtech and fitness apps).

**Kids / age**
- [ ] Devly's core audience (per the strategy doc) is 16+, but a coding app will realistically attract under-13 users. Decide explicitly: either (a) declare the app **not** primarily child-directed and keep marketing/UI/monetization adult-oriented with age-screening at signup, or (b) formally opt into **Play Families Policies**, which imposes stricter ad, data-collection, and monetization limits. Do **not** end up in an undeclared middle state — that's a policy violation regardless of intent. Recommendation: option (a) for MVP, matching the strategy doc's persona prioritization.
- [ ] If any account creation flow collects birthdate/age, handle it as a real compliance signal (route flagged under-13 accounts to a restricted experience or block signup), not just a UI field.

**Account & data rights**
- [ ] Since the app requires account creation, Play policy requires an **in-app account deletion path** (not just "email us"), and the same deletion request must also delete the associated web-accessible data, not just deactivate the account.
- [ ] GDPR (EU/UK users) and CCPA/CPRA (California users) apply regardless of where the company is based, if those users can install the app — need a lawful basis for data processing, a real data export/deletion mechanism, and (for GDPR) likely a Data Processing Agreement with each vendor (Anthropic, RevenueCat, analytics provider, hosting).

**Other**
- [ ] Trademark check on "Devly" before heavy marketing spend — a quick USPTO/EUIPO search and a Play Store namespace check are cheap insurance against a late rebrand.
- [ ] Accessibility: TalkBack labels on custom widgets (the code editor and skill-tree path are both custom-rendered and easy to accidentally ship inaccessible) — not just a nice-to-have, Play increasingly surfaces accessibility signals in review guidance and it directly affects app rating from real users.
- [ ] AI tutor content safety: since the AI proxy accepts free-form "ask AI" input from users, add basic abuse/prompt-injection handling server-side (rate limits, content filtering on obviously off-topic/abusive input) before opening it up unrestricted — this protects both API cost and the brand.

## 5. Development roadmap & rough team/cost

Phase numbers match the content roadmap in the strategy doc.

| Phase | Scope | Rough duration | Core team |
|---|---|---|---|
| **0 — Foundations** | Flutter app shell, design system from the UI/UX concept, auth, content schema + pipeline, sandboxed code execution service, Play Console setup | 4–6 weeks | 1–2 Flutter devs, 1 backend dev |
| **1 — MVP (closed beta)** | Python + JS + HTML/CSS tracks (~120–150 lessons each), streaks/XP/path, AI tutor v1, RevenueCat + paywall, 20-tester closed track live | 8–10 weeks | + 1 curriculum/content writer, 1 designer (part-time) |
| **2 — Public launch** | Store listing per ASO doc, analytics/crash reporting hardened, referral loop, SQL track | 3–4 weeks | same team + light QA pass |
| **3 — Growth** | Paid UA (only after retention gate passes — see strategy doc §7), advanced/backend track, localization | Ongoing | + growth/marketing owner |

**Rough cost framing** (contractor/small-studio rates, wide range because location and seniority swing this a lot): an MVP built by a small contracted team typically lands in the **low-to-mid five figures for engineering** plus **content-writer time proportional to lesson count** (curriculum writing is normally underestimated — budget it like a second engineering track, not an afterthought) plus **~$25 Play Console fee** and modest early infra cost (sandboxed execution and AI proxy costs scale with usage, keep both rate-limited from day one so they can't run away before there's revenue to cover them).

## 6. Gate before scaling investment

Do not move budget from "Lean paid" to "Scale" (marketing doc §8), and do not start Phase 3 content, until:
- D7 retention from the closed beta meets or beats the strategy doc's 25% bar,
- LTV:CAC from lean paid UA tests is ≥ 3:1,
- Play Store compliance checklist in §4 is fully green with zero outstanding policy warnings in Play Console.

These three gates exist specifically so that spend scales on evidence, not on the plan's optimism.
