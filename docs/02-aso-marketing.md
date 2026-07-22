# Devly — ASO & Marketing Plan

> **Note on data:** the keyword calls to Ahrefs and Semrush in this session returned "insufficient plan / API units" — the keyword priorities below are built from competitive/SERP-structure analysis (what Mimo, SoloLearn, and Programming Hero actually rank for and how their listings are structured), not pulled search-volume numbers. Before finalizing the store listing, re-run keyword volume/difficulty for the shortlist below through Ahrefs Keywords Explorer, Semrush, or Google Play Console's own "Store Performance" search terms report, and drop the real numbers into the table in §2.

## 1. App identity

**App name (title, ≤30 chars on Play):**
`Devly: Code Python, JS, HTML`
(28 characters — the original draft here was actually 39 chars and over Play's 30-char title limit; this trims "Learn to" while keeping all three language keywords, which carry more search intent than "Learn to Code" alone. All remaining keyword equity has to come from the short/long description, see below.)

**Short description (≤80 chars, shown before "Read more"):**
`Learn Python, JavaScript, HTML & SQL. Build real projects. Code on the go.`
(78 chars — leads with the exact language names since those are the highest-intent search terms, ends with the mobile-specific differentiator.)

## 2. Keyword strategy

Play Store ranking weight (approx., based on known ASO behavior): **Title > Short description > Long description (first ~half indexes most) > backlinks/installs/ratings velocity.**

Two keyword tiers:

**Tier 1 — head terms (high volume, high competition, dominated by Mimo/SoloLearn/Codecademy/Duolingo).** Not realistically winnable in the first 6–12 months, but must appear in the title/short description because they're what users actually type:
`learn to code`, `learn python`, `learn javascript`, `coding for beginners`, `learn html`

**Tier 2 — winnable long-tail (lower competition, still real intent).** These should carry most of the long-description keyword density and, if a blog/website is built, the content-marketing keyword targets too:
`python app for beginners`, `learn python on phone`, `javascript practice app`, `html css for beginners app`, `sql practice app`, `coding app no experience`, `learn to code offline`, `python exercises app`, `mobile code editor app`, `AI coding tutor app`

**Tier 3 — branded/competitor-adjacent (comparison intent, cheap to win, high buyer intent):**
`mimo alternative`, `sololearn alternative`, `best coding app for beginners`, `apps like mimo`

Action item once ASO tooling is available: pull `volume`, `difficulty`, and `intent` for all three tiers, confirm Tier 2 assumptions, and re-prioritize the long description around whichever Tier 2 terms actually have the best volume/difficulty ratio.

## 3. Long description (draft, structured for both users and the Play indexer)

Mirrors the structure Mimo's own listing uses (validated pattern: hook → who it's for → feature bullets → how it works → differentiation → social proof → CTA), rewritten for Devly's narrower, portfolio-first wedge:

```
Learn to code in Python, JavaScript, or HTML — and walk away with real projects,
not just finished lessons.

Devly is a mobile coding app built for people who want to actually write code,
not just watch videos about it. Every lesson has you typing real code and running
it — with an AI tutor that explains your mistakes instead of just marking them
wrong. Finish a track, and you don't just get a badge: you get a working project
you can put on your resume or LinkedIn.

WHO IT'S FOR
You've tried a tutorial before and stalled out. You don't always have a laptop
handy. You want to learn something that gets you closer to a real skill — not
just trivia about programming.

WHAT YOU GET
- Guided paths in Python, JavaScript, and HTML/CSS, with SQL coming soon
- Real code from lesson one — a real interpreter, not multiple choice
- A built-in mobile code editor (IDE) to write, run, and debug your own code
- An AI tutor that explains errors and answers "why" questions as you go
- A finished, shareable project — and certificate — at the end of every track
- Streaks, XP, and a friends leaderboard to keep you coming back daily

HOW IT WORKS
1. Pick a track and a daily time goal — 5 to 20 minutes a day.
2. Work through short, interactive lessons that have you write real code.
3. Use the AI tutor whenever you're stuck — it explains, it doesn't just answer.
4. Finish each unit with a real project for your portfolio.

WHY DEVLY IS DIFFERENT
Most coding apps either drown you in every language at once, or gamify so hard
it stops feeling like real programming. Devly stays focused — Python, JavaScript,
HTML/CSS, and SQL, taught deeply — and every single track ends in something real
you built, not just a streak number.

Start learning to code today. Your first project is closer than you think.
```

(Long description is written to also work as the source text for App Store Optimization on iOS later, and doubles as the "About" copy for the landing page — see §6.)

## 4. Visual assets — screenshots & video

Play Store listing conversion (impression → install) is driven more by the **first 2 screenshots and the feature graphic** than by the description. Priorities, in order shown to the user:

