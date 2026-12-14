import 'dart:async';
import 'dart:convert';

import 'package:ground_control_client_mock/ground_control_client_mock.dart';
import 'package:mocktail/mocktail.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command_runner.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/admin/analytics/admin_backfill_analytics_command.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cloud_cli_service_provider.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';
import 'package:test/test.dart';
import 'package:yaml_codec/yaml_codec.dart';

import '../../../test_utils/test_command_logger.dart';

const _notDone = {
  'owners': 120,
  'deploy': 300,
  'dropped': 0,
  'done': 0,
  'busy': 0,
  'waitSeconds': 0,
};

const _done = {
  'deploy': 42,
  'dropped': 1,
  'done': 1,
  'busy': 0,
  'waitSeconds': 0,
};

void main() {
  final logger = TestCommandLogger();
  final client = ClientMock(
    authKeyProvider: InMemoryKeyManager.authenticated(),
  );
  final cli = CloudCliCommandRunner.create(
    logger: logger,
    serviceProvider: CloudCliServiceProvider(
      apiClientFactory: (globalCfg) => client,
    ),
    adminUserMode: true,
  );

  tearDown(() {
    logger.clear();
    reset(client.adminMigration);
  });

  test('Given the admin backfill analytics command when instantiated '
      'then it requires login', () {
    expect(AdminBackfillAnalyticsCommand(logger: logger).requireLogin, isTrue);
  });

  group('Given a backfill that is done after two calls', () {
    setUp(() {
      final answers = [_notDone, _done];
      when(
        () => client.adminMigration.backfillAnalyticsEvents(),
      ).thenAnswer((_) async => answers.removeAt(0));
    });

    group('when running the admin backfill analytics command', () {
      late Future commandResult;

      setUp(() {
        commandResult = cli.run(['admin', 'backfill-analytics']);
      });

      test('then it calls the backfill twice', () async {
        await commandResult;

        verify(() => client.adminMigration.backfillAnalyticsEvents()).called(2);
      });

      test('then it prints a row for each call', () async {
        await commandResult;

        expect(
          logger.lineCalls.map((call) => call.line),
          containsAllInOrder([
            allOf(contains('Call'), contains('Deploy'), contains('Done')),
            allOf(startsWith('1'), contains('120'), contains('300')),
            allOf(startsWith('2'), contains('42')),
            contains('2 calls'),
          ]),
        );
      });
    });

    group('when running the admin backfill analytics command with '
        '--format json', () {
      late Future commandResult;

      setUp(() {
        commandResult = cli.run([
          'admin',
          'backfill-analytics',
          '--format',
          'json',
        ]);
      });

      test('then it emits one JSON object per call', () async {
        await commandResult;

        expect(logger.lineCalls, isEmpty);
        expect(
          [for (final call in logger.rawCalls) jsonDecode(call.content)],
          [
            {'call': 1, ..._notDone},
            {'call': 2, ..._done},
          ],
        );
      });
    });

    group('when running the admin backfill analytics command with '
        '--format yaml', () {
      late Future commandResult;

      setUp(() {
        commandResult = cli.run([
          'admin',
          'backfill-analytics',
          '--format',
          'yaml',
        ]);
      });

      test('then it emits one YAML document per call', () async {
        await commandResult;

        expect(
          [for (final call in logger.rawCalls) yamlDecode(call.content)],
          [
            {'call': 1, ..._notDone},
            {'call': 2, ..._done},
          ],
        );
      });
    });
  });

  group('Given another backfill is running', () {
    late Future commandResult;

    setUp(() {
      when(() => client.adminMigration.backfillAnalyticsEvents()).thenAnswer(
        (_) async => {'dropped': 0, 'done': 0, 'busy': 1, 'waitSeconds': 0},
      );

      commandResult = cli.run(['admin', 'backfill-analytics']);
    });

    test('when running the admin backfill analytics command '
        'then it calls the backfill once', () async {
      await commandResult;

      verify(() => client.adminMigration.backfillAnalyticsEvents()).called(1);
    });
  });

  group('Given a backfill that must wait before it can send', () {
    late Future commandResult;

    setUp(() {
      when(() => client.adminMigration.backfillAnalyticsEvents()).thenAnswer(
        (_) async => {'dropped': 0, 'done': 0, 'busy': 0, 'waitSeconds': 3600},
      );

      commandResult = cli.run(['admin', 'backfill-analytics']);
    });

    test('when running the admin backfill analytics command '
        'then it calls the backfill once', () async {
      await commandResult;

      verify(() => client.adminMigration.backfillAnalyticsEvents()).called(1);
    });

    test('when running the admin backfill analytics command '
        'then it prints the wait', () async {
      await commandResult;

      expect(
        logger.lineCalls.map((call) => call.line),
        contains(contains('3600')),
      );
    });
  });

  group('Given a backfill that fails', () {
    late Future commandResult;

    setUp(() {
      when(
        () => client.adminMigration.backfillAnalyticsEvents(),
      ).thenThrow(Exception('PostHog is down'));

      commandResult = cli.run(['admin', 'backfill-analytics']);
    });

    test('when running the admin backfill analytics command '
        'then it throws ErrorExitException', () async {
      await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
    });

    test('when running the admin backfill analytics command '
        'then it logs the failure', () async {
      await commandResult.catchError((_) {});

      expect(
        logger.errorCalls.first.message,
        'Failed to backfill the analytics events',
      );
    });
  });
}
