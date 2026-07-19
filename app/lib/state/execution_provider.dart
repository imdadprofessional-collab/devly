import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/execution/piston_execution_repository.dart';

/// Which Piston-compatible instance to run code against — supplied at build
/// time (`flutter run --dart-define=EXECUTION_SERVICE_URL=https://...`),
/// never hardcoded, since self-hosted-vs-public-demo-instance is a
/// deployment decision. Empty by default: no execution service is deployed
/// yet, so this stays unconfigured and the IDE screen shows an honest
/// explainer instead of pretending to run code. See
/// lib/services/execution/README.md.
const executionServiceBaseUrl = String.fromEnvironment('EXECUTION_SERVICE_URL');

final executionRepositoryProvider = Provider<PistonExecutionRepository>((ref) {
  return PistonExecutionRepository(baseUrl: executionServiceBaseUrl);
});
