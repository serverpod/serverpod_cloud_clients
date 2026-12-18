@Tags(['concurrency_one']) // due to current directory manipulation
library;

import 'dart:async';
import 'dart:convert';

import 'package:ground_control_client/ground_control_client.dart';
import 'package:config/config.dart' show UsageException;
import 'package:ground_control_client/ground_control_client_test_tools.dart';
import 'package:ground_control_client_mock/ground_control_client_mock.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command_runner.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/launch/launch_command.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cloud_cli_service_provider.dart';
import 'package:serverpod_cloud_cli/constants.dart' show VersionConstants;
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';
import 'package:serverpod_cloud_shared/serverpod_cloud_shared.dart';
import 'package:test/test.dart';
import 'package:test_descriptor/test_descriptor.dart' as d;

import '../../../test/util/inline_tui/helpers/fake_terminal.dart';
import '../../../test_utils/command_logger_matchers.dart';
import '../../../test_utils/project_factory.dart';
import '../../../test_utils/push_current_dir.dart';
import '../../../test_utils/test_command_logger.dart';
import '../../../test_utils/wait_for_callback_info.dart';

/// A Serverpod config file content that declares a database,
/// causing the database to be detected as used by the project.
const _databaseConfigYaml = '''
database:
  host: localhost
  port: 8090
  name: my_project
  user: postgres
''';

/// A passwords.yaml with custom secrets across sections plus platform-managed
/// secrets that launch should ignore when offering to set passwords.
/// Production values take precedence over shared for the same name.
const _passwordsYamlWithCustomSecrets = '''
shared:
  aSharedPassword: 'shared-secret'
  apiKey: 'shared-api-key'
production:
  database: 'db-password'
  serviceSecret: 'service-secret-value'
  apiKey: 'prod-api-key'
  customPassword: 'custom-value'
development:
  localOnlyPassword: 'local-secret'
''';

/// Simulates the console redirecting back to the CLI's local callback server
/// with [projectId] once the launch command logs the project-creation handoff
/// URL. Returns a completer that completes when the callback has been made.
Completer<void> simulateConsoleProjectCreation(
  TestCommandLogger logger, {
  required String projectId,
}) {
  final completer = Completer<void>();
  unawaited(
    CallbackHelper.completeProjectCreateCallback(
      logger: logger,
      completer: completer,
      projectId: projectId,
    ),
  );
  return completer;
}

