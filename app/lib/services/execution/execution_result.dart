/// Result of running a code snippet through the execution service. Mirrors
/// the shape of Piston's `run` response object (stdout/stderr/exit code)
/// rather than inventing a different one, so swapping the HTTP client
/// implementation later doesn't require touching call sites.
class ExecutionResult {
  final String stdout;
  final String stderr;
  final int? exitCode;

  const ExecutionResult({
    required this.stdout,
    required this.stderr,
    this.exitCode,
  });

  bool get hasError => stderr.trim().isNotEmpty || (exitCode != null && exitCode != 0);
}

/// Thrown for anything the caller should show as "couldn't run that" rather
/// than treat as the program's own stderr — service unreachable, bad
/// response shape, unsupported language, etc.
class ExecutionServiceException implements Exception {
  final String message;
  const ExecutionServiceException(this.message);

  @override
  String toString() => message;
}
