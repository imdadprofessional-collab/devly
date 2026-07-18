# Devly — Technical Architecture, Roadmap & Play Store Compliance

## 1. Stack decision

**Client: Flutter (Dart).** Chosen per the earlier decision to target both Android (launch platform) and iOS (later) from one codebase, with performance good enough for a code-editor widget and animated skill-tree path. State management: **Riverpod**. Local persistence/offline lesson cache: **Drift (SQLite)**.

**Backend:** a thin API layer, not a monolith — this app's backend needs are modest (auth, progress sync, subscription entitlement, content delivery, AI proxy) and shouldn't be over-built pre-revenue.
- **Auth + user data + realtime sync:** Firebase Auth + Firestore, *or* Supabase (Postgres) — either is fine; Supabase is preferable if the team wants SQL and to avoid Firestore's query limitations as leaderboards/analytics grow.
- **Content delivery:** lessons authored as structured JSON (schema in §3), served from the same backend or a CDN-fronted static bucket — content is small and changes far less often than user data, so it doesn't need the same infrastructure.
- **Code execution sandbox:** never execute user-submitted code on-device unsandboxed or on a shared server process. Use an isolated, rate-limited code-execution service (self-hosted **Judge0** or **Piston**, or a managed equivalent) — each run in its own ephemeral container with strict CPU/memory/time limits and no network access. This is a real security requirement, not boilerplate: unsandboxed code execution is a direct path to remote code execution on your own infrastructure.
- **AI tutor:** never call the LLM provider directly from the client with an embedded API key — proxy every AI request through the backend so the key stays server-side, so usage/cost can be rate-limited per user (critical for the "unlimited AI help" Pro perk not to become unlimited API cost), and so prompts can be logged for quality/safety review. Use the Claude API (Anthropic) for the tutor — Claude Sonnet 5 for lesson-embedded hints (cheap, fast, good at "explain this error"-style prompts), reserve a stronger model only if a future "build a project with AI" mode needs deeper reasoning.
- **Subscriptions/entitlement:** integrate Google Play Billing via **RevenueCat** rather than raw Billing Library calls — it handles receipt validation, entitlement state, and (when iOS ships) App Store Billing from the same backend logic, which meaningfully reduces subscription-bug surface area.
- **Analytics:** a product analytics tool with funnel/retention cohorting (Amplitude, Mixpanel, or PostHog) *in addition to* Play Console's own stats — Play Console alone cannot answer "what's D7 retention by acquisition channel," which is the single most important number in the strategy doc.
- **Crash/error reporting:** Sentry or Firebase Crashlytics from day one of internal testing, not added after launch.
- **Push notifications:** Firebase Cloud Messaging, driven by the backend based on streak-at-risk / re-engagement logic (see marketing doc §7) — never client-scheduled local-only reminders, since those can't be tuned or measured centrally.

## 2. Architecture (text diagram)

```
Flutter App (Android → iOS later)
  ├─ Lesson/Editor UI, Skill-tree Path, IDE, Profile, Paywall
  ├─ Local cache (Drift/SQLite) — offline lesson access, queued progress events
  └─ API client (auth token attached)
        │
        ▼
Backend API (thin service layer)
  ├─ Auth (Firebase Auth / Supabase Auth)
  ├─ Progress & user data (Firestore / Postgres)
  ├─ Content service (lesson JSON, versioned, CDN-cached)
  ├─ Entitlement service (RevenueCat webhook → Play Billing + App Store Billing)
  ├─ AI proxy (rate-limited per user/tier → Claude API)
  └─ Code-execution proxy → sandboxed runner service
              │
              ▼
        Judge0 / Piston (isolated containers, no network, hard resource limits)

Cross-cutting: Analytics (Amplitude/PostHog), Crash reporting (Sentry), Push (FCM)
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
