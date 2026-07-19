import 'dart:convert';
import 'package:http/http.dart' as http;
import 'execution_result.dart';

/// Runs a code snippet against a self-hosted (or, for a low-traffic closed
/// beta only, the public emkc.org) Piston instance — see
/// docs/03-tech-architecture.md "Code execution sandbox": this is the one
/// piece of the stack that must never be hand-rolled, because
/// under-isolating arbitrary user code is a direct path to remote code
/// execution on whatever runs it. Piston already solves that; this class
/// just speaks its HTTP API.
///
/// [baseUrl] is empty/unconfigured by default (no execution service is
/// deployed yet — see services/execution/README.md) and is meant to be
/// supplied at build time via `--dart-define=EXECUTION_SERVICE_URL=...`,
/// never hardcoded, since which instance it points at (a self-hosted one
/// vs. the public demo one) is a deployment decision, not a code one.
class PistonExecutionRepository {
  PistonExecutionRepository({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  /// Devly's `track` values map to Piston's language identifiers. HTML/CSS
  /// has no interpreter to run — the "expected output" for that track is
  /// the rendered text a browser would show, not something to execute here
  /// (the lesson/certificate screens already treat it that way).
  static const _languageForTrack = {
    'python': 'python',
    'javascript': 'javascript',
  };

  Future<ExecutionResult> run({
    required String track,
    required String code,
    String stdin = '',
  }) async {
    if (!isConfigured) {
      throw const ExecutionServiceException(
        'No execution service configured for this build. See '
        'app/lib/services/execution/README.md.',
      );
    }
    final language = _languageForTrack[track];
    if (language == null) {
      throw ExecutionServiceException(
        'No runnable interpreter for the "$track" track.',
      );
    }

    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$baseUrl/api/v2/execute'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'language': language,
              'version': '*',
              'files': [
                {'content': code},
              ],
              'stdin': stdin,
            }),
          )
          .timeout(const Duration(seconds: 12));
    } catch (e) {
      throw ExecutionServiceException('Could not reach execution service: $e');
    }

    if (response.statusCode != 200) {
      throw ExecutionServiceException(
        'Execution service returned ${response.statusCode}.',
      );
    }

    final Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const ExecutionServiceException(
        'Execution service returned an unreadable response.',
      );
    }

    final run = body['run'] as Map<String, dynamic>?;
    if (run == null) {
      throw const ExecutionServiceException(
        'Execution service response was missing a run result.',
      );
    }

    return ExecutionResult(
      stdout: (run['stdout'] as String?) ?? '',
      stderr: (run['stderr'] as String?) ?? '',
      exitCode: run['code'] as int?,
    );
  }
}