1. **Feature graphic (1024×500):** headline promise in 4–6 words over the app's signature dark-editor UI — e.g. *"Real code. Real projects. Real fast."* — not a logo lockup.
2. **Screenshot 1:** the lesson screen (screen 04 in the UI/UX concept) with a caption overlay: *"Write real code from lesson one."*
3. **Screenshot 2:** the certificate/portfolio screen (screen 08) with caption: *"Every track ends in a project you can show off."*
4. **Screenshot 3:** the mobile IDE + AI tutor (screen 05) with caption: *"Stuck? Ask AI — it explains, it doesn't just fix it."*
5. **Screenshot 4:** the home learning path (screen 03) with caption: *"Bite-sized lessons that build a real skill."*
6. **Screenshot 5:** streak/profile screen (screen 06), caption: *"Build the habit. Watch the streak grow."*
7. **Short (≤30s) preview video:** screen-recorded product footage, not a talking-head ad — cold open on code actually running, captioned (most Play Store video views are sound-off).

Use the actual product UI for every asset once built — mocked "after Figma" screenshots read as generic and underperform real in-app captures in Play Store CRO testing.

## 5. Pre-launch (weeks -8 to 0)

- **Landing page + waitlist** before the app is even submitted — captures organic/search traffic early and gives something to point at from any social/press mention.
- **Build in public**: short-form video (TikTok/Reels/Shorts) showing lesson build progress, the AI tutor catching a real bug, the certificate design — developer/build-in-public content reliably outperforms polished ad creative for this audience.
- **Seed a small closed beta** (50–200 users, e.g. from r/learnprogramming, Discord coding communities, university CS clubs) — real usage data on D1/D7 retention before spending a cent on paid acquisition. Do not skip this: launching without any retention signal is the single most common reason indie coding apps waste their entire launch budget.
- **Prepare a Product Hunt launch** timed to the Play Store listing going live.

## 6. Launch (week 0–4)

- **Organic/ASO:** submit for Play Store "New apps" and "Editor's picks" consideration (requires a genuinely polished listing + no policy issues — see tech/compliance doc); localize the listing into 3–5 additional languages where coding-education demand is high (Portuguese/Brazil, Spanish, Hindi, Indonesian) — this is disproportionately cheap relative to the install volume it unlocks.
- **Content/SEO:** publish 5–10 evergreen articles targeting the Tier 2 keywords from §2 on a companion blog/site (e.g. "Python for beginners: your first 7 days," "How to learn to code on your phone") — every article links to the Play Store listing; this compounds long after paid ads stop.
- **Community:** genuine (non-spammy) participation in r/learnprogramming, r/learnpython, freeCodeCamp forum, Indie Hackers — share the build story and the AI-tutor differentiator specifically, not just "download my app."
- **Influencer/creator seeding:** micro-influencers (10K–200K) in the "coding/tech" TikTok/YouTube Shorts niche are far more cost-efficient than macro-influencers for this category — send free Pro accounts + a simple affiliate/promo-code link before paying for placements.
- **Paid UA (only after beta retention numbers are acceptable — see strategy doc §7):** start with Google App Campaigns (UAC) at a small daily budget, optimized toward in-app "trial start" or "D7 retained" events rather than raw installs; measure CAC against the LTV estimate from the strategy doc before scaling spend. Do not scale paid spend on install volume alone — it is the fastest way to spend real money proving nothing.

## 7. Post-launch / growth loops (month 2+)

- **Certificate share loop:** every certificate share (screen 08) is a free, high-trust ad — make sure the shared image/link always deep-links back to the specific track's Play Store listing with UTM tracking, so this loop is measurable, not just a nice feature.
- **Referral program:** "invite a friend, both get 1 week of Pro" — cheap to build, well-proven in this category (Duolingo, Mimo, Robinhood-style mechanics).
- **Store listing experiments:** use Play Console's built-in A/B testing on icon, feature graphic, and screenshots continuously — even a 1–2 point lift in store conversion rate compounds across every future traffic source.
- **Ratings/reviews prompt:** trigger the native in-app review prompt only after a clear "win" moment (finishing a unit or earning a certificate), never on first open — timing this correctly measurably lifts average rating, which itself is an ASO ranking factor.
- **Retention-based re-engagement:** push notifications tied to streak-at-risk and "your AI tutor missed you" style prompts, tuned against unsubscribe/uninstall rate — over-notifying is a common way indie apps burn their own install base.

## 8. Budget tiers (illustrative — set based on actual runway)

| Tier | Monthly spend | What it buys |
|---|---|---|
| Bootstrap | $0–500 | Organic ASO, content/SEO, community, creator seeding via free Pro accounts only |
| Lean paid | $1,000–5,000 | Small Google UAC tests, 2–3 paid micro-influencer placements, Play Store listing experiments |
| Scale | $10,000+ | Only once LTV:CAC ≥ 3:1 is proven at the lean-paid tier — scale the exact channel that already works, don't diversify prematurely |

Do not fund the "Scale" tier from assumptions — fund it from measured LTV:CAC out of the "Lean paid" tier's actual results.