void main() {
  final logger = TestCommandLogger();
  final client = ClientMock(
    authKeyProvider: InMemoryKeyManager.authenticated(),
  );
  final mockFileUploader = MockFileUploader();
  final cli = CloudCliCommandRunner.create(
    logger: logger,
    version: Version.parse('999.0.0'),
    serviceProvider: CloudCliServiceProvider(
      apiClientFactory: (globalCfg) => client,
      fileUploaderFactory: (_) => mockFileUploader,
    ),
  );

  const projectId = 'my-project-id';
  const projectUuid = '586a138e-66f3-4dcb-b2e6-bb2d38ab4a4a';
  const bucketName = 'bucket';

  final Map<String, dynamic> descriptionContent = {
    'url':
        "http://$bucketName.localhost:8000/$projectId%2F$projectUuid.zip?X-Goog-Algorithm=GOOG4-RSA-SHA256&X-Goog-Credential=test-service-bucket%40hosting-example-414217.iam.gserviceaccount.com%2F20240909%2Fauto%2Fstorage%2Fgoog4_request&X-Goog-Date=20240909T094501Z&X-Goog-Expires=600&X-Goog-SignedHeaders=accept%3Bcontent-type%3Bhost%3Bx-goog-meta-tenant-project-id&x-goog-signature=2a3432d7e650cd7f32e4b6ddb01051390ae40084fb45f7af25cfaa891f33425d7bf64939b78b9e339b28bcf5238dfb58c67fd8e1eb8957c2df22b1b91d1f01a3ecd1ad4217a570a7e7a80e2999164ca7d920058bfdf52851341fe3c85340da14917026c8efae8f733d5d6548a149ae0558f88307bfcf23f97c2a141317d2be5cf4035488bd7b01137333250be11a174e73096674d8eaffcc7c7d2849044a3eb7669c35f7e421f99ab9557610478c96b68b29962fa1ea002cf76a09a0f302c66157844bd1a2b4b8a36378fd18f8a8dab750d955ff1866c9b20105c56b1f3ebf88c4dcf75043518c74d3d25c54673557b397ba1e31336766004c06ddf7bbbe1940\\",
    'type': 'binary',
    'method': 'PUT',
    'headers': {
      'content-type': 'application/octet-stream',
      'accept': '*/*',
      'x-goog-meta-tenant-project-id': projectId,
      'x-goog-meta-upload-id': 'upload-$projectUuid',
      'host': '$bucketName.localhost:8000',
    },
  };

  setUpAll(() {
    registerFallbackValue(Uuid().v4obj());
  });

  setUp(() async {
    mockFileUploader.init();
    logger.clear();
    reset(client.compute);
    when(
      () => client.compute.readCompute(
        cloudCapsuleId: any(named: 'cloudCapsuleId'),
      ),
    ).thenAnswer((_) async => ComputeInfoBuilder().withMaxInstances(1).build());
    reset(client.platform);
    when(() => client.platform.getDartSdkVersionPolicy()).thenAnswer(
      (_) async => DartSdkVersionPolicyBuilder()
          .withSupportedVersions([
            '3.7',
            '3.8',
            '3.9',
            '3.10',
            '3.11',
            '3.12',
            '3.13',
            '3.14',
          ])
          .withMinVersionInclusive('3.7.0')
          .withMaxVersionExclusive('3.15.0')
          .build(),
    );

    // sentinel .git file to prevent search above the sandbox root
    await d.file('.git').create();
  });

  tearDown(() {
    clearInteractions(client.plans);
    clearInteractions(client.projects);
    clearInteractions(client.billing);
  });

  test(
    'Given project launch command when instantiated then it does not require login before running',
    () {
      expect(CloudLaunchCommand(logger: logger).requireLogin, isFalse);
    },
  );

  group('Given not authenticated and a serverpod directory', () {
    const consoleProjectId = 'console-project';
    final client = ClientMock(
      authKeyProvider: InMemoryKeyManager.unauthenticated(),
    );
    final cli = CloudCliCommandRunner.create(
      logger: logger,
      version: Version.parse('999.0.0'),
      serviceProvider: CloudCliServiceProvider(
        apiClientFactory: (globalCfg) => client,
        fileUploaderFactory: (_) => mockFileUploader,
      ),
    );
    late String testProjectDir;

    setUp(() async {
      when(
        () => client.users.readUser(),
      ).thenAnswer((_) async => UserBuilder().build());
      when(() => client.platform.getDartSdkVersionPolicy()).thenAnswer(
        (_) async => DartSdkVersionPolicyBuilder()
            .withSupportedVersions(['3.7', '3.8', '3.9', '3.10', '3.11'])
            .withMinVersionInclusive('3.7.0')
            .withMaxVersionExclusive('3.15.0')
            .build(),
      );
      when(
        () => client.projects.listProjectsInfo(
          includeLatestDeployAttemptTime: any(
            named: 'includeLatestDeployAttemptTime',
          ),
        ),
      ).thenAnswer(
        (_) async => [
          ProjectInfoBuilder()
              .withProject(
                ProjectBuilder().withCloudProjectId(consoleProjectId),
              )
              .build(),
        ],
      );
      when(
        () => client.projects.fetchProjectConfig(
          cloudProjectId: any(named: 'cloudProjectId'),
        ),
      ).thenAnswer(
        (invocation) async => ProjectConfig(
          projectId: invocation.namedArguments[#cloudProjectId],
        ),
      );

      await ProjectFactory.serverpodServerDir(
        withDirectoryName: 'server_dir',
      ).create();
      testProjectDir = p.join(d.sandbox, 'server_dir');
    });

    group('when executing launch and the console selects a project', () {
      late Future commandResult;
      setUp(() async {
        logger.inlineTerminal = FakeTerminal()..queueInput(FakeTerminal.escape);
        final loggedIn = Completer<void>();
        unawaited(
          CallbackHelper.completeAuthCallback(
            logger: logger,
            completer: loggedIn,
            token: 'myTestToken',
            projectId: consoleProjectId,
          ),
        );

        commandResult = cli.run([
          'launch',
          '--project-dir',
          testProjectDir,
          '--config-dir',
          d.sandbox,
          '--no-deploy',
          '--no-browser',
        ]);
        await loggedIn.future;
      });

      test(
        'then the sign-in link asks the console to select a project',
        () async {
          await commandResult;

          expect(
            logger.infoCalls,
            contains(
              isA<InfoCall>().having(
                (call) => call.message,
                'message',
                contains('select-project=true'),
              ),
            ),
          );
        },
      );

      test('then the terminal project selection is skipped', () async {
        await commandResult;

        final output = (logger.inlineTerminal as FakeTerminal).output;
        expect(output, isNot(contains('Select a Serverpod Cloud project')));
      });

      test('then writes scloud.yaml with the selected project', () async {
        await commandResult;

        final expected = d.dir('server_dir', [
          d.file('scloud.yaml', contains('projectId: "$consoleProjectId"')),
        ]);
        await expectLater(expected.validate(), completes);
      });
    });

    group('when executing launch and the console only logs in', () {
      late Future commandResult;
      setUp(() async {
        logger.inlineTerminal = FakeTerminal()..queueInput(FakeTerminal.escape);
        final loggedIn = Completer<void>();
        unawaited(
          CallbackHelper.completeAuthCallback(
            logger: logger,
            completer: loggedIn,
            token: 'myTestToken',
          ),
        );

        commandResult = cli.run([
          'launch',
          '--project-dir',
          testProjectDir,
          '--config-dir',
          d.sandbox,
          '--no-deploy',
          '--no-browser',
        ]);
        await loggedIn.future;
      });

      test('then the terminal project selection is shown', () async {
        await commandResult.catchError((_) {});

        final output = (logger.inlineTerminal as FakeTerminal).output;
        expect(output, contains('Select a Serverpod Cloud project'));
      });

      test(
        'then cancelling the terminal project selection throws UserAbortException',
        () async {
          await expectLater(commandResult, throwsA(isA<UserAbortException>()));
        },
      );
    });

    group('when executing launch with an scloud.yaml project', () {
      late Future commandResult;
      setUp(() async {
        await d.file(p.join(testProjectDir, 'scloud.yaml'), '''
project:
  projectId: "$consoleProjectId"
''').create();

        final loggedIn = Completer<void>();
        unawaited(
          CallbackHelper.completeAuthCallback(
            logger: logger,
            completer: loggedIn,
            token: 'myTestToken',
          ),
        );

        commandResult = cli.run([
          'launch',
          '--project-dir',
          testProjectDir,
          '--config-dir',
          d.sandbox,
          '--wet-run',
          '--no-browser',
        ]);
        await loggedIn.future;
      });

      test('then the sign-in link does not ask to select a project', () async {
        await commandResult.catchError((_) {});

        expect(
          logger.infoCalls,
          isNot(
            contains(
              isA<InfoCall>().having(
                (call) => call.message,
                'message',
                contains('select-project'),
              ),
            ),
          ),
        );
      });
    });

    group('when executing launch with --project', () {
      late Future commandResult;
      setUp(() async {
        final loggedIn = Completer<void>();
        unawaited(
          CallbackHelper.completeAuthCallback(
            logger: logger,
            completer: loggedIn,
            token: 'myTestToken',
          ),
        );

        commandResult = cli.run([
          'launch',
          '--project',
          consoleProjectId,
          '--project-dir',
          testProjectDir,
          '--config-dir',
          d.sandbox,
          '--no-deploy',
          '--no-browser',
        ]);
        await loggedIn.future;
      });

      test('then the sign-in link does not ask to select a project', () async {
        await commandResult;

        expect(
          logger.infoCalls,
          isNot(
            contains(
              isA<InfoCall>().having(
                (call) => call.message,
                'message',
                contains('select-project'),
              ),
            ),
          ),
        );
      });
    });
  });

  group('Given authenticated', () {
    final attemptId = Uuid().v4obj();
    setUpAll(() async {
      client.authKeyProvider = InMemoryKeyManager.authenticated();

      when(
        () => client.projects.listProjectsInfo(
          includeLatestDeployAttemptTime: any(
            named: 'includeLatestDeployAttemptTime',
          ),
        ),
      ).thenAnswer((_) async => Future.value([]));

      when(
        () => client.projects.fetchProjectConfig(
          cloudProjectId: any(named: 'cloudProjectId'),
        ),
      ).thenAnswer(
        (invocation) async => Future.value(
          ProjectConfig(projectId: invocation.namedArguments[#cloudProjectId]),
        ),
      );

      when(
        () => client.database.enableDatabase(
          cloudCapsuleId: any(named: 'cloudCapsuleId'),
        ),
      ).thenAnswer((_) async => {});

      when(
        () => client.deploy.createUploadDescription(
          any(),
          serverpodVersion: any(named: 'serverpodVersion'),
          dartVersion: any(named: 'dartVersion'),
          commitHash: any(named: 'commitHash'),
          commitMessage: any(named: 'commitMessage'),
          branch: any(named: 'branch'),
          resumable: any(named: 'resumable'),
          archiveSize: any(named: 'archiveSize'),
        ),
      ).thenAnswer((_) async => jsonEncode(descriptionContent));

      final attemptStages = [
        DeployAttemptStage(
          cloudCapsuleId: projectId,
          attemptId: attemptId,
          stageType: DeployStageType.upload,
          stageStatus: DeployProgressStatus.success,
        ),
      ];

      when(
        () => client.status.getDeployAttemptId(
          cloudCapsuleId: projectId,
          attemptNumber: 0,
        ),
      ).thenAnswer((_) async => attemptStages.first.attemptId);

      when(
        () => client.status.getDeployAttemptStatus(
          cloudCapsuleId: projectId,
          attemptId: attemptStages.first.attemptId,
        ),
      ).thenAnswer((_) async => attemptStages);

      when(
        () => client.status.tailDeployAttemptStatus(
          cloudCapsuleId: any(named: 'cloudCapsuleId'),
          attemptId: any(named: 'attemptId'),
        ),
      ).thenAnswer((_) => Stream.fromIterable(attemptStages));

      when(
        () => client.plans.listProcuredPlanNames(),
      ).thenAnswer((invocation) async => Future.value([]));
      when(
        () => client.plans.listSubscriptions(),
      ).thenAnswer((invocation) async => Future.value([]));

      when(
        () => client.plans.procurePlan(
          planProductName: any(named: 'planProductName'),
        ),
      ).thenAnswer((invocation) async => Future.value(Uuid().v4obj()));

      when(
        () => client.plans.checkPlanAvailability(
          planProductName: any(named: 'planProductName'),
        ),
      ).thenAnswer((invocation) async => Future.value());

      when(() => client.billing.readOwner()).thenAnswer(
        (_) async => OwnerBuilder()
            .withBillingInfo(BillingInfoBuilder().withPrivateUser().build())
            .build(),
      );
    });

    group('when executing launch with --non-interactive', () {
      late Future commandResult;
      setUp(() {
        commandResult = cli.run(['launch', '--non-interactive']);
      });

      test('then throws UsageException', () async {
        await expectLater(
          commandResult,
          throwsA(
            isA<UsageException>().having(
              (e) => e.message,
              'message',
              'Interactive commands cannot run with "--non-interactive".',
            ),
          ),
        );
      });

      test('then logs no confirm message', () async {
        await commandResult.catchError((_) {});

        expect(logger.confirmCalls, isEmpty);
      });
    });

    group('and serverpod directory', () {
      late String testProjectDir;

      setUp(() async {
        await ProjectFactory.serverpodServerDir(
          withDirectoryName: 'server_dir',
          contents: [
            d.dir('config', [d.file('development.yaml', _databaseConfigYaml)]),
          ],
        ).create();
        testProjectDir = p.join(d.sandbox, 'server_dir');
      });

      group('when executing launch with all settings provided via args'
          ', with --no-pre-deploy-scripts'
          ', and approving confirmation,', () {
        late Future commandResult;
        setUp(() async {
          logger.answerNextConfirmsWith([
            true, // apply setup prompt
          ]);

          simulateConsoleProjectCreation(logger, projectId: projectId);

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--no-pre-deploy-scripts',
            '--no-browser',
          ]);

          await expectLater(commandResult, completes);
        });

        test('then logs no input prompts', () async {
          await commandResult.catchError((_) {});

          expect(logger.inputCalls, isEmpty);
        });

        test('then logs success messages', () async {
          expect(
            logger.progressCalls,
            containsAllInOrder([
              equalsProgressCall(message: "Configuration files written."),
            ]),
          );
        });

        test('then opens the console project-creation handoff link', () async {
          expect(
            logger.infoCalls.map((call) => call.message),
            contains(
              allOf(
                contains(ConsoleRoutes.createProject),
                contains('project-name=$projectId'),
                contains('database-enabled=true'),
                contains('return-url='),
              ),
            ),
          );
        });

        test('then logs access info message', () async {
          expect(logger.infoCalls, isNotEmpty);
          expect(
            logger.infoCalls,
            containsAllInOrder([
              equalsInfoCall(
                message:
                    'When the server has started, you can access it at:\n'
                    '   Web:      https://$projectId.serverpod.space/\n'
                    '   API:      https://$projectId.api.serverpod.space/\n'
                    '   Insights: https://$projectId.insights.serverpod.space/',
                newParagraph: true,
              ),
            ]),
          );
        });

        test('then logs deploy status messages', () async {
          expect(
            logger.progressCalls,
            containsAllInOrder([
              equalsProgressCall(message: "Zipping successful."),
              equalsProgressCall(message: "Upload successful."),
            ]),
          );
        });

        test('then logs deployments hint message', () async {
          expect(logger.terminalCommandCalls, hasLength(1));
          expect(
            logger.terminalCommandCalls,
            containsAllInOrder([
              equalsTerminalCommandCall(
                command: 'scloud help status',
                message:
                    'To see how to view deployment statuses, run this command:',
                newParagraph: true,
              ),
            ]),
          );
        });

        test('then writes scloud.yaml file', () async {
          final expected = d.dir(testProjectDir, [
            d.file(
              'scloud.yaml',
              contains('''
project:
  projectId: "$projectId"
'''),
            ),
          ]);
          await expectLater(expected.validate(), completes);
        });

        test('then .scloudignore is created in the project dir', () async {
          final expected = d.dir(testProjectDir, [
            d.file(
              '.scloudignore',
              contains(
                'This file specifies which files and directories should be ignored',
              ),
            ),
          ]);
          await expectLater(expected.validate(), completes);
        });

        test('then zipped project is accessible in bucket.', () async {
          await expectLater(mockFileUploader.uploadedData, isNotEmpty);
        });
      });

      group('when executing launch with --dart-version'
          ', with --no-pre-deploy-scripts'
          ', and approving confirmation,', () {
        setUp(() async {
          clearInteractions(client.deploy);
          logger.answerNextConfirmsWith([true]);

          simulateConsoleProjectCreation(logger, projectId: projectId);

          await expectLater(
            cli.run([
              'launch',
              '--project',
              projectId,
              '--project-dir',
              testProjectDir,
              '--no-pre-deploy-scripts',
              '--no-browser',
              '--dart-version',
              '3.13.0',
            ]),
            completes,
          );
        });

        test('then the flag version is sent as the Dart version', () async {
          verify(
            () => client.deploy.createUploadDescription(
              projectId,
              serverpodVersion: any(named: 'serverpodVersion'),
              dartVersion: '3.13.0',
              commitHash: any(named: 'commitHash'),
              commitMessage: any(named: 'commitMessage'),
              branch: any(named: 'branch'),
              resumable: any(named: 'resumable'),
              archiveSize: any(named: 'archiveSize'),
            ),
          ).called(1);
        });
      });

      group('when executing launch for a project without a database config'
          ', with --no-pre-deploy-scripts'
          ', and approving confirmation,', () {
        late String noDbProjectDir;
        late Future commandResult;
        setUp(() async {
          await ProjectFactory.serverpodServerDir(
            withDirectoryName: 'no_db_server_dir',
            contents: [
              d.dir('config', [
                d.file('development.yaml', '''
apiServer:
  port: 8080
'''),
              ]),
            ],
          ).create();
          noDbProjectDir = p.join(d.sandbox, 'no_db_server_dir');

          clearInteractions(client.database);
          logger.answerNextConfirmsWith([
            true, // apply setup prompt
          ]);

          simulateConsoleProjectCreation(logger, projectId: projectId);

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            noDbProjectDir,
            '--no-pre-deploy-scripts',
            '--no-browser',
          ]);

          await expectLater(commandResult, completes);
        });

        test('then forwards database-disabled to the console', () async {
          expect(
            logger.infoCalls.map((call) => call.message),
            contains(contains('database-enabled=false')),
          );
        });

        test('then does not request database creation', () async {
          expect(
            logger.progressCalls.map((call) => call.message),
            isNot(contains('Database creation request sent.')),
          );
          verifyNever(
            () => client.database.enableDatabase(
              cloudCapsuleId: any(named: 'cloudCapsuleId'),
            ),
          );
        });
      });

      group('when executing launch with --wet-run'
          ', with --no-pre-deploy-scripts'
          ', and approving confirmation,', () {
        late Future commandResult;
        setUp(() async {
          logger.answerNextConfirmsWith([true]);

          simulateConsoleProjectCreation(logger, projectId: projectId);

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--no-pre-deploy-scripts',
            '--no-browser',
            '--wet-run',
          ]);

          await expectLater(commandResult, completes);
        });

        test('then logs wet run message instead of upload messages', () async {
          expect(
            logger.progressCalls,
            containsAllInOrder([
              equalsProgressCall(message: 'Zipping successful.'),
              equalsProgressCall(message: 'Wet run, skipping deployment.'),
            ]),
          );
          expect(
            logger.progressCalls.map((call) => call.message),
            isNot(contains('Uploading project')),
          );
        });

        test('then does not upload the project', () async {
          expect(mockFileUploader.uploadedData, isEmpty);
        });

        test('then logs not deployed message', () async {
          expect(logger.terminalCommandCalls, isEmpty);
          expect(
            logger.infoCalls,
            contains(
              equalsInfoCall(
                message:
                    'The project was not deployed. '
                    'Run the command again without --wet-run to deploy it.',
                newParagraph: true,
              ),
            ),
          );
        });

        test('then still writes scloud.yaml file', () async {
          final expected = d.dir(testProjectDir, [
            d.file(
              'scloud.yaml',
              contains('''
project:
  projectId: "$projectId"
'''),
            ),
          ]);
          await expectLater(expected.validate(), completes);
        });
      });

      group('and .tool-versions holds an unsupported Dart SDK version'
          ', when executing launch with --wet-run'
          ', with --no-pre-deploy-scripts'
          ', and approving confirmation,', () {
        late Future commandResult;
        setUp(() async {
          await d
              .file('.tool-versions', 'dart 3.20.0\n')
              .create(testProjectDir);

          logger.answerNextConfirmsWith([true]);

          simulateConsoleProjectCreation(logger, projectId: projectId);

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--no-pre-deploy-scripts',
            '--no-browser',
            '--wet-run',
          ]);
        });

        test('then throws ErrorExitException', () async {
          await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test(
          'then the error names .tool-versions as the source of the version',
          () async {
            await commandResult.catchError((_) {});

            expect(
              logger.errorCalls.map((call) => call.message),
              contains(allOf(contains('3.20.0'), contains('.tool-versions'))),
            );
          },
        );
      });

      group('when executing launch with flutter_build script in pubspec.yaml'
          ', disabling initial deploy'
          ' and approving confirmation', () {
        late String testProjectDir;
        late Future commandResult;

        setUp(() async {
          await d.dir('server_dir', [
            d.file('pubspec.yaml', '''
name: my_project_server
environment:
  sdk: ${ProjectFactory.validSdkVersion}
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
serverpod:
  scripts:
    flutter_build: dart run tool/build_web.dart
'''),
          ]).create();
          testProjectDir = p.join(d.sandbox, 'server_dir');

          logger.answerNextConfirmsWith([true]);

          simulateConsoleProjectCreation(logger, projectId: projectId);

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--no-deploy',
            '--no-browser',
          ]);

          await expectLater(commandResult, completes);
        });

        test('then writes scloud.yaml with pre-deploy hook', () async {
          final expected = d.dir(testProjectDir, [
            d.file(
              'scloud.yaml',
              allOf([
                contains('projectId: "$projectId"'),
                contains('pre_deploy:'),
                contains('serverpod generate'),
                contains('serverpod run flutter_build'),
              ]),
            ),
          ]);
          await expectLater(expected.validate(), completes);
        });
      });

      group('when executing launch with flutter_build script in pubspec.yaml'
          ', disabling initial deploy'
          ' and --no-pre-deploy-scripts', () {
        late String testProjectDir;
        late Future commandResult;

        setUp(() async {
          await d.dir('server_dir', [
            d.file('pubspec.yaml', '''
name: my_project_server
environment:
  sdk: ${ProjectFactory.validSdkVersion}
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
serverpod:
  scripts:
    flutter_build: dart run tool/build_web.dart
'''),
          ]).create();
          testProjectDir = p.join(d.sandbox, 'server_dir');

          logger.answerNextConfirmsWith([true]);

          simulateConsoleProjectCreation(logger, projectId: projectId);

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--no-deploy',
            '--no-pre-deploy-scripts',
            '--no-browser',
          ]);

          await expectLater(commandResult, completes);
        });

        test('then does not log pre-deploy hook messages', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.infoCalls.map((call) => call.message),
            isNot(contains(contains('as a pre-deploy hook'))),
          );
        });

        test(
          'then does not write any pre-deploy hook in scloud.yaml',
          () async {
            final expected = d.dir(testProjectDir, [
              d.file(
                'scloud.yaml',
                allOf([
                  contains('projectId: "$projectId"'),
                  isNot(contains('serverpod generate')),
                  isNot(contains('serverpod run flutter_build')),
                ]),
              ),
            ]);
            await expectLater(expected.validate(), completes);
          },
        );
      });

      group('when executing launch without flutter_build script in pubspec.yaml'
          ', disabling initial deploy'
          ' and approving confirmation', () {
        late String testProjectDir;
        late Future commandResult;

        setUp(() async {
          await ProjectFactory.serverpodServerDir(
            withDirectoryName: 'server_dir',
          ).create();
          testProjectDir = p.join(d.sandbox, 'server_dir');

          logger.answerNextConfirmsWith([true]);

          simulateConsoleProjectCreation(logger, projectId: projectId);

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--no-deploy',
            '--no-browser',
          ]);

          await expectLater(commandResult, completes);
        });
      });

      group('when executing launch with code generation hook suggestion'
          ', disabling initial deploy'
          ' and approving confirmation', () {
        late String testProjectDir;
        late Future commandResult;

        setUp(() async {
          await ProjectFactory.serverpodServerDir(
            withDirectoryName: 'server_dir',
          ).create();
          testProjectDir = p.join(d.sandbox, 'server_dir');

          logger.answerNextConfirmsWith([true]);

          simulateConsoleProjectCreation(logger, projectId: projectId);

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--no-deploy',
            '--no-browser',
          ]);

          await expectLater(commandResult, completes);
        });

        test('then writes scloud.yaml with pre-deploy hook', () async {
          final expected = d.dir(testProjectDir, [
            d.file(
              'scloud.yaml',
              allOf([contains('pre_deploy:'), contains('serverpod generate')]),
            ),
          ]);
          await expectLater(expected.validate(), completes);
        });
      });

      group('when executing launch with code generation hook suggestion '
          'and --no-pre-deploy-scripts', () {
        late String testProjectDir;
        late Future commandResult;

        setUp(() async {
          await ProjectFactory.serverpodServerDir(
            withDirectoryName: 'server_dir',
          ).create();
          testProjectDir = p.join(d.sandbox, 'server_dir');

          logger.answerNextConfirmsWith([true]);

          simulateConsoleProjectCreation(logger, projectId: projectId);

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--no-pre-deploy-scripts',
            '--no-browser',
          ]);

          await expectLater(commandResult, completes);
        });

        test(
          'then does not log code generation pre-deploy hook message',
          () async {
            await commandResult.catchError((_) {});

            expect(
              logger.infoCalls.map((call) => call.message),
              isNot(contains(contains('as a pre-deploy hook'))),
            );
          },
        );

        test('then does not write pre-deploy hook in scloud.yaml', () async {
          final expected = d.dir(testProjectDir, [
            d.file('scloud.yaml', isNot(contains('serverpod generate'))),
          ]);
          await expectLater(expected.validate(), completes);
        });
      });

      group('when an scloud.yaml exists with a matching project id', () {
        late Future commandResult;

        setUp(() async {
          await d.file(p.join(testProjectDir, 'scloud.yaml'), '''
project:
  projectId: "$projectId"
''').create();

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully', () async {
          await expectLater(commandResult, completes);
        });

        test('then no input or confirmation prompts are logged', () async {
          await commandResult.catchError((_) {});

          expect(logger.inputCalls, isEmpty);
          expect(logger.confirmCalls, isEmpty);
        });

        test('then the project is zipped and uploaded', () async {
          await commandResult;

          expect(
            logger.progressCalls.map((call) => call.message),
            containsAllInOrder(['Zipping project', 'Uploading project...']),
          );
          expect(mockFileUploader.uploadedData, isNotEmpty);
        });
      });

      group('when an scloud.yaml exists with a matching project id'
          ' and --wet-run is specified', () {
        late Future commandResult;

        setUp(() async {
          await d.file(p.join(testProjectDir, 'scloud.yaml'), '''
project:
  projectId: "$projectId"
''').create();

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--wet-run',
          ]);
        });

        test('then command completes successfully', () async {
          await expectLater(commandResult, completes);
        });

        test('then the project is zipped but not uploaded', () async {
          await commandResult;

          expect(
            logger.progressCalls.map((call) => call.message),
            containsAllInOrder([
              'Zipping project',
              'Wet run, skipping deployment.',
            ]),
          );
          expect(mockFileUploader.uploadedData, isEmpty);
        });
      });

      group('when an scloud.yaml exists with a matching project id'
          ' and the --dry-run alias is specified', () {
        late Future commandResult;

        setUp(() async {
          await d.file(p.join(testProjectDir, 'scloud.yaml'), '''
project:
  projectId: "$projectId"
''').create();

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--dry-run',
          ]);
        });

        test('then the project is zipped but not uploaded', () async {
          await commandResult;

          expect(
            logger.progressCalls.map((call) => call.message),
            containsAllInOrder([
              'Zipping project',
              'Wet run, skipping deployment.',
            ]),
          );
          expect(mockFileUploader.uploadedData, isEmpty);
        });
      });

      group('when an scloud.yaml exists with a mismatching project id'
          ' and declining confirmation', () {
        const mismatchingProjectId = 'other-project-id';
        late Future commandResult;

        setUp(() async {
          logger.answerNextConfirmsWith([false]);

          await d.file(p.join(testProjectDir, 'scloud.yaml'), '''
project:
  projectId: "$projectId"
''').create();

          commandResult = cli.run([
            'launch',
            '--project',
            mismatchingProjectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then throws ErrorExitException', () async {
          await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs confirmation-to-deploy message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.confirmCalls.map((call) => call.message),
            contains(contains('Continue with deployment')),
          );
        });

        test('then does not zip or upload the project', () async {
          await commandResult.catchError((_) {});

          expect(mockFileUploader.uploadedData, isEmpty);
        });
      });

      group('when an scloud.yaml exists with a mismatching project id'
          ' and approving confirmation', () {
        const mismatchingProjectId = 'other-project-id';
        late Future commandResult;

        setUp(() async {
          logger.answerNextConfirmsWith([true]);

          await d.file(p.join(testProjectDir, 'scloud.yaml'), '''
project:
  projectId: "$projectId"
''').create();

          commandResult = cli.run([
            'launch',
            '--project',
            mismatchingProjectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then logs confirmation-to-deploy message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.confirmCalls.map((call) => call.message),
            contains(contains('Continue with deployment')),
          );
        });

        test('then the project is zipped and uploaded', () async {
          await commandResult;

          expect(
            logger.progressCalls,
            containsAllInOrder([
              equalsProgressCall(message: "Zipping successful."),
              equalsProgressCall(message: "Upload successful."),
            ]),
          );
          expect(mockFileUploader.uploadedData, isNotEmpty);
        });
      });

      group('when executing launch with all settings provided via args '
          'and declining confirmation', () {
        late Future commandResult;
        setUp(() async {
          logger.answerNextConfirmsWith([false]);

          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            testProjectDir,
            '--no-browser',
          ]);
        });

        test('then throws ErrorExitException', () async {
          expect(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs no input prompts', () async {
          await commandResult.catchError((_) {});

          expect(logger.inputCalls, isEmpty);
        });

        test('then logs confirmation-to-apply message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.confirmCalls,
            contains(
              equalsConfirmCall(
                message:
                    'Open the browser and create a new Serverpod Cloud project?',
                defaultValue: true,
              ),
            ),
          );
        });

        test('then logs no success messages', () async {
          await commandResult.catchError((_) {});

          expect(logger.successCalls, isEmpty);
        });

        test('then logs cancellation info message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.infoCalls.last,
            equalsInfoCall(message: 'Setup cancelled.'),
          );
        });

        test('then does not write scloud.yaml file', () async {
          await commandResult.catchError((_) {});

          final expected = d.dir(testProjectDir, [d.nothing('scloud.yaml')]);
          await expectLater(expected.validate(), completes);
        });
      });

      group('when executing launch with all settings provided via args '
          'and project dir is not a serverpod server directory', () {
        late Future commandResult;
        setUp(() async {
          commandResult = cli.run([
            'launch',
            '--project',
            projectId,
            '--project-dir',
            d.sandbox,
          ]);
        });

        test('then throws ErrorExitException', () async {
          expect(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs error message for invalid project directory', () async {
          await commandResult.catchError((_) {});

          expect(logger.errorCalls, hasLength(1));
          expect(
            logger.errorCalls.single,
            equalsErrorCall(
              message: '`${d.sandbox}` is not a Serverpod server directory.',
              hint: "Provide the project's server directory and try again.",
            ),
          );
        });

        test('then logs no success messages', () async {
          await commandResult.catchError((_) {});

          expect(logger.successCalls, isEmpty);
        });

        test('then does not write scloud.yaml file', () async {
          await commandResult.catchError((_) {});

          final expected = d.dir(testProjectDir, [d.nothing('scloud.yaml')]);
          await expectLater(expected.validate(), completes);
        });
      });

      group('when executing launch with all settings provided via args '
          'and project id is not valid '
          'and declining confirmation', () {
        late Future commandResult;
        setUp(() async {
          commandResult = cli.run([
            'launch',
            '--project',
            'invalid-project-id_%^&',
            '--project-dir',
            testProjectDir,
            '--no-browser',
          ]);
        });

        test('then throws ErrorExitException', () async {
          expect(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs error message for invalid project id', () async {
          await commandResult.catchError((_) {});

          expect(logger.errorCalls, hasLength(1));
          expect(
            logger.errorCalls.single,
            equalsErrorCall(
              message:
                  'Invalid project ID. '
                  'Must be 6-32 characters long and contain only lowercase letters, numbers, and hyphens.',
            ),
          );
        });

        test('then logs no success messages', () async {
          await commandResult.catchError((_) {});

          expect(logger.successCalls, isEmpty);
        });

        test('then does not write scloud.yaml file', () async {
          await commandResult.catchError((_) {});

          final expected = d.dir(testProjectDir, [d.nothing('scloud.yaml')]);
          await expectLater(expected.validate(), completes);
        });
      });

      group('when executing launch with all settings provided interactively '
          'and declining confirmation', () {
        late Future commandResult;
        setUp(() async {
          logger.answerNextConfirmsWith([
            false, // do not apply setup
          ]);

          commandResult = cli.run(['launch', '--project-dir', testProjectDir]);
        });

        test('then throws ErrorExitException', () async {
          expect(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs confirmation messages', () async {
          await commandResult.catchError((_) {});

          expect(logger.confirmCalls, isNotEmpty);
          expect(
            logger.confirmCalls,
            containsAllInOrder([
              equalsConfirmCall(
                message:
                    'Open the browser and create a new Serverpod Cloud project?',
                defaultValue: true,
              ),
            ]),
          );
        });

        test('then logs no success messages', () async {
          await commandResult.catchError((_) {});

          expect(logger.successCalls, isEmpty);
        });

        test('then logs cancellation info message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.infoCalls.last,
            equalsInfoCall(message: 'Setup cancelled.'),
          );
        });

        test('then does not write scloud.yaml file', () async {
          await commandResult.catchError((_) {});

          final expected = d.dir(testProjectDir, [d.nothing('scloud.yaml')]);
          await expectLater(expected.validate(), completes);
        });
      });

      group('when executing launch with all settings provided interactively '
          'and a project dir is found '
          'and declining confirmation', () {
        late Future commandResult;
        setUp(() async {
          pushCurrentDirectory(d.sandbox);

          logger.answerNextConfirmsWith([
            false, // do not apply setup
          ]);

          commandResult = cli.run(['launch']);
        });

        test('then throws ErrorExitException', () async {
          expect(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs confirmation messages', () async {
          await commandResult.catchError((_) {});

          expect(logger.confirmCalls, isNotEmpty);
          expect(
            logger.confirmCalls,
            containsAllInOrder([
              equalsConfirmCall(
                message:
                    'Open the browser and create a new Serverpod Cloud project?',
                defaultValue: true,
              ),
            ]),
          );
        });

        test('then logs no success messages', () async {
          await commandResult.catchError((_) {});

          expect(logger.successCalls, isEmpty);
        });

        test('then logs cancellation info message', () async {
          await commandResult.catchError((_) {});

          expect(logger.infoCalls, isNotEmpty);
          expect(
            logger.infoCalls.last,
            equalsInfoCall(message: 'Setup cancelled.'),
          );
        });

        test('then does not write scloud.yaml file', () async {
          await commandResult.catchError((_) {});

          final expected = d.dir(testProjectDir, [d.nothing('scloud.yaml')]);
          await expectLater(expected.validate(), completes);
        });
      });

      group('and custom passwords in config/passwords.yaml', () {
        late String passwordsProjectDir;

        setUp(() async {
          await ProjectFactory.serverpodServerDir(
            withDirectoryName: 'passwords_server_dir',
            contents: [
              d.dir('config', [
                d.file('development.yaml', _databaseConfigYaml),
                d.file('passwords.yaml', _passwordsYamlWithCustomSecrets),
              ]),
            ],
          ).create();
          passwordsProjectDir = p.join(d.sandbox, 'passwords_server_dir');

          when(
            () => client.secrets.upsert(
              secrets: any(named: 'secrets'),
              cloudCapsuleId: any(named: 'cloudCapsuleId'),
            ),
          ).thenAnswer((_) async {});
        });

        tearDown(() {
          clearInteractions(client.secrets);
        });

        group('when executing launch for a new project '
            'and confirming all offered passwords', () {
          late Future commandResult;

          setUp(() async {
            logger.answerNextConfirmsWith([true]);
            logger.inlineTerminal = FakeTerminal()
              ..queueInput(FakeTerminal.enter);

            simulateConsoleProjectCreation(logger, projectId: projectId);

            commandResult = cli.run([
              'launch',
              '--project',
              projectId,
              '--project-dir',
              passwordsProjectDir,
              '--no-pre-deploy-scripts',
              '--no-deploy',
              '--no-browser',
            ]);

            await expectLater(commandResult, completes);
          });

          test(
            'then outputs the password selection with custom secrets only',
            () async {
              final output = (logger.inlineTerminal as FakeTerminal).output;
              expect(
                output,
                contains(
                  'Custom passwords were found in config/passwords.yaml.',
                ),
              );
              expect(output, contains('a select all'));
              expect(
                output,
                contains(
                  '[x] apiKey:            prod*****  (from section "production")',
                ),
              );
              expect(
                output,
                contains(
                  '[x] customPassword:    cust*****  (from section "production")',
                ),
              );
              expect(
                output,
                contains(
                  '[x] aSharedPassword:   shar*****  (from section "shared")',
                ),
              );
              expect(
                output,
                contains(
                  '[ ] localOnlyPassword: loca*****  (from section "development")',
                ),
              );
              expect(output, isNot(contains('database')));
              expect(output, isNot(contains('serviceSecret')));
            },
          );

          test('then sets only the initially selected shared and production '
              'passwords in cloud', () async {
            final captured = verify(
              () => client.secrets.upsert(
                secrets: captureAny(named: 'secrets'),
                cloudCapsuleId: projectId,
              ),
            ).captured.cast<Map<String, String>>();

            final upserted = {for (final secrets in captured) ...secrets};
            expect(upserted, {
              'SERVERPOD_PASSWORD_aSharedPassword': 'shared-secret',
              'SERVERPOD_PASSWORD_apiKey': 'prod-api-key',
              'SERVERPOD_PASSWORD_customPassword': 'custom-value',
            });
            expect(
              upserted.keys,
              isNot(contains('SERVERPOD_PASSWORD_localOnlyPassword')),
            );
          });

          test(
            'then does not set ignored platform-managed passwords',
            () async {
              final captured = verify(
                () => client.secrets.upsert(
                  secrets: captureAny(named: 'secrets'),
                  cloudCapsuleId: projectId,
                ),
              ).captured.cast<Map<String, String>>();

              final upsertedKeys = {
                for (final secrets in captured) ...secrets.keys,
              };
              expect(
                upsertedKeys,
                isNot(contains('SERVERPOD_PASSWORD_database')),
              );
              expect(
                upsertedKeys,
                isNot(contains('SERVERPOD_PASSWORD_serviceSecret')),
              );
            },
          );

          test('then logs custom passwords progress message', () async {
            expect(
              logger.progressCalls,
              contains(equalsProgressCall(message: 'Setting custom passwords')),
            );
          });
        });

        group('when executing launch for a new project '
            'and selecting all passwords with the a key', () {
          late Future commandResult;

          setUp(() async {
            logger.answerNextConfirmsWith([true]);
            logger.inlineTerminal = FakeTerminal()
              ..queueInput([...'a'.codeUnits, ...FakeTerminal.enter]);

            simulateConsoleProjectCreation(logger, projectId: projectId);

            commandResult = cli.run([
              'launch',
              '--project',
              projectId,
              '--project-dir',
              passwordsProjectDir,
              '--no-pre-deploy-scripts',
              '--no-deploy',
              '--no-browser',
            ]);

            await expectLater(commandResult, completes);
          });

          test('then sets every offered password in cloud', () async {
            final captured = verify(
              () => client.secrets.upsert(
                secrets: captureAny(named: 'secrets'),
                cloudCapsuleId: projectId,
              ),
            ).captured.cast<Map<String, String>>();

            final upserted = {for (final secrets in captured) ...secrets};
            expect(upserted, {
              'SERVERPOD_PASSWORD_aSharedPassword': 'shared-secret',
              'SERVERPOD_PASSWORD_apiKey': 'prod-api-key',
              'SERVERPOD_PASSWORD_customPassword': 'custom-value',
              'SERVERPOD_PASSWORD_localOnlyPassword': 'local-secret',
            });
          });
        });

        group('when executing launch for a new project '
            'and cancelling password selection', () {
          late Future commandResult;

          setUp(() async {
            logger.answerNextConfirmsWith([true]);
            logger.inlineTerminal = FakeTerminal()
              ..queueInput(FakeTerminal.escape);

            simulateConsoleProjectCreation(logger, projectId: projectId);

            commandResult = cli.run([
              'launch',
              '--project',
              projectId,
              '--project-dir',
              passwordsProjectDir,
              '--no-pre-deploy-scripts',
              '--no-deploy',
              '--no-browser',
            ]);
          });

          test('then throws ErrorExitException', () async {
            await expectLater(
              commandResult,
              throwsA(isA<ErrorExitException>()),
            );
          });

          test('then logs cancellation info message', () async {
            await commandResult.catchError((_) {});

            expect(
              logger.infoCalls.last,
              equalsInfoCall(message: 'Setup cancelled.'),
            );
          });

          test('then does not set any passwords in cloud', () async {
            await commandResult.catchError((_) {});

            verifyNever(
              () => client.secrets.upsert(
                secrets: any(named: 'secrets'),
                cloudCapsuleId: any(named: 'cloudCapsuleId'),
              ),
            );
          });
        });

        group('when launching against a preexisting undeployed project '
            'that already has one custom password set '
            'and confirming the remaining passwords', () {
          late Future commandResult;

          setUp(() async {
            when(
              () => client.projects.listProjectsInfo(
                includeLatestDeployAttemptTime: any(
                  named: 'includeLatestDeployAttemptTime',
                ),
              ),
            ).thenAnswer(
              (_) async => [
                ProjectInfoBuilder()
                    .withProject(ProjectBuilder().withCloudProjectId(projectId))
                    .build(),
              ],
            );
            when(
              () => client.secrets.list(any()),
            ).thenAnswer((_) async => ['SERVERPOD_PASSWORD_apiKey']);
            when(
              () => client.secrets.listManaged(any()),
            ).thenAnswer((_) async => <String>[]);

            logger.inlineTerminal = FakeTerminal()
              ..queueInput(FakeTerminal.enter);

            commandResult = cli.run([
              'launch',
              '--project',
              projectId,
              '--project-dir',
              passwordsProjectDir,
              '--no-pre-deploy-scripts',
              '--no-deploy',
              '--no-browser',
            ]);

            await expectLater(commandResult, completes);
          });

          tearDown(() {
            when(
              () => client.projects.listProjectsInfo(
                includeLatestDeployAttemptTime: any(
                  named: 'includeLatestDeployAttemptTime',
                ),
              ),
            ).thenAnswer((_) async => Future.value([]));
          });

          test(
            'then offers only custom passwords that are not already set',
            () async {
              final output = (logger.inlineTerminal as FakeTerminal).output;
              expect(output, contains('aSharedPassword'));
              expect(output, contains('customPassword'));
              expect(output, isNot(contains('apiKey')));
            },
          );

          test(
            'then sets only the passwords that were not already set',
            () async {
              final captured = verify(
                () => client.secrets.upsert(
                  secrets: captureAny(named: 'secrets'),
                  cloudCapsuleId: projectId,
                ),
              ).captured.cast<Map<String, String>>();

              final upserted = {for (final secrets in captured) ...secrets};
              expect(upserted, {
                'SERVERPOD_PASSWORD_aSharedPassword': 'shared-secret',
                'SERVERPOD_PASSWORD_customPassword': 'custom-value',
              });
            },
          );
        });

        group('when passwords.yaml only contains ignored secrets', () {
          late Future commandResult;

          setUp(() async {
            await ProjectFactory.serverpodServerDir(
              withDirectoryName: 'ignored_passwords_server_dir',
              contents: [
                d.dir('config', [
                  d.file('development.yaml', _databaseConfigYaml),
                  d.file('passwords.yaml', '''
shared:
  database: 'db-password'
production:
  serviceSecret: 'service-secret-value'
development:
  database: 'dev-db-password'
'''),
                ]),
              ],
            ).create();
            final ignoredPasswordsProjectDir = p.join(
              d.sandbox,
              'ignored_passwords_server_dir',
            );

            logger.answerNextConfirmsWith([true]);

            simulateConsoleProjectCreation(logger, projectId: projectId);

            commandResult = cli.run([
              'launch',
              '--project',
              projectId,
              '--project-dir',
              ignoredPasswordsProjectDir,
              '--no-pre-deploy-scripts',
              '--no-deploy',
              '--no-browser',
            ]);

            await expectLater(commandResult, completes);
          });

          test('then does not prompt for password selection', () async {
            final terminal = logger.inlineTerminal;
            if (terminal is FakeTerminal) {
              expect(
                terminal.output,
                isNot(
                  contains(
                    'Custom passwords were found in config/passwords.yaml.',
                  ),
                ),
              );
            }
          });

          test('then does not set any passwords in cloud', () async {
            verifyNever(
              () => client.secrets.upsert(
                secrets: any(named: 'secrets'),
                cloudCapsuleId: any(named: 'cloudCapsuleId'),
              ),
            );
          });
        });

        group(
          'when passwords.yaml contains a stale platform-generated password '
          'and a user-supplied known password on a new project',
          () {
            late Future commandResult;

            setUp(() async {
              await ProjectFactory.serverpodServerDir(
                withDirectoryName: 'known_passwords_server_dir',
                contents: [
                  d.dir('config', [
                    d.file('development.yaml', _databaseConfigYaml),
                    d.file('passwords.yaml', '''
production:
  scloudAuthEmailKey: 'stale-platform-token'
  serverpod_auth_googleClientSecret: 'google-client-secret'
  customPassword: 'custom-value'
'''),
                  ]),
                ],
              ).create();
              final knownPasswordsProjectDir = p.join(
                d.sandbox,
                'known_passwords_server_dir',
              );

              logger.answerNextConfirmsWith([true]);
              logger.inlineTerminal = FakeTerminal()
                ..queueInput(FakeTerminal.enter);

              simulateConsoleProjectCreation(logger, projectId: projectId);

              commandResult = cli.run([
                'launch',
                '--project',
                projectId,
                '--project-dir',
                knownPasswordsProjectDir,
                '--no-pre-deploy-scripts',
                '--no-deploy',
                '--no-browser',
              ]);

              await expectLater(commandResult, completes);
            });

            test(
              'then does not offer the platform-generated password',
              () async {
                final output = (logger.inlineTerminal as FakeTerminal).output;
                expect(output, isNot(contains('scloudAuthEmailKey')));
              },
            );

            test('then sets the user-supplied known password and the custom '
                'password in cloud', () async {
              final captured = verify(
                () => client.secrets.upsert(
                  secrets: captureAny(named: 'secrets'),
                  cloudCapsuleId: projectId,
                ),
              ).captured.cast<Map<String, String>>();

              final upserted = {for (final secrets in captured) ...secrets};
              expect(upserted, {
                'SERVERPOD_PASSWORD_serverpod_auth_googleClientSecret':
                    'google-client-secret',
                'SERVERPOD_PASSWORD_customPassword': 'custom-value',
              });
            });
          },
        );

        group('when passwords.yaml only contains development custom secrets '
            'and confirming with none selected', () {
          late Future commandResult;

          setUp(() async {
            await ProjectFactory.serverpodServerDir(
              withDirectoryName: 'dev_passwords_server_dir',
              contents: [
                d.dir('config', [
                  d.file('development.yaml', _databaseConfigYaml),
                  d.file('passwords.yaml', '''
development:
  localOnlyPassword: 'local-secret'
'''),
                ]),
              ],
            ).create();
            final devPasswordsProjectDir = p.join(
              d.sandbox,
              'dev_passwords_server_dir',
            );

            logger.answerNextConfirmsWith([true]);
            // Development secrets are offered but not initially selected.
            logger.inlineTerminal = FakeTerminal()
              ..queueInput(FakeTerminal.enter);

            simulateConsoleProjectCreation(logger, projectId: projectId);

            commandResult = cli.run([
              'launch',
              '--project',
              projectId,
              '--project-dir',
              devPasswordsProjectDir,
              '--no-pre-deploy-scripts',
              '--no-deploy',
              '--no-browser',
            ]);

            await expectLater(commandResult, completes);
          });

          test(
            'then offers the development password unselected by default',
            () async {
              final output = (logger.inlineTerminal as FakeTerminal).output;
              expect(
                output,
                contains(
                  '[ ] localOnlyPassword: loca*****  '
                  '(from section "development")',
                ),
              );
            },
          );

          test('then does not set any passwords in cloud', () async {
            verifyNever(
              () => client.secrets.upsert(
                secrets: any(named: 'secrets'),
                cloudCapsuleId: any(named: 'cloudCapsuleId'),
              ),
            );
          });
        });
      });

      group('when executing launch with all settings provided interactively '
          'and 2 pre-existing projects are found but not selected '
          'and cancelling selection', () {
        setUpAll(() async {
          when(
            () => client.projects.listProjectsInfo(
              includeLatestDeployAttemptTime: any(
                named: 'includeLatestDeployAttemptTime',
              ),
            ),
          ).thenAnswer(
            (_) async => Future.value([
              ProjectInfoBuilder()
                  .withProject(
                    ProjectBuilder().withCloudProjectId(
                      'pre-existing-project-1',
                    ),
                  )
                  .build(),
              ProjectInfoBuilder()
                  .withProject(
                    ProjectBuilder().withCloudProjectId(
                      'pre-existing-project-2',
                    ),
                  )
                  .build(),
            ]),
          );
        });

        late Future commandResult;

        setUp(() async {
          logger.inlineTerminal = FakeTerminal()
            ..queueInput(FakeTerminal.escape);

          commandResult = cli.run([
            'launch',
            '--project-dir',
            testProjectDir,
            '--no-browser',
          ]);
        });

        test('then throws ErrorExitException', () async {
          expect(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then outputs the selection menu with both projects'
            ' and the create-new option', () async {
          await commandResult.catchError((_) {});

          final output = (logger.inlineTerminal as FakeTerminal).output;
          expect(
            output,
            contains(
              'Select a Serverpod Cloud project to deploy to, '
              'or create a new project:',
            ),
          );
          expect(output, contains('pre-existing-project-1'));
          expect(output, contains('pre-existing-project-2'));
          expect(output, contains('Open the browser and create a new project'));
        });

        test('then logs no success messages', () async {
          await commandResult.catchError((_) {});

          expect(logger.successCalls, isEmpty);
        });

        test('then logs cancellation info message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.infoCalls.last,
            equalsInfoCall(message: 'Setup cancelled.'),
          );
        });

        test('then does not write scloud.yaml file', () async {
          await commandResult.catchError((_) {});

          final expected = d.dir(testProjectDir, [d.nothing('scloud.yaml')]);
          await expectLater(expected.validate(), completes);
        });
      });

      group('when executing launch with all settings provided interactively '
          'and 1 pre-existing project is found but not selected '
          'and cancelling selection', () {
        setUpAll(() async {
          when(
            () => client.projects.listProjectsInfo(
              includeLatestDeployAttemptTime: any(
                named: 'includeLatestDeployAttemptTime',
              ),
            ),
          ).thenAnswer(
            (_) async => Future.value([
              ProjectInfoBuilder()
                  .withProject(
                    ProjectBuilder().withCloudProjectId('pre-existing-project'),
                  )
                  .build(),
            ]),
          );
        });

        late Future commandResult;

        setUp(() async {
          logger.inlineTerminal = FakeTerminal()
            ..queueInput(FakeTerminal.escape);

          commandResult = cli.run(['launch', '--project-dir', testProjectDir]);
        });

        test('then throws ErrorExitException', () async {
          expect(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then outputs the selection menu with the project'
            ' and the create-new option', () async {
          await commandResult.catchError((_) {});

          final output = (logger.inlineTerminal as FakeTerminal).output;
          expect(
            output,
            contains(
              'Select a Serverpod Cloud project to deploy to, '
              'or create a new project:',
            ),
          );
          expect(output, contains('pre-existing-project'));
          expect(output, contains('Open the browser and create a new project'));
        });

        test('then logs no success messages', () async {
          await commandResult.catchError((_) {});

          expect(logger.successCalls, isEmpty);
        });

        test('then logs cancellation info message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.infoCalls.last,
            equalsInfoCall(message: 'Setup cancelled.'),
          );
        });

        test('then does not write scloud.yaml file', () async {
          await commandResult.catchError((_) {});

          final expected = d.dir(testProjectDir, [d.nothing('scloud.yaml')]);
          await expectLater(expected.validate(), completes);
        });
      });
    });

    group('and a Serverpod server directory with invalid pubspec '
        'when executing launch with all settings provided interactively '
        'and declining confirmation', () {
      late String invalidProjectDir;
      late String validProjectDir;
      late Future commandResult;

      setUp(() async {
        await d.dir('invalid_server_dir', [
          d.file('pubspec.yaml', '''
name: my_project_server
environment:
  sdk: ${ProjectFactory.validSdkVersion}
dependencies:
  serverpod: 2.1.0  # too old version
'''),
        ]).create();
        invalidProjectDir = p.join(d.sandbox, 'invalid_server_dir');

        await ProjectFactory.serverpodServerDir(
          withDirectoryName: 'server_dir',
        ).create();
        validProjectDir = p.join(d.sandbox, 'server_dir');

        logger.answerNextConfirmsWith([
          false, // do not apply setup
        ]);

        commandResult = cli.run(['launch', '--project-dir', invalidProjectDir]);
      });

      test('then throws ErrorExitException', () async {
        expect(commandResult, throwsA(isA<ErrorExitException>()));
      });

      test('then logs no input messages', () async {
        await commandResult.catchError((_) {});

        expect(logger.inputCalls, isEmpty);
      });

      test('then logs error message for invalid project directory', () async {
        await commandResult.catchError((_) {});

        expect(logger.errorCalls, hasLength(1));
        expect(
          logger.errorCalls.single.message,
          contains(
            'is a Serverpod server directory, but it is not valid:\n'
            'Unsupported serverpod version constraint: 2.1.0 (must adher to: ${VersionConstants.supportedServerpodConstraint})',
          ),
        );
        expect(
          logger.errorCalls.single.hint,
          equals("Resolve the issues and try again."),
        );
      });

      test('then logs no confirmation message', () async {
        await commandResult.catchError((_) {});

        expect(logger.confirmCalls, isEmpty);
      });

      test('then logs no success messages', () async {
        await commandResult.catchError((_) {});

        expect(logger.successCalls, isEmpty);
      });

      test('then does not write scloud.yaml file', () async {
        await commandResult.catchError((_) {});

        final expected = d.dir(validProjectDir, [d.nothing('scloud.yaml')]);
        await expectLater(expected.validate(), completes);
      });
    });

    group(
      'and a Dart workspace directory structure containing a serverpod directory',
      () {
        late String testProjectDir;

        setUp(() async {
          await d.dir('workspace_dir', [
            d.file('pubspec.yaml', '''
name: workspace_package
environment:
  sdk: ${ProjectFactory.validSdkVersion}
workspace:
  - project_server
  - project_client
'''),
            d.dir('project_server', [
              ProjectFactory.serverpodServerPubspec(
                withResolution: 'workspace',
              ),
            ]),
            d.dir('project_client', [
              d.file('pubspec.yaml', '''
name: my_project_client
environment:
  sdk: ${ProjectFactory.validSdkVersion}
resolution: workspace
'''),
            ]),
          ]).create();
          testProjectDir = p.join(d.sandbox, 'workspace_dir', 'project_server');
        });

        group('when executing launch with all settings provided via args'
            ', disabling initial deploy'
            ' and approving confirmation', () {
          late Future commandResult;
          setUp(() async {
            logger.answerNextConfirmsWith([true]);

            simulateConsoleProjectCreation(logger, projectId: projectId);

            commandResult = cli.run([
              'launch',
              '--project',
              projectId,
              '--project-dir',
              testProjectDir,
              '--no-deploy',
              '--no-browser',
            ]);

            await commandResult;
          });

          test('then writes scloud.yaml file', () async {
            final expected = d.dir('workspace_dir', [
              d.dir('project_server', [
                d.file(
                  'scloud.yaml',
                  contains('''
project:
  projectId: "$projectId"
'''),
                ),
              ]),
            ]);
            await expectLater(expected.validate(p.join(d.sandbox)), completes);
          });

          test(
            'then .scloudignore is created in the workspace root and in the server package',
            () async {
              final expected = d.dir('workspace_dir', [
                d.file(
                  '.scloudignore',
                  contains(
                    'This file specifies which files and directories should be ignored',
                  ),
                ),
                d.dir('project_server', [
                  d.file('.scloudignore', contains('!lib/src/generated/**')),
                ]),
                d.dir('project_client', [d.nothing('.scloudignore')]),
              ]);
              await expectLater(
                expected.validate(p.join(d.sandbox)),
                completes,
              );
            },
          );
        });
      },
    );

    group('and a proj_a server directory with an scloud.yaml '
        'and a proj_b server directory without one', () {
      late String projBDir;
      late String projBServerDir;

      setUp(() async {
        when(
          () => client.projects.listProjectsInfo(
            includeLatestDeployAttemptTime: any(
              named: 'includeLatestDeployAttemptTime',
            ),
          ),
        ).thenAnswer((_) async => []);
        clearInteractions(client.deploy);

        await d.dir('proj_a', [
          ProjectFactory.serverpodServerDir(
            withDirectoryName: 'proj_a_server',
            contents: [
              d.file('scloud.yaml', '''
project:
  projectId: "$projectId"
'''),
            ],
          ),
        ]).create();
        await d.dir('proj_b', [
          ProjectFactory.serverpodServerDir(withDirectoryName: 'proj_b_server'),
        ]).create();
        projBDir = p.join(d.sandbox, 'proj_b');
        projBServerDir = p.join(projBDir, 'proj_b_server');
      });

      group('when executing launch in proj_a', () {
        late Future commandResult;
        setUp(() async {
          pushCurrentDirectory(p.join(d.sandbox, 'proj_a'));

          commandResult = cli.run(['launch']);
        });

        test('then no confirmation prompts are logged', () async {
          await commandResult.catchError((_) {});

          expect(logger.confirmCalls, isEmpty);
        });

        test('then the project is zipped and uploaded', () async {
          await commandResult;

          expect(
            logger.progressCalls.map((call) => call.message),
            containsAllInOrder(['Zipping project', 'Uploading project...']),
          );
          expect(mockFileUploader.uploadedData, isNotEmpty);
        });
      });

      group('when executing launch in proj_b and declining confirmation', () {
        late Future commandResult;
        setUp(() async {
          pushCurrentDirectory(projBDir);
          logger.answerNextConfirmsWith([false]);

          commandResult = cli.run(['launch']);
        });

        test('then throws ErrorExitException', () async {
          await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs the new project confirmation message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.confirmCalls,
            contains(
              equalsConfirmCall(
                message:
                    'Open the browser and create a new Serverpod Cloud project?',
                defaultValue: true,
              ),
            ),
          );
        });

        test('then does not upload any project', () async {
          await commandResult.catchError((_) {});

          expect(mockFileUploader.uploadedData, isEmpty);
        });
      });

      group('when executing launch in the proj_b server directory '
          'and declining confirmation', () {
        late Future commandResult;
        setUp(() async {
          pushCurrentDirectory(projBServerDir);
          logger.answerNextConfirmsWith([false]);

          commandResult = cli.run(['launch']);
        });

        test('then logs the new project confirmation message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.confirmCalls,
            contains(
              equalsConfirmCall(
                message:
                    'Open the browser and create a new Serverpod Cloud project?',
                defaultValue: true,
              ),
            ),
          );
        });

        test('then does not upload any project', () async {
          await commandResult.catchError((_) {});

          expect(mockFileUploader.uploadedData, isEmpty);
        });
      });

      group('when executing launch with --project-dir set to the proj_b '
          'server directory and declining confirmation', () {
        late Future commandResult;
        setUp(() async {
          pushCurrentDirectory(d.sandbox);
          logger.answerNextConfirmsWith([false]);

          commandResult = cli.run(['launch', '--project-dir', projBServerDir]);
        });

        test('then logs the new project confirmation message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.confirmCalls,
            contains(
              equalsConfirmCall(
                message:
                    'Open the browser and create a new Serverpod Cloud project?',
                defaultValue: true,
              ),
            ),
          );
        });

        test('then does not upload any project', () async {
          await commandResult.catchError((_) {});

          expect(mockFileUploader.uploadedData, isEmpty);
        });
      });

      group('when executing launch with --project-dir set to the proj_b '
          'server directory and --project, and declining confirmation', () {
        late Future commandResult;
        setUp(() async {
          pushCurrentDirectory(d.sandbox);
          logger.answerNextConfirmsWith([false]);

          commandResult = cli.run([
            'launch',
            '--project-dir',
            projBServerDir,
            '--project',
            'proj-b-id',
          ]);
        });

        test('then logs the new project confirmation message', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.confirmCalls,
            contains(
              equalsConfirmCall(
                message:
                    'Open the browser and create a new Serverpod Cloud project?',
                defaultValue: true,
              ),
            ),
          );
        });
      });

      group('when executing launch in the directory that contains both', () {
        late Future commandResult;
        setUp(() async {
          pushCurrentDirectory(d.sandbox);

          commandResult = cli.run(['launch']);
        });

        test('then no confirmation prompts are logged', () async {
          await commandResult.catchError((_) {});

          expect(logger.confirmCalls, isEmpty);
        });

        test('then the proj_a project is uploaded', () async {
          await commandResult;

          expect(mockFileUploader.uploadedData, isNotEmpty);
          verify(
            () => client.deploy.createUploadDescription(
              projectId,
              serverpodVersion: any(named: 'serverpodVersion'),
              dartVersion: any(named: 'dartVersion'),
              commitHash: any(named: 'commitHash'),
              commitMessage: any(named: 'commitMessage'),
              branch: any(named: 'branch'),
              resumable: any(named: 'resumable'),
              archiveSize: any(named: 'archiveSize'),
            ),
          ).called(1);
        });
      });

      group('when executing launch in the directory that contains both '
          'with --project set to the scloud.yaml project ID', () {
        late Future commandResult;
        setUp(() async {
          pushCurrentDirectory(d.sandbox);

          commandResult = cli.run(['launch', '--project', projectId]);
        });

        test('then no confirmation prompts are logged', () async {
          await commandResult.catchError((_) {});

          expect(logger.confirmCalls, isEmpty);
        });

        test('then the proj_a project is uploaded', () async {
          await commandResult;

          expect(mockFileUploader.uploadedData, isNotEmpty);
          verify(
            () => client.deploy.createUploadDescription(
              projectId,
              serverpodVersion: any(named: 'serverpodVersion'),
              dartVersion: any(named: 'dartVersion'),
              commitHash: any(named: 'commitHash'),
              commitMessage: any(named: 'commitMessage'),
              branch: any(named: 'branch'),
              resumable: any(named: 'resumable'),
              archiveSize: any(named: 'archiveSize'),
            ),
          ).called(1);
        });
      });

      group('when executing launch in the directory that contains both '
          'with --project set to another project ID', () {
        late Future commandResult;
        setUp(() async {
          pushCurrentDirectory(d.sandbox);
          logger.answerNextConfirmsWith([true]);

          commandResult = cli.run(['launch', '--project', 'proj-b-id']);
        });

        test('then logs no confirmation prompts', () async {
          await commandResult.catchError((_) {});

          expect(logger.confirmCalls, isEmpty);
        });

        test('then throws ErrorExitException', () async {
          await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs that the server directory is ambiguous', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.errorCalls.map((call) => call.message),
            contains(contains('Ambiguous search, multiple candidates found')),
          );
        });

        test(
          'then logs that the project ID differs from the scloud.yaml one',
          () async {
            await commandResult.catchError((_) {});

            expect(
              logger.errorCalls.map((call) => call.message),
              contains(contains('"proj-b-id" differs from the one in')),
            );
          },
        );

        test('then does not upload any project', () async {
          await commandResult.catchError((_) {});

          expect(mockFileUploader.uploadedData, isEmpty);
        });
      });

      group('when executing launch in a directory beside both', () {
        late Future commandResult;
        setUp(() async {
          await d.dir('docs').create();
          pushCurrentDirectory(p.join(d.sandbox, 'docs'));

          commandResult = cli.run(['launch']);
        });

        test('then no confirmation prompts are logged', () async {
          await commandResult.catchError((_) {});

          expect(logger.confirmCalls, isEmpty);
        });

        test('then the proj_a project is uploaded', () async {
          await commandResult;

          expect(mockFileUploader.uploadedData, isNotEmpty);
          verify(
            () => client.deploy.createUploadDescription(
              projectId,
              serverpodVersion: any(named: 'serverpodVersion'),
              dartVersion: any(named: 'dartVersion'),
              commitHash: any(named: 'commitHash'),
              commitMessage: any(named: 'commitMessage'),
              branch: any(named: 'branch'),
              resumable: any(named: 'resumable'),
              archiveSize: any(named: 'archiveSize'),
            ),
          ).called(1);
        });
      });

      group('when executing launch in a directory beside both '
          'with --project set to another project ID', () {
        late Future commandResult;
        setUp(() async {
          await d.dir('docs').create();
          pushCurrentDirectory(p.join(d.sandbox, 'docs'));
          logger.answerNextConfirmsWith([true]);

          commandResult = cli.run(['launch', '--project', 'proj-b-id']);
        });

        test('then logs no confirmation prompts', () async {
          await commandResult.catchError((_) {});

          expect(logger.confirmCalls, isEmpty);
        });

        test('then throws ErrorExitException', () async {
          await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs that the server directory is ambiguous', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.errorCalls.map((call) => call.message),
            contains(contains('Ambiguous search, multiple candidates found')),
          );
        });

        test('then does not upload any project', () async {
          await commandResult.catchError((_) {});

          expect(mockFileUploader.uploadedData, isEmpty);
        });
      });

      group('and proj_b also has an scloud.yaml '
          'when executing launch in the directory that contains both', () {
        late Future commandResult;
        setUp(() async {
          await d
              .file('scloud.yaml', '''
project:
  projectId: "proj-b-id"
''')
              .create(projBServerDir);
          pushCurrentDirectory(d.sandbox);

          commandResult = cli.run(['launch']);
        });

        test('then throws ErrorExitException', () async {
          await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs that the server directory is ambiguous', () async {
          await commandResult.catchError((_) {});

          expect(
            logger.errorCalls.map((call) => call.message),
            contains(contains('Ambiguous search, multiple candidates found')),
          );
        });

        test('then does not upload any project', () async {
          await commandResult.catchError((_) {});

          expect(mockFileUploader.uploadedData, isEmpty);
        });
      });

      group('and a proj_c directory with an scloud.yaml '
          'and no Serverpod server', () {
        setUp(() async {
          await d.dir('proj_c', [
            d.file('scloud.yaml', '''
project:
  projectId: "$projectId"
'''),
          ]).create();
        });

        group('when executing launch in proj_c', () {
          late Future commandResult;
          setUp(() async {
            pushCurrentDirectory(p.join(d.sandbox, 'proj_c'));

            commandResult = cli.run(['launch']);
          });

          test('then throws ErrorExitException', () async {
            await expectLater(
              commandResult,
              throwsA(isA<ErrorExitException>()),
            );
          });

          test(
            'then logs that proj_c is not a Serverpod server directory',
            () async {
              await commandResult.catchError((_) {});

              expect(
                logger.errorCalls.map((call) => call.message),
                contains(
                  allOf(
                    contains('proj_c'),
                    contains('is not a Serverpod server directory'),
                  ),
                ),
              );
            },
          );

          test('then does not upload any project', () async {
            await commandResult.catchError((_) {});

            expect(mockFileUploader.uploadedData, isEmpty);
          });
        });
      });
    });

    group('and two server directories without an scloud.yaml '
        'when executing launch in the directory that contains both', () {
      late Future commandResult;
      setUp(() async {
        await ProjectFactory.serverpodServerDir(
          withDirectoryName: 'server_a',
        ).create();
        await ProjectFactory.serverpodServerDir(
          withDirectoryName: 'server_b',
        ).create();
        pushCurrentDirectory(d.sandbox);

        commandResult = cli.run(['launch']);
      });

      test('then throws ErrorExitException', () async {
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
      });

      test('then logs that the server directory is ambiguous', () async {
        await commandResult.catchError((_) {});

        expect(
          logger.errorCalls.map((call) => call.message),
          contains(contains('Ambiguous search, multiple candidates found')),
        );
      });

      test('then does not upload any project', () async {
        await commandResult.catchError((_) {});

        expect(mockFileUploader.uploadedData, isEmpty);
      });
    });
  });
}
