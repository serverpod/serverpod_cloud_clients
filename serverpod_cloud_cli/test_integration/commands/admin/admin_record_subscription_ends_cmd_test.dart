import 'dart:async';
import 'dart:convert';

import 'package:ground_control_client_mock/ground_control_client_mock.dart';
import 'package:mocktail/mocktail.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command_runner.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/admin/subscription_ends/admin_record_subscription_ends_command.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cloud_cli_service_provider.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';
import 'package:test/test.dart';
import 'package:yaml_codec/yaml_codec.dart';

import '../../../test_utils/test_command_logger.dart';

const _first = {
  'recorded': 80,
  'published': 3,
  'failed': 0,
  'remaining': 35,
  'lastAllocationId': 812,
};
const _last = {
  'recorded': 35,
  'published': 21,
  'failed': 0,
  'remaining': 0,
  'lastAllocationId': 904,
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

  test('Given the admin record subscription ends command when instantiated '
      'then it requires login', () {
    expect(
      AdminRecordSubscriptionEndsCommand(logger: logger).requireLogin,
      isTrue,
    );
  });

  group('Given subscription ends that are recorded after two calls', () {
    setUp(() {
      final answers = [_first, _last];
      when(
        () => client.adminMigration.recordSubscriptionEnds(
          afterAllocationId: any(named: 'afterAllocationId'),
        ),
      ).thenAnswer((_) async => answers.removeAt(0));
    });

    group('when running the admin record subscription ends command', () {
      setUp(() async {
        await cli.run(['admin', 'record-subscription-ends']);
      });

      test('then the second call continues after the first', () {
        verifyInOrder([
          () => client.adminMigration.recordSubscriptionEnds(),
          () => client.adminMigration.recordSubscriptionEnds(
            afterAllocationId: 812,
          ),
        ]);
      });

      test('then it prints a row for each call', () {
        expect(
          logger.lineCalls.map((call) => call.line),
          containsAllInOrder([
            allOf(contains('Recorded'), contains('Remaining')),
            allOf(startsWith('1'), contains('80'), contains('35')),
            allOf(startsWith('2'), contains('35'), contains('21')),
            contains('2 calls'),
          ]),
        );
      });
    });

    test('when running the admin record subscription ends command with '
        '--format json then it emits one JSON object per call', () async {
      await cli.run(['admin', 'record-subscription-ends', '--format', 'json']);

      expect(logger.lineCalls, isEmpty);
      expect(
        [for (final call in logger.rawCalls) jsonDecode(call.content)],
        [
          {'call': 1, ..._first},
          {'call': 2, ..._last},
        ],
      );
    });

    test('when running the admin record subscription ends command with '
        '--format yaml then it emits one YAML document per call', () async {
      await cli.run(['admin', 'record-subscription-ends', '--format', 'yaml']);

      expect(
        [for (final call in logger.rawCalls) yamlDecode(call.content)],
        [
          {'call': 1, ..._first},
          {'call': 2, ..._last},
        ],
      );
    });
  });

  group('Given a first call in which the only subscription tried fails', () {
    late Future commandResult;

    setUp(() {
      final answers = [
        {
          'recorded': 0,
          'published': 0,
          'failed': 1,
          'remaining': 35,
          'lastAllocationId': 7,
        },
        _last,
      ];
      when(
        () => client.adminMigration.recordSubscriptionEnds(
          afterAllocationId: any(named: 'afterAllocationId'),
        ),
      ).thenAnswer((_) async => answers.removeAt(0));

      commandResult = cli.run(['admin', 'record-subscription-ends']);
    });

    test('when running the admin record subscription ends command '
        'then it continues after the failed subscription', () async {
      await commandResult.catchError((_) {});

      verify(
        () =>
            client.adminMigration.recordSubscriptionEnds(afterAllocationId: 7),
      ).called(1);
    });

    test('when running the admin record subscription ends command '
        'then it throws ErrorExitException', () async {
      await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
    });
  });

  group('Given a call that tries no subscription while some remain', () {
    late Future commandResult;

    setUp(() {
      when(
        () => client.adminMigration.recordSubscriptionEnds(
          afterAllocationId: any(named: 'afterAllocationId'),
        ),
      ).thenAnswer(
        (_) async => {
          'recorded': 0,
          'published': 0,
          'failed': 0,
          'remaining': 35,
        },
      );

      commandResult = cli.run(['admin', 'record-subscription-ends']);
    });

    test('when running the admin record subscription ends command '
        'then it stops after that call', () async {
      await commandResult.catchError((_) {});

      verify(() => client.adminMigration.recordSubscriptionEnds()).called(1);
    });

    test('when running the admin record subscription ends command '
        'then it throws ErrorExitException', () async {
      await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
    });
  });

  group('Given a server that does not report the remaining ends', () {
    late Future commandResult;

    setUp(() {
      when(
        () => client.adminMigration.recordSubscriptionEnds(
          afterAllocationId: any(named: 'afterAllocationId'),
        ),
      ).thenAnswer(
        (_) async => {
          'recorded': 0,
          'published': 0,
          'failed': 0,
          'lastAllocationId': 812,
        },
      );

      commandResult = cli.run(['admin', 'record-subscription-ends']);
    });

    test('when running the admin record subscription ends command '
        'then it throws ErrorExitException', () async {
      await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
    });

    test('when running the admin record subscription ends command '
        'then it calls the server once', () async {
      await commandResult.catchError((_) {});

      verify(() => client.adminMigration.recordSubscriptionEnds()).called(1);
    });
  });

  group('Given a server that fails', () {
    late Future commandResult;

    setUp(() {
      when(
        () => client.adminMigration.recordSubscriptionEnds(
          afterAllocationId: any(named: 'afterAllocationId'),
        ),
      ).thenThrow(Exception('server error'));

      commandResult = cli.run(['admin', 'record-subscription-ends']);
    });

    test('when running the admin record subscription ends command '
        'then it throws ErrorExitException', () async {
      await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
    });

    test('when running the admin record subscription ends command '
        'then it logs the failure', () async {
      await commandResult.catchError((_) {});

      expect(
        logger.errorCalls.first.message,
        'Failed to record the subscription ends',
      );
    });
  });
}
