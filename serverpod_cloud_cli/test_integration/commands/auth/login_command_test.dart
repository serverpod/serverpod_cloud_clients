import 'dart:async';
import 'dart:io';

import 'package:config/config.dart' show UsageException;
import 'package:ground_control_client/ground_control_client_test_tools.dart';
import 'package:ground_control_client_mock/ground_control_client_mock.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command_runner.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cloud_cli_service_provider.dart';
import 'package:serverpod_cloud_cli/persistent_storage/models/serverpod_cloud_auth_data.dart';
import 'package:serverpod_cloud_cli/persistent_storage/resource_manager.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';
import 'package:test/test.dart';
import 'package:uuid/uuid.dart';

import '../../../test_utils/command_logger_matchers.dart';
import '../../../test_utils/test_command_logger.dart';
import '../../../test_utils/wait_for_callback_info.dart';

void main() {
  final logger = TestCommandLogger();
  final cli = CloudCliCommandRunner.create(logger: logger);

  final testCacheFolderPath = p.join('test_integration', const Uuid().v4());

  tearDown(() {
    final directory = Directory(testCacheFolderPath);
    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }

    logger.clear();
  });

  group('Given stored credentials', () {
    setUp(() async {
      await ResourceManager.storeServerpodCloudAuthData(
        authData: ServerpodCloudAuthData('my-token'),
        localStoragePath: testCacheFolderPath,
      );
    });

    tearDown(() async {
      await ResourceManager.removeServerpodCloudAuthData(
        localStoragePath: testCacheFolderPath,
      );
    });

    test(
      'when logging in through cli then ErrorExitException with exit code 1 is thrown.',
      () async {
        final result = cli.run([
          'auth',
          'login',
          '--config-dir',
          testCacheFolderPath,
        ]);

        await expectLater(
          result,
          throwsA(
            isA<ErrorExitException>().having(
              (e) => e.exitCode,
              'exitCode',
              equals(1),
            ),
          ),
        );
      },
    );

    test(
      'when logging in through cli then "logout first to log in again" message is logged.',
      () async {
        try {
          await cli.run(['auth', 'login', '--config-dir', testCacheFolderPath]);
        } catch (_) {}

        expect(logger.errorCalls, isNotEmpty);
        expect(
          logger.errorCalls.first,
          equalsErrorCall(
            message:
                'Detected an existing login session for Serverpod Cloud. '
                'Log out first to log in again.',
          ),
        );
        expect(logger.terminalCommandCalls, isNotEmpty);
        expect(
          logger.terminalCommandCalls.first,
          equalsTerminalCommandCall(command: 'scloud auth logout'),
        );
      },
    );
  });

  group('Given no stored credentials', () {
    test(
      'when logging in with --non-interactive then throws UsageException',
      () async {
        final result = cli.run([
          'auth',
          'login',
          '--non-interactive',
          '--config-dir',
          testCacheFolderPath,
        ]);

        await expectLater(
          result,
          throwsA(
            isA<UsageException>().having(
              (e) => e.message,
              'message',
              'Interactive commands cannot run with "--non-interactive".',
            ),
          ),
        );
      },
    );
  });

  group('Given response with token', () {
    const testToken = 'myTestToken';
    late Completer tokenSent;
    setUp(() async {
      tokenSent = Completer();

      unawaited(
        CallbackHelper.completeAuthCallback(
          logger: logger,
          completer: tokenSent,
          token: testToken,
        ),
      );
    });

    group('when logging in through cli', () {
      late Future cliOnDone;
      setUp(() async {
        cliOnDone = cli.run([
          'auth',
          'login',
          '--no-browser',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      tearDown(() async {
        await ResourceManager.removeServerpodCloudAuthData(
          localStoragePath: testCacheFolderPath,
        );
      });

      test('then cli command completes.', () async {
        await tokenSent.future;

        await expectLater(cliOnDone, completes);
      });

      test('then the sign-in link names no referrer', () async {
        await tokenSent.future;
        await cliOnDone;

        expect(
          logger.infoCalls,
          everyElement(
            isA<InfoCall>().having(
              (call) => call.message,
              'message',
              isNot(contains('from=')),
            ),
          ),
        );
      });

      test('then the cloud data with token is stored.', () async {
        await tokenSent.future;

        await cliOnDone;

        final storedCloudData =
            await ResourceManager.tryFetchServerpodCloudAuthData(
              localStoragePath: testCacheFolderPath,
              logger: logger,
            );
        expect(storedCloudData?.token, testToken);
      });
    });

    group('when logging in through cli with a referrer', () {
      late Future cliOnDone;
      setUp(() async {
        cliOnDone = cli.run([
          'auth',
          'login',
          '--no-browser',
          '--referrer',
          'appStudio',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      tearDown(() async {
        await ResourceManager.removeServerpodCloudAuthData(
          localStoragePath: testCacheFolderPath,
        );
      });

      test('then the sign-in link names the referrer', () async {
        await tokenSent.future;
        await cliOnDone;

        expect(
          logger.infoCalls,
          contains(
            isA<InfoCall>().having(
              (call) => call.message,
              'message',
              contains('from=appStudio'),
            ),
          ),
        );
      });
    });

    group('when logging in through cli with mock client returning user', () {
      const cloudUserId = 123;
      late CloudCliCommandRunner mockCli;
      late ClientMock mockClient;

      setUp(() async {
        mockClient = ClientMock();
        when(() => mockClient.users.readUser()).thenAnswer(
          (_) async => UserBuilder()
              .withId(cloudUserId)
              .withEmail('test@example.com')
              .withUserAuthId('user-auth-id')
              .build(),
        );
        mockCli = CloudCliCommandRunner.create(
          logger: logger,
          serviceProvider: CloudCliServiceProvider(
            apiClientFactory: (_) => mockClient,
          ),
        );
      });

      tearDown(() async {
        await ResourceManager.removeServerpodCloudAuthData(
          localStoragePath: testCacheFolderPath,
        );
      });

      test('then cloud user data is stored.', () async {
        final cliOnDone = mockCli.run([
          'auth',
          'login',
          '--no-browser',
          '--config-dir',
          testCacheFolderPath,
        ]);

        await tokenSent.future;
        await cliOnDone;

        final storedCloudUserData =
            ResourceManager.tryFetchServerpodCloudUserDataSync(
              localStoragePath: testCacheFolderPath,
            );
        expect(storedCloudUserData, isNotNull);
        expect(storedCloudUserData!.id, equals(cloudUserId.toString()));
      });

      test('then the user auth id is stored.', () async {
        final cliOnDone = mockCli.run([
          'auth',
          'login',
          '--no-browser',
          '--config-dir',
          testCacheFolderPath,
        ]);

        await tokenSent.future;
        await cliOnDone;

        final storedCloudUserData =
            ResourceManager.tryFetchServerpodCloudUserDataSync(
              localStoragePath: testCacheFolderPath,
            );
        expect(storedCloudUserData?.userAuthId, 'user-auth-id');
      });
    });

    group('when logging in through cli and the user has a user auth id', () {
      final analyticsEvents = <({String event, String? userAuthId})>[];
      late CloudCliCommandRunner analyticsCli;

      setUp(() async {
        analyticsEvents.clear();
        final mockClient = ClientMock();
        when(() => mockClient.users.readUser()).thenAnswer(
          (_) async => UserBuilder().withUserAuthId('user-auth-id').build(),
        );
        analyticsCli = CloudCliCommandRunner.create(
          logger: logger,
          serviceProvider: CloudCliServiceProvider(
            apiClientFactory: (_) => mockClient,
          ),
          onAnalyticsEvent: (event, properties, {userAuthId}) =>
              analyticsEvents.add((event: event, userAuthId: userAuthId)),
        );
      });

      tearDown(() async {
        await ResourceManager.removeServerpodCloudAuthData(
          localStoragePath: testCacheFolderPath,
        );
      });

      test(
        'with analytics then the signed in event is sent under the user auth id.',
        () async {
          final cliOnDone = analyticsCli.run([
            'auth',
            'login',
            '--no-browser',
            '--analytics',
            '--config-dir',
            testCacheFolderPath,
          ]);

          await tokenSent.future;
          await cliOnDone;

          expect(
            analyticsEvents.where((e) => e.event == 'serverpod_cli_signed_in'),
            [(event: 'serverpod_cli_signed_in', userAuthId: 'user-auth-id')],
          );
        },
      );

      test('with --no-analytics then no signed in event is sent.', () async {
        final cliOnDone = analyticsCli.run([
          'auth',
          'login',
          '--no-browser',
          '--no-analytics',
          '--config-dir',
          testCacheFolderPath,
        ]);

        await tokenSent.future;
        await cliOnDone;

        expect(analyticsEvents, isEmpty);
      });

      test(
        'with analytics and --no-persistent then no signed in event is sent.',
        () async {
          final cliOnDone = analyticsCli.run([
            'auth',
            'login',
            '--no-browser',
            '--no-persistent',
            '--analytics',
            '--config-dir',
            testCacheFolderPath,
          ]);

          await tokenSent.future;
          await cliOnDone;

          expect(
            analyticsEvents.map((e) => e.event),
            isNot(contains('serverpod_cli_signed_in')),
          );
        },
      );
    });

    group('when logging in through cli with --no-persistent flag', () {
      late Future cliOnDone;
      setUp(() async {
        cliOnDone = cli.run([
          'auth',
          'login',
          '--no-persistent',
          '--no-browser',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      tearDown(() async {
        await ResourceManager.removeServerpodCloudAuthData(
          localStoragePath: testCacheFolderPath,
        );
      });

      test('then cli command completes.', () async {
        await tokenSent.future;

        await expectLater(cliOnDone, completes);
      });

      test('then no cloud data is stored.', () async {
        await tokenSent.future;

        await cliOnDone;

        final storedCloudData =
            await ResourceManager.tryFetchServerpodCloudAuthData(
              localStoragePath: testCacheFolderPath,
              logger: logger,
            );
        expect(storedCloudData, isNull);
      });

      test('then no cloud user data is stored.', () async {
        await tokenSent.future;

        await cliOnDone;

        final storedCloudUserData =
            ResourceManager.tryFetchServerpodCloudUserDataSync(
              localStoragePath: testCacheFolderPath,
            );
        expect(storedCloudUserData, isNull);
      });
    });
  });

  group('Given response without token', () {
    late Completer tokenSent;
    setUp(() async {
      tokenSent = Completer();

      unawaited(
        CallbackHelper.completeAuthCallback(
          logger: logger,
          completer: tokenSent,
        ),
      );
    });

    group('when logging in through cli', () {
      tearDown(() async {
        await ResourceManager.removeServerpodCloudAuthData(
          localStoragePath: testCacheFolderPath,
        );
      });

      test('then cli command completes throws an exit exception.', () async {
        final cliOnDone = cli.run([
          'auth',
          'login',
          '--no-browser',
          '--config-dir',
          testCacheFolderPath,
        ]);

        await expectLater(
          Future.wait([cliOnDone, tokenSent.future]),
          throwsA(isA<ErrorExitException>()),
        );
      });

      test('then no cloud data is stored.', () async {
        final cliOnDone = cli.run([
          'auth',
          'login',
          '--no-browser',
          '--config-dir',
          testCacheFolderPath,
        ]);

        // Silence the error message.
        final cliFuture = cliOnDone.catchError((_) {});

        await tokenSent.future;

        await cliFuture;

        final storedCloudData =
            await ResourceManager.tryFetchServerpodCloudAuthData(
              logger: logger,
              localStoragePath: testCacheFolderPath,
            );
        expect(storedCloudData, isNull);
      });
    });
  });
}
