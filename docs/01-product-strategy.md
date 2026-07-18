# Devly — Product & Business Strategy

**App name:** Devly: Learn to Code – Python, JS, HTML
**Reference model:** Mimo (`com.getmimo`) — Editor's Choice, freemium mobile coding education
**Status:** v0.1 strategy draft, paired with the UI/UX concept (`/design`)

---

## 0. Level-set expectations first

Mimo took ~7 years, tens of millions in venture funding, and a team that grew past 50 people to become a category leader with (reportedly) 20M+ downloads and eight-figure ARR. "Earn millions on the Play Store" is a realistic *outcome of that trajectory*, not a property of the idea itself — thousands of coding-education apps exist and nearly all of them plateau under 10K installs because execution, retention, and paid distribution are where the real work is.

This plan is written to be honest about that: it treats revenue as the output of a retention engine (do people come back on day 7, day 30?) plus a monetization funnel (do enough of them convert to Pro?) plus distribution (do enough people find the app at a CAC below its LTV?). Every section below exists to make one of those three numbers better. Skipping any one of them is the most common reason apps like this fail to make money even when the lessons themselves are good.

---

## 1. Vision & positioning

**Vision:** Devly is the fastest path from "I've never written code" to "I have a working project I'm proud to show someone," on a phone, in minutes a day.

**Positioning statement:** For beginners who want to learn programming but won't commit to a laptop-and-course routine, Devly is a mobile-first coding app that teaches Python, JavaScript, HTML/CSS and SQL through bite-sized interactive lessons and a real mobile code editor — unlike passive video-course apps, Devly gets you writing and running real code from lesson one, and unlike Duolingo-style gamified apps, every finished unit produces something you can put in a portfolio.

**The wedge vs. Mimo specifically:** Mimo is the incumbent, well-funded and already excellent — Devly should not try to out-Mimo Mimo on breadth. Pick a sharper wedge:
- **Narrower, deeper on 3–4 languages** (Python, JS, HTML/CSS, SQL) instead of Mimo's 10+ — lets content quality per track be higher at a fraction of the content-production cost.
- **AI-native from day one**, not bolted on: an "explain this error" and "ask why" assistant embedded in every lesson and in the IDE, positioned as a tutor, not an autocomplete.
- **Portfolio-first framing**: every track ends in a shareable, real project (a CLI tool, a working webpage, a data query) with a certificate designed to be posted on LinkedIn — this is also Devly's lowest-cost user-acquisition channel (see marketing doc).

## 2. Competitive landscape

| App | Strength | Weakness Devly can exploit |
|---|---|---|
| **Mimo** | Broad language coverage, AI features, strong brand, Editor's Choice | Expensive ($10–20/mo), broad-not-deep, can feel like content treadmill |
| **SoloLearn** | Free, huge community/forums, quizzes | Dated UI, weak retention mechanics, ad-heavy free tier |
| **Duolingo (halo effect only)** | Not a coding app, but sets the *gamification bar* every learner now expects | N/A — competitor for attention/habit budget, not content |
| **Grasshopper (Google, JS only)** | Free, polished, Google-backed | Discontinued/limited scope, JS-only, no monetization (not a real business to benchmark against) |
| **Enki / Programming Hero** | Similar mobile-IDE model | Smaller marketing budgets, weaker brand — realistic mid-tier competitors, not Mimo |

Realistic self-placement: Devly competes directly with **Programming Hero, Enki, and SoloLearn** for the first 100K users, not with Mimo's top-of-funnel. Beating Mimo head-on in Play Store search for "learn to code" is not achievable pre-launch; ranking well for narrower, less contested queries is (see ASO doc).

## 3. Target audience

**Primary persona — "Career-curious Rafi," 19–28:** Student or early-career professional, has tried a YouTube tutorial or Codecademy once and stalled. Owns a phone, doesn't always have laptop time. Wants a *job-relevant* skill, motivated by visible progress and social proof (LinkedIn, resume). Price-sensitive — will pay $3–8/month, not $20+.

**Secondary persona — "Curious switcher, 28–40":** Non-technical professional (marketer, ops, small-business owner) who wants just enough Python/SQL to automate their own work. Higher willingness to pay if ROI is obvious (e.g., "automate your Excel reports").

**Tertiary — "Student, 14–18":** Learning for school/curiosity. High volume, low monetization directly, but strong word-of-mouth/virality channel (see marketing doc) and a pipeline into persona 1 over time.

Design and marketing should optimize for persona 1 first; persona 3 will show up regardless and should not be actively excluded (COPPA/under-13 handling covered in the tech/compliance doc), but the product should not chase a "kids app" identity the way some competitors did — that caps monetization.

## 4. Product pillars (maps to the 9 screens in the UI/UX concept)

