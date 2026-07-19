# Code execution client — status

`PistonExecutionRepository` is real, tested code (see
`../../../test/piston_execution_repository_test.dart`, 7 passing cases
against a mocked HTTP client covering success, non-zero exit, malformed
responses, and network failures) and **is wired into the running app** —
`IdeScreen` calls it for real. What's missing is the service on the other
end of the URL: `baseUrl` defaults to empty (see `executionServiceBaseUrl`
in `lib/state/execution_provider.dart`), so out of the box `run()` throws
before making any request, and `IdeScreen` shows that as an honest inline
message instead of fabricating output.

This is a different situation from `lib/services/firebase/` (that code
can't even initialize without real project credentials). This code runs
today — it just has nowhere to send requests until a Piston instance
exists. See `../../../execution-service/README.md` for the two ways to get
one (self-hosted, or the public emkc.org bridge for a closed beta), then
pass `--dart-define=EXECUTION_SERVICE_URL=...` at build/run time.

Once that's live, also update `execution-service/README.md`'s note about
routing requests through a Cloud Function (App Check + per-user quota,
mirroring `functions/askAiTutor.ts`) rather than pointing the client
straight at Piston — fine for early testing, not for anything public.
