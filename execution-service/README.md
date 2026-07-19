# Code execution service

Runs the code learners write in the IDE playground
(`app/lib/features/ide/ide_screen.dart`), for real, via
[Piston](https://github.com/engineer-man/piston) — never a hand-rolled
sandbox, see the reasoning in `docker-compose.yml` and
`docs/03-tech-architecture.md`. **Not deployed anywhere yet.** Nothing in
the Flutter app points at a real instance today, so `IdeScreen` shows an
honest "not configured" message when you tap Run — see
`app/lib/services/execution/README.md`.

## Two ways to get this running

### Option A — self-hosted (recommended before any public launch)

1. A small VM with Docker installed (a $5-6/mo droplet, a GCE `e2-small`,
   anything with a couple GB of RAM). This can't run as a Cloud Function or
   Cloud Run service — see the comment at the top of `docker-compose.yml`
   for why.
2. `docker compose up -d` in this directory.
3. Install the language runtimes you need (Piston ships with none by
   default):
   ```
   docker compose exec api cli.js ppman install python
   docker compose exec api cli.js ppman install node
   ```
4. Put a reverse proxy with TLS in front of port 2000 (Caddy or nginx +
   Let's Encrypt is the standard, low-effort choice) — don't expose Piston's
   HTTP API directly over plain HTTP on the open internet.
5. Rate-limit at the proxy layer per source IP/token — Piston itself has no
   built-in auth. Once the Firebase project exists, the cleanest path is
   actually routing execution requests through a small Cloud Function that
   checks App Check + a per-user quota (mirroring `functions/askAiTutor.ts`'s
   pattern) before forwarding to this instance, rather than pointing the
   Flutter client at it directly — revisit `piston_execution_repository.dart`
   to call that function instead of Piston directly once it exists.
6. Point the app at it: `flutter run --dart-define=EXECUTION_SERVICE_URL=https://your-domain`.

### Option B — the public instance, as a temporary bridge

Piston's maintainers run a public instance at `https://emkc.org` for exactly
this kind of integration testing, rate-limited (roughly 5 requests/second)
and offered with no uptime guarantee. Fine for a closed beta with a handful
of testers; not something to point a real launch at — no SLA, and it's a
shared resource other projects rely on too.

```
flutter run --dart-define=EXECUTION_SERVICE_URL=https://emkc.org/api/v2/piston
```

(Note the extra `/piston` path segment vs. the self-hosted option — the
public instance namespaces it since emkc.org hosts more than one project.
`piston_execution_repository.dart` appends `/api/v2/execute` to whatever
base URL it's given, so this still resolves correctly either way — worth
double-checking against Piston's current docs before relying on it, API
paths on a third-party service can change without notice.)

## What this repo could not verify directly

This session's sandboxed environment blocks outbound requests to arbitrary
hosts (including both `emkc.org` and Docker's daemon socket), so neither
option above was tested end-to-end from here. What *was* verified:
`piston_execution_repository.dart`'s request/response handling against
Piston's documented API shape, via `test/piston_execution_repository_test.dart`
(mocked HTTP client — 7 passing cases covering success, non-zero exit,
malformed responses, and network failures). Re-run a real end-to-end check
once either option is actually deployed.
