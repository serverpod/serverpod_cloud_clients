import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cli_tools/cli_tools.dart';
import 'package:ground_control_client/ground_control_client.dart';
import 'package:ground_control_client/ground_control_client_test_tools.dart';
import 'package:ground_control_client_mock/ground_control_client_mock.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:yaml_codec/yaml_codec.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command_runner.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/custom_domain/custom_domain_command.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cloud_cli_service_provider.dart';
import 'package:serverpod_cloud_cli/persistent_storage/models/serverpod_cloud_auth_data.dart';
import 'package:serverpod_cloud_cli/persistent_storage/resource_manager.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';
import 'package:test/test.dart';

import '../../../test_utils/command_logger_matchers.dart';
import '../../../test_utils/http_server_builder.dart';
import '../../../test_utils/test_command_logger.dart';

void main() {
  final logger = TestCommandLogger();
  final cli = CloudCliCommandRunner.create(logger: logger);

  final testCacheFolderPath = p.join('test_integration', const Uuid().v4());

  setUp(() async {
    await ResourceManager.storeLatestCliVersion(
      cliVersionData: PackageVersionData(
        Version(0, 0, 1),
        DateTime.now().add(Duration(days: 1)),
      ),
      logger: logger,
      localStoragePath: testCacheFolderPath,
    );
  });

  tearDown(() {
    final directory = Directory(testCacheFolderPath);
    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }

    logger.clear();
  });

  const projectId = 'projectId';

  test(
    'Given custom domains command when instantiated then requires login',
    () {
      expect(CloudCustomDomainCommand(logger: logger).requireLogin, isTrue);
    },
  );

  group('Given unauthenticated', () {
    late Uri localServerAddress;
    late Completer requestCompleter;
    late HttpServer server;

    setUp(() async {
      requestCompleter = Completer();
      await ResourceManager.storeServerpodCloudAuthData(
        authData: ServerpodCloudAuthData('my-token'),
        localStoragePath: testCacheFolderPath,
      );

      final serverBuilder = HttpServerBuilder();
      serverBuilder.withOnRequest((request) {
        requestCompleter.complete();
        request.response.statusCode = 401;
        request.response.close();
      });

      final (startedServer, serverAddress) = await serverBuilder.build();
      localServerAddress = serverAddress;
      server = startedServer;
    });

    tearDown(() async {
      await server.close(force: true);
    });

    group('when executing domain attach', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'domain',
          'attach',
          'domain.com',
          '--target',
          'api',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--no-warn-billing-overdue',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then throws exception', () async {
        await expectLater(requestCompleter.future, completes);
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
      });

      test('then logs error', () async {
        try {
          await commandResult;
        } catch (_) {}

        expect(logger.errorCalls, isNotEmpty);
        expect(
          logger.errorCalls.first,
          equalsErrorCall(
            message:
                'The credentials for this session seem to no longer be valid.',
          ),
        );
      });
    });

    group('when executing domain list', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'domain',
          'list',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--no-warn-billing-overdue',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then throws exception', () async {
        await expectLater(requestCompleter.future, completes);
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
      });

      test('then logs error', () async {
        try {
          await commandResult;
        } catch (_) {}

        expect(logger.errorCalls, isNotEmpty);
        expect(
          logger.errorCalls.first,
          equalsErrorCall(
            message:
                'The credentials for this session seem to no longer be valid.',
          ),
        );
      });
    });

    group('when executing domain detach and confirming prompt', () {
      late Future commandResult;
      setUp(() async {
        logger.answerNextConfirmWith(true);
        commandResult = cli.run([
          'domain',
          'detach',
          'domain.com',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--no-warn-billing-overdue',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then throws exception', () async {
        await expectLater(requestCompleter.future, completes);
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
      });

      test('then logs error', () async {
        try {
          await commandResult;
        } catch (_) {}

        expect(logger.errorCalls, isNotEmpty);
        expect(
          logger.errorCalls.first,
          equalsErrorCall(
            message:
                'The credentials for this session seem to no longer be valid.',
          ),
        );
      });
    });

    group('when executing domain verify', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'domain',
          'verify',
          'domain.com',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--no-warn-billing-overdue',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then throws exception', () async {
        await expectLater(requestCompleter.future, completes);
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
      });

      test('then logs error', () async {
        try {
          await commandResult;
        } catch (_) {}

        expect(logger.errorCalls, isNotEmpty);
        expect(
          logger.errorCalls.first,
          equalsErrorCall(
            message:
                'The credentials for this session seem to no longer be valid.',
          ),
        );
      });
    });
  });

  group('Given authenticated', () {
    setUp(() async {
      await ResourceManager.storeServerpodCloudAuthData(
        authData: ServerpodCloudAuthData('my-token'),
        localStoragePath: testCacheFolderPath,
      );
    });

    late Uri localServerAddress;
    late HttpServer server;

    tearDown(() async {
      await server.close(force: true);
    });

    group('when executing domain attach', () {
      late Future commandResult;
      setUp(() async {
        final serverBuilder = HttpServerBuilder();

        serverBuilder.withMethodResponse('customDomainName', 'add', (_) {
          return (
            200,
            CustomDomainNameWithDefaultDomains(
              customDomainName: CustomDomainName(
                name: 'www.domain.com',
                status: DomainNameStatus.needsSetup,
                target: DomainNameTarget.api,
                cloudCapsuleId: 'my-capsule',
                dnsRecordVerificationValue: 'projectId.api.serverpod.space',
                dnsRecordType: DnsRecordType.cname,
              ),
              defaultDomainsByTarget: {
                DomainNameTarget.api: '$projectId.api.serverpod.space',
                DomainNameTarget.insights:
                    '$projectId.insights.serverpod.space',
                DomainNameTarget.web: '$projectId.serverpod.space',
              },
            ),
          );
        });

        final (startedServer, serverAddress) = await serverBuilder.build();
        localServerAddress = serverAddress;
        server = startedServer;

        commandResult = cli.run([
          'domain',
          'attach',
          'www.domain.com',
          '--target',
          'api',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then command completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then logs success message', () async {
        await commandResult;

        expect(logger.successCalls, isNotEmpty);
        expect(
          logger.successCalls.first,
          equalsSuccessCall(
            message: 'Custom domain attached successfully!',
            newParagraph: true,
          ),
        );
      });

      test('then logs follow up instructions', () async {
        await commandResult;

        final followUpLogCalls = logger.infoCalls.map((call) => call.message);

        expect(followUpLogCalls, isNotEmpty);
        expect(
          followUpLogCalls,
          contains(
            predicate<String>(
              (m) => m.contains('Complete the setup by adding'),
            ),
          ),
        );
      });
    });

    group('when executing domain detach and confirming prompt', () {
      late Future commandResult;
      setUp(() async {
        final serverBuilder = HttpServerBuilder();

        serverBuilder.withMethodResponse('customDomainName', 'remove', (_) {
          return (200, '');
        });

        final (startedServer, serverAddress) = await serverBuilder.build();
        localServerAddress = serverAddress;
        server = startedServer;

        logger.answerNextConfirmWith(true);

        commandResult = cli.run([
          'domain',
          'detach',
          'domain.com',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then logs confirm message', () async {
        try {
          await commandResult;
        } catch (_) {}

        expect(logger.confirmCalls, isNotEmpty);
        expect(
          logger.confirmCalls.first,
          equalsConfirmCall(
            message:
                'Are you sure you want to delete the custom domain "domain.com"?',
            defaultValue: false,
          ),
        );
      });

      test('then completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then logs success message', () async {
        await commandResult;

        expect(logger.successCalls, isNotEmpty);
        expect(
          logger.successCalls.first,
          equalsSuccessCall(
            message: 'Successfully detached custom domain: domain.com.',
          ),
        );
      });
    });

    group('when executing domain detach and rejecting prompt', () {
      late Future commandResult;
      setUp(() async {
        final serverBuilder = HttpServerBuilder();

        serverBuilder.withMethodResponse('customDomainName', 'remove', (_) {
          return (200, '');
        });

        final (startedServer, serverAddress) = await serverBuilder.build();
        localServerAddress = serverAddress;
        server = startedServer;

        logger.answerNextConfirmWith(false);

        commandResult = cli.run([
          'domain',
          'detach',
          'domain.com',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then logs confirm message', () async {
        try {
          await commandResult;
        } catch (_) {}

        expect(logger.confirmCalls, isNotEmpty);
        expect(
          logger.confirmCalls.first,
          equalsConfirmCall(
            message:
                'Are you sure you want to delete the custom domain "domain.com"?',
            defaultValue: false,
          ),
        );
      });

      test('then throws exit exception', () async {
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
      });

      test('then logs no success message', () async {
        try {
          await commandResult;
        } catch (_) {}

        expect(logger.successCalls, isEmpty);
      });
    });

    group('and status is configured when executing domain verify', () {
      late Uri localServerAddress;

      late Future commandResult;

      setUp(() async {
        final serverBuilder = HttpServerBuilder();
        serverBuilder.withSuccessfulResponse(
          jsonEncode(DomainNameStatus.configured),
        );

        final (startedServer, serverAddress) = await serverBuilder.build();
        localServerAddress = serverAddress;
        server = startedServer;

        commandResult = cli.run([
          'domain',
          'verify',
          'domain.com',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then logs success message', () async {
        await commandResult;

        expect(logger.successCalls, isNotEmpty);
        expect(
          logger.successCalls.first,
          equalsSuccessCall(
            message:
                'Successfully verified the DNS record for the custom domain. It is now active.',
          ),
        );
      });
    });

    group('and status is pending when executing domain verify', () {
      late Uri localServerAddress;

      late Future commandResult;

      setUp(() async {
        final serverBuilder = HttpServerBuilder();
        serverBuilder.withSuccessfulResponse(
          jsonEncode(DomainNameStatus.pending),
        );

        final (startedServer, serverAddress) = await serverBuilder.build();
        localServerAddress = serverAddress;
        server = startedServer;

        commandResult = cli.run([
          'domain',
          'verify',
          'domain.com',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then logs success message', () async {
        await commandResult;

        expect(logger.infoCalls, isNotEmpty);
        expect(
          logger.infoCalls.first,
          equalsInfoCall(
            message:
                'The DNS record for the custom domain is verified but certificate creation is still pending. '
                'Try again in a few minutes.',
          ),
        );
      });
    });

    group('and status is needsSetup when executing domain verify', () {
      late Uri localServerAddress;

      late Future commandResult;

      setUp(() async {
        final serverBuilder = HttpServerBuilder();
        serverBuilder.withSuccessfulResponse(
          jsonEncode(DomainNameStatus.needsSetup),
        );

        final (startedServer, serverAddress) = await serverBuilder.build();
        localServerAddress = serverAddress;
        server = startedServer;

        commandResult = cli.run([
          'domain',
          'verify',
          'domain.com',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then logs information message about status', () async {
        await commandResult;

        expect(logger.infoCalls, isNotEmpty);
        expect(
          logger.infoCalls.first,
          equalsInfoCall(
            message: 'Failed to verify the DNS record for the custom domain.',
          ),
        );
      });
    });

    group('and call throws DNSVerificationFailedException', () {
      late Uri localServerAddress;

      late Future commandResult;

      setUp(() async {
        final serverBuilder = HttpServerBuilder();
        serverBuilder.withMethodResponse('customDomainName', 'refreshRecord', (
          _,
        ) {
          return (
            400,
            DNSVerificationFailedException(
              message: 'Could not find a CNAME record for the domain.',
            ),
          );
        });

        final (startedServer, serverAddress) = await serverBuilder.build();
        localServerAddress = serverAddress;
        server = startedServer;

        commandResult = cli.run([
          'domain',
          'verify',
          'domain.com',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then throws error exit exception', () async {
        await expectLater(
          commandResult,
          throwsA(
            isA<ErrorExitException>().having((e) => e.exitCode, 'exitCode', 1),
          ),
        );
      });

      test('then logs error message about the DNS record', () async {
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));

        expect(logger.errorCalls, hasLength(1));
        expect(
          logger.errorCalls.first,
          equalsErrorCall(
            message:
                'Failed to verify the DNS record for the custom domain: '
                'Could not find a CNAME record for the domain.',
          ),
        );
      });
    });

    group('and custom domains exist when executing domain list', () {
      late Uri localServerAddress;

      late Future commandResult;

      setUp(() async {
        final serverBuilder = HttpServerBuilder();
        serverBuilder.withSuccessfulResponse(
          jsonEncode(
            CustomDomainNameList(
              customDomainNames: [
                CustomDomainName(
                  cloudCapsuleId: 'my-capsule',
                  name: 'api.domain.com',
                  status: DomainNameStatus.configured,
                  target: DomainNameTarget.api,
                  dnsRecordVerificationValue: 'projectId.api.serverpod.space',
                  dnsRecordType: DnsRecordType.cname,
                ),
                CustomDomainName(
                  cloudCapsuleId: 'my-capsule',
                  name: 'domain.com',
                  status: DomainNameStatus.pending,
                  target: DomainNameTarget.web,
                  dnsRecordVerificationValue: 'projectId.serverpod.space',
                  dnsRecordType: DnsRecordType.cname,
                ),
                CustomDomainName(
                  cloudCapsuleId: 'my-capsule',
                  name: 'insights.domain.com',
                  status: DomainNameStatus.needsSetup,
                  target: DomainNameTarget.insights,
                  dnsRecordVerificationValue:
                      'projectId.insights.serverpod.space',
                  dnsRecordType: DnsRecordType.cname,
                ),
              ],
              defaultDomainsByTarget: {
                DomainNameTarget.api: 'my-magical-project.api.serverpod.space',
                DomainNameTarget.insights:
                    'my-magical-project.insights.serverpod.space',
                DomainNameTarget.web: 'my-magical-project.serverpod.space',
              },
            ),
          ),
        );

        final (startedServer, serverAddress) = await serverBuilder.build();
        localServerAddress = serverAddress;
        server = startedServer;

        commandResult = cli.run([
          'domain',
          'list',
          '--project',
          projectId,
          '--api-url',
          localServerAddress.toString(),
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then logs success message', () async {
        await commandResult;

        expect(logger.lineCalls, isNotEmpty);
        final lines = logger.lineCalls.map((c) => c.line).toList();

        expect(
          lines,
          contains(
            predicate<String>(
              (l) =>
                  l.contains('Custom domain name') &&
                  l.contains('Target') &&
                  l.contains('Status'),
            ),
          ),
        );
        expect(
          lines,
          contains(
            stringContainsInOrder(['api.domain.com', 'api', 'Configured']),
          ),
        );
        expect(
          lines,
          contains(
            predicate<String>(
              (l) =>
                  l.contains('domain.com') &&
                  l.contains('Certificate creation pending'),
            ),
          ),
        );
        expect(
          lines,
          contains(
            predicate<String>(
              (l) =>
                  l.contains('insights.domain.com') &&
                  l.contains('Needs setup'),
            ),
          ),
        );
      });
    });
  });

  group('Given authenticated with a mocked cloud client', () {
    final client = ClientMock(
      authKeyProvider: InMemoryKeyManager.authenticated(),
    );

    final mockedCli = CloudCliCommandRunner.create(
      logger: logger,
      serviceProvider: CloudCliServiceProvider(
        apiClientFactory: (globalCfg) => client,
      ),
    );

    group('and an apex web domain is attached', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.customDomainName.add(
            domainName: 'domain.com',
            target: DomainNameTarget.web,
            cloudCapsuleId: projectId,
          ),
        ).thenAnswer(
          (_) async => CustomDomainNameWithDefaultDomains(
            customDomainName: CustomDomainName(
              name: 'domain.com',
              status: DomainNameStatus.needsSetup,
              target: DomainNameTarget.web,
              cloudCapsuleId: 'my-capsule',
              dnsRecordVerificationValue: 'scloud-verify=abc123',
              dnsRecordType: DnsRecordType.txt,
            ),
            defaultDomainsByTarget: {
              DomainNameTarget.api: '$projectId.api.serverpod.space',
              DomainNameTarget.insights: '$projectId.insights.serverpod.space',
              DomainNameTarget.web: '$projectId.serverpod.space',
            },
          ),
        );

        commandResult = mockedCli.run([
          'domain',
          'attach',
          'domain.com',
          '--target',
          'web',
          '--project',
          projectId,
          '--no-warn-billing-overdue',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then command completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then logs a www CNAME record for the apex web domain', () async {
        await commandResult;

        final boxMessages = logger.boxCalls.map((call) => call.message);

        expect(
          boxMessages,
          contains(
            predicate<String>(
              (m) => m.contains('CNAME') && m.contains('www.domain.com'),
            ),
          ),
        );
      });
    });

    void stubPlanType(final PlanType planType) {
      when(
        () => client.plans.getSubscriptionInfoOfProject(
          cloudProjectId: any(named: 'cloudProjectId'),
        ),
      ).thenAnswer(
        (_) async => SubscriptionInfoBuilder().withPlanType(planType).build(),
      );
    }

    void stubEmptyDomainList() {
      when(
        () => client.customDomainName.list(cloudCapsuleId: projectId),
      ).thenAnswer(
        (_) async => CustomDomainNameList(
          customDomainNames: [],
          defaultDomainsByTarget: {
            DomainNameTarget.api: '$projectId.api.serverpod.space',
          },
        ),
      );
    }

    final domainListArgs = [
      'domain',
      'list',
      '--project',
      projectId,
      '--no-warn-billing-overdue',
      '--config-dir',
      testCacheFolderPath,
    ];

    group('and the plan does not include custom domains', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.customDomainName.add(
            domainName: 'domain.com',
            target: DomainNameTarget.web,
            cloudCapsuleId: projectId,
          ),
        ).thenThrow(
          ProcurementDeniedException(
            message:
                "Custom domains are not available for this project's plan.",
            reason: ProcurementDeniedReason.productNotAvailable,
          ),
        );

        commandResult = mockedCli.run([
          'domain',
          'attach',
          'domain.com',
          '--target',
          'web',
          '--project',
          projectId,
          '--no-warn-billing-overdue',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      tearDown(() {
        reset(client.customDomainName);
      });

      test('then domain attach throws exception', () async {
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
      });

      test(
        'then domain attach logs the denial with the plan upgrade hint',
        () async {
          await commandResult.catchError((_) {});

          final error = logger.errorCalls.single;
          expect(
            error.message,
            "Custom domains are not available for this project's plan.",
          );
          expect(
            error.hint,
            startsWith('Custom domains are available on the Growth plan.\n'),
          );
          expect(error.hint, contains('/project/$projectId/plan-and-settings'));
        },
      );
    });

    group('and the account has no billing details', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.customDomainName.add(
            domainName: 'domain.com',
            target: DomainNameTarget.web,
            cloudCapsuleId: projectId,
          ),
        ).thenThrow(
          ProcurementDeniedException(
            message: 'Billing details are required to add a custom domain.',
            reason: ProcurementDeniedReason.billingInfoRequired,
          ),
        );

        commandResult = mockedCli.run([
          'domain',
          'attach',
          'domain.com',
          '--target',
          'web',
          '--project',
          projectId,
          '--no-warn-billing-overdue',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      tearDown(() {
        reset(client.customDomainName);
      });

      test('then domain attach throws exception', () async {
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
      });

      test(
        'then domain attach logs the denial with a link to add billing details',
        () async {
          await commandResult.catchError((_) {});

          final error = logger.errorCalls.single;
          expect(
            error.message,
            'Billing details are required to add a custom domain.',
          );
          expect(error.hint, contains('/account/billing'));
        },
      );
    });

    group('and no custom domains exist on the starter plan', () {
      setUp(() {
        stubEmptyDomainList();
        stubPlanType(PlanType.starter);
      });

      tearDown(() {
        reset(client.customDomainName);
        reset(client.plans);
      });

      test('then domain list still shows the default domains', () async {
        await mockedCli.run(domainListArgs);

        expect(
          logger.lineCalls.map((c) => c.line),
          contains(contains('$projectId.api.serverpod.space')),
        );
      });

      test('then domain list points at the plan page instead of an empty '
          'table', () async {
        await mockedCli.run(domainListArgs);

        expect(
          logger.infoCalls.map((c) => c.message),
          contains(
            stringContainsInOrder([
              'Custom domains are available on the Growth plan.',
              '/project/$projectId/plan-and-settings',
            ]),
          ),
        );
        expect(
          logger.lineCalls.map((c) => c.line),
          isNot(contains('<no rows data>')),
        );
      });

      test(
        'then --format json emits the domain list without the hint',
        () async {
          await mockedCli.run([...domainListArgs, '--format', 'json']);

          final decoded = jsonDecode(logger.rawCalls.single.content) as Map;
          expect(decoded['customDomainNames'], isEmpty);
          expect(decoded['defaultDomainsByTarget'], isNotEmpty);
          expect(logger.infoCalls, isEmpty);
          expect(logger.lineCalls, isEmpty);
        },
      );

      test(
        'then --format yaml emits the domain list without the hint',
        () async {
          await mockedCli.run([...domainListArgs, '--format', 'yaml']);

          final decoded = yamlDecode(logger.rawCalls.single.content) as Map;
          expect(decoded['customDomainNames'], isEmpty);
          expect(logger.infoCalls, isEmpty);
          expect(logger.lineCalls, isEmpty);
        },
      );
    });

    group('and no custom domains exist on the growth plan', () {
      setUp(() {
        stubEmptyDomainList();
        stubPlanType(PlanType.growth);
      });

      tearDown(() {
        reset(client.customDomainName);
        reset(client.plans);
      });

      test('then domain list shows an empty custom domain table', () async {
        await mockedCli.run(domainListArgs);

        final lines = logger.lineCalls.map((c) => c.line);
        expect(
          lines,
          contains(
            predicate<String>(
              (l) => l.contains('Custom domain name') && l.contains('Status'),
            ),
          ),
        );
        expect(lines, contains('<no rows data>'));
        expect(logger.infoCalls, isEmpty);
      });
    });

    group('and a non-web apex domain is attached', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.customDomainName.add(
            domainName: 'domain.com',
            target: DomainNameTarget.api,
            cloudCapsuleId: projectId,
          ),
        ).thenAnswer(
          (_) async => CustomDomainNameWithDefaultDomains(
            customDomainName: CustomDomainName(
              name: 'domain.com',
              status: DomainNameStatus.needsSetup,
              target: DomainNameTarget.api,
              cloudCapsuleId: 'my-capsule',
              dnsRecordVerificationValue: 'scloud-verify=abc123',
              dnsRecordType: DnsRecordType.txt,
            ),
            defaultDomainsByTarget: {
              DomainNameTarget.api: '$projectId.api.serverpod.space',
              DomainNameTarget.insights: '$projectId.insights.serverpod.space',
              DomainNameTarget.web: '$projectId.serverpod.space',
            },
          ),
        );

        commandResult = mockedCli.run([
          'domain',
          'attach',
          'domain.com',
          '--target',
          'api',
          '--project',
          projectId,
          '--no-warn-billing-overdue',
          '--config-dir',
          testCacheFolderPath,
        ]);
      });

      test('then command completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then logs no www CNAME record', () async {
        await commandResult;

        final boxMessages = logger.boxCalls.map((call) => call.message);

        expect(
          boxMessages,
          isNot(
            contains(predicate<String>((m) => m.contains('www.domain.com'))),
          ),
        );
      });
    });
  });
}