1. **Guided paths** — skill-tree structured curriculum per language, bite-sized (2–4 min) lessons, spaced repetition of concepts across units.
2. **Real interactive editor, not multiple-choice** — fill-in-the-blank and free-form code from lesson 1; output is a real interpreter result, not a canned "correct!" string.
3. **Mobile IDE + AI tutor** — a free-form playground per track with an "Ask AI" panel that explains errors and concepts on demand, distinct from AI-that-writes-your-code-for-you (see positioning above — AI teaches, doesn't replace the learning).
4. **Portfolio projects & certificates** — every unit of ~8–10 lessons culminates in a small real project with a shareable certificate card.
5. **Retention loop** — streaks, daily goal commitment (set at onboarding), XP, friend leaderboard, streak-freeze as a Pro perk.
6. **Freemium monetization** — free tier is a complete, ungated learning path (no paywalled lessons); Pro unlocks unlimited AI help, advanced/backend tracks, certificates, and removes streak-freeze limits.

## 5. Monetization model

**Model:** Freemium subscription (validated by Mimo, Duolingo, SoloLearn Pro, Grasshopper's now-defunct free model, and the broader edtech-app market).

**Why not the alternatives:**
- *Ads-supported free tier* — depresses session quality and looks cheap against Mimo's premium positioning; only add as a *later* experiment for non-converting free users, never as the default.
- *One-time purchase per course* — caps LTV far below subscription; also mismatched to a content library that keeps growing.
- *Donations only* — not a real revenue plan; rejected per the "earn millions" goal stated at the outset.

**Pricing (initial, to be A/B tested post-launch):**
| Plan | Price | Notes |
|---|---|---|
| Free | $0 | Full core path access, limited AI questions/day, ads-free |
| Pro Monthly | $9.99/mo | Standard anchor price |
| Pro Annual | $59.99/yr (~$5/mo) | Default-selected option at paywall — higher LTV, matches UI/UX paywall screen |
| 7-day free trial | — | On annual plan only, reduces trial-abuse risk vs. monthly |

**Revenue math (illustrative, not a forecast):** at 500K installs, ~35% D1 retention, ~8% D30 retention, ~3% free-to-paid conversion of monthly actives, ~$50 average annual revenue per paying user → roughly 500K × 8% × 3% × $50 ≈ **$60K/year** at that install base. Reaching "millions" requires either the install base or the conversion/retention rates to be roughly an order of magnitude better than this baseline — which is a distribution and retention problem, not a one-time app-build problem. Treat month 1–6 as instrumenting and improving these exact numbers before spending on paid growth.

## 6. Content roadmap

- **Phase 1 (MVP, months 1–3):** Python Basics + JavaScript Basics + HTML/CSS Basics — one full path each, ~120–150 lessons/track, 3–4 projects/track.
- **Phase 2 (months 4–6):** SQL track; "Intermediate" continuations of Python/JS; first backend-flavored unit (APIs, simple Node/Flask concepts) as the Pro-gated "advanced track."
- **Phase 3 (months 7–12):** React or TypeScript intro track (only once JS retention data justifies it), AI-assisted project mode ("build a small app with AI guidance"), community/leaderboard expansion.

Do not start Phase 2 content until Phase 1 D7 retention is measured and acceptable — content breadth is the single easiest way to burn budget without moving the metric that actually determines revenue.

## 7. Success metrics (instrument from day 1)

- **D1 / D7 / D30 retention** — the primary health metric; target D7 ≥ 25% as a launch bar (Mimo-tier apps run higher; anything under ~15% means the core loop needs work before spending on UA).
- **Lesson completion rate per unit** — flags where content is too hard/boring.
- **Free → trial → paid conversion rate.**
- **MRR / ARPU / LTV, and CAC once paid UA starts** — LTV:CAC should exceed 3:1 before scaling ad spend.
- **Store conversion rate** (listing page views → installs) — see ASO doc.

## 8. Key risks

| Risk | Mitigation |
|---|---|
| Content is expensive and slow to produce well | Start with 3 tracks, not Mimo's 10+; reuse a single lesson-authoring template/pipeline (see tech doc) |
| Retention is the default failure mode for edtech apps | Ship streaks/XP/daily-goal from MVP, not as a v2 addition; measure D7 obsessively |
| Play Store discovery is dominated by incumbents | Win narrow, low-competition keywords first; lean on the portfolio-certificate share loop for organic/free growth (see ASO/marketing doc) |
| Subscription billing/compliance mistakes get the app suspended | Follow Play Billing + Google policy requirements precisely from day 1 (see tech/compliance doc) — this is a real, common cause of app takedowns, not boilerplate |
| Scope creep chasing every Mimo feature | Hold the line on the 3-track wedge until retention numbers justify expansion |
