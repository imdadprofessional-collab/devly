import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:devly_app/services/execution/execution_result.dart';
import 'package:devly_app/services/execution/piston_execution_repository.dart';

void main() {
  test('unconfigured repository throws before making any request', () async {
    final repo = PistonExecutionRepository(
      baseUrl: '',
      client: MockClient((request) async {
        fail('should never make an HTTP call when unconfigured');
      }),
    );

    expect(repo.isConfigured, isFalse);
    expect(
      () => repo.run(track: 'python', code: 'print(1)'),
      throwsA(isA<ExecutionServiceException>()),
    );
  });

  test('unsupported track (html) throws without making a request', () async {
    final repo = PistonExecutionRepository(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        fail('should never make an HTTP call for a non-runnable track');
      }),
    );

    expect(
      () => repo.run(track: 'html', code: '<p>hi</p>'),
      throwsA(isA<ExecutionServiceException>()),
    );
  });

  test('sends the request Piston expects and parses a successful run', () async {
    late Uri capturedUri;
    late Map<String, dynamic> capturedBody;

    final repo = PistonExecutionRepository(
      baseUrl: 'https://exec.devly.app',
      client: MockClient((request) async {
        capturedUri = request.url;
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'language': 'python',
            'version': '3.11.0',
            'run': {'stdout': 'hi\n', 'stderr': '', 'code': 0},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final result = await repo.run(track: 'python', code: "print('hi')");

    expect(capturedUri.toString(), 'https://exec.devly.app/api/v2/execute');
    expect(capturedBody['language'], 'python');
    expect(capturedBody['version'], '*');
    expect(capturedBody['files'], [
      {'content': "print('hi')"},
    ]);

    expect(result.stdout, 'hi\n');
    expect(result.stderr, '');
    expect(result.exitCode, 0);
    expect(result.hasError, isFalse);
  });

  test('a non-zero exit / stderr is surfaced as hasError, not thrown', () async {
    final repo = PistonExecutionRepository(
      baseUrl: 'https://exec.devly.app',
      client: MockClient((request) async {
        return http.Response(
          jsonEncode({
            'run': {
              'stdout': '',
              'stderr': 'NameError: name \'x\' is not defined',
              'code': 1,
            },
          }),
          200,
        );
      }),
    );

    final result = await repo.run(track: 'python', code: 'print(x)');

    expect(result.hasError, isTrue);
    expect(result.stderr, contains('NameError'));
  });

  test('a non-200 response is thrown as ExecutionServiceException', () async {
    final repo = PistonExecutionRepository(
      baseUrl: 'https://exec.devly.app',
      client: MockClient((request) async => http.Response('boom', 500)),
    );

    expect(
      () => repo.run(track: 'python', code: 'print(1)'),
      throwsA(isA<ExecutionServiceException>()),
    );
  });

  test('a malformed JSON response is thrown, not left to crash the caller', () async {
    final repo = PistonExecutionRepository(
      baseUrl: 'https://exec.devly.app',
      client: MockClient((request) async => http.Response('not json', 200)),
    );

    expect(
      () => repo.run(track: 'python', code: 'print(1)'),
      throwsA(isA<ExecutionServiceException>()),
    );
  });

  test('a network failure is wrapped as ExecutionServiceException', () async {
    final repo = PistonExecutionRepository(
      baseUrl: 'https://exec.devly.app',
      client: MockClient((request) async => throw Exception('connection reset')),
    );

    expect(
      () => repo.run(track: 'python', code: 'print(1)'),
      throwsA(isA<ExecutionServiceException>()),
    );
  });
}
