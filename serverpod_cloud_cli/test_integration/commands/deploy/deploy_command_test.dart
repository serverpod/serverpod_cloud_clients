@Tags(['concurrency_one']) // due to current directory manipulation
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:config/config.dart' show UsageException;
import 'package:dio/dio.dart';
import 'package:ground_control_client/ground_control_client.dart';
import 'package:ground_control_client/ground_control_client_test_tools.dart';
import 'package:ground_control_client_mock/ground_control_client_mock.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command_runner.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/deploy/deploy_command.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cloud_cli_service_provider.dart';
import 'package:serverpod_cloud_cli/constants.dart' show VersionConstants;
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';
import 'package:serverpod_cloud_shared/serverpod_cloud_shared.dart';
import 'package:test/test.dart';
import 'package:test_descriptor/test_descriptor.dart' as d;
import 'package:yaml_codec/yaml_codec.dart';

import '../../../test_utils/bucket_upload_description.dart';
import '../../../test_utils/command_logger_matchers.dart';
import '../../../test_utils/git_repo.dart';
import '../../../test_utils/project_factory.dart';
import '../../../test_utils/push_current_dir.dart';
import '../../../test_utils/test_command_logger.dart';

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
  var readComputeMaxInstancesForTest = 1;
  ComputeInfo buildReadComputeAnswer() => ComputeInfoBuilder()
      .withMaxInstances(readComputeMaxInstancesForTest)
      .build();

  setUpAll(() {
    registerFallbackValue(Uuid().v4obj());
  });

  setUp(() {
    mockFileUploader.init();
    logger.clear();
    readComputeMaxInstancesForTest = 1;
    reset(client.compute);
    when(
      () => client.compute.readCompute(
        cloudCapsuleId: any(named: 'cloudCapsuleId'),
      ),
    ).thenAnswer((_) async => buildReadComputeAnswer());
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
  });

  test('Given deploy command when instantiated then requires login', () {
    expect(CloudDeployCommand(logger: logger).requireLogin, isTrue);
  });

  group(
    'Given rejected auth key and current directory is serverpod server directory',
    () {
      setUp(() async {
        await ProjectFactory.serverpodServerDir(
          contents: [
            d.file('scloud.yaml', '''
project:
  projectId: "123"
'''),
          ],
        ).create();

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
        ).thenThrow(ServerpodClientUnauthorized());
      });

      tearDown(() async {});

      group('when executing deploy', () {
        late Future commandResult;
        setUp(() async {
          commandResult = cli.run([
            'deploy',
            '--project',
            '123',
            '--project-dir',
            p.join(d.sandbox, ProjectFactory.defaultDirectoryName),
          ]);
        });

        test('then throws exception', () async {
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
    },
  );

  group('Given authenticated', () {
    group('and redeployCapsule succeeds', () {
      setUp(() {
        reset(client.capsules);
        reset(client.deploy);
        when(
          () => client.capsules.redeployCapsule(
            cloudCapsuleId: any(named: 'cloudCapsuleId'),
          ),
        ).thenAnswer(
          (final _) async =>
              UuidValue.raw('00000000-0000-4000-8000-000000000000'),
        );
      });

      group('when running deploy with --redeploy', () {
        late Future cliCommandFuture;
        setUp(() {
          cliCommandFuture = cli.run([
            'deploy',
            '--redeploy',
            '--project',
            '123',
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test('then redeployCapsule is called for the project.', () async {
          await cliCommandFuture;
          verify(
            () => client.capsules.redeployCapsule(cloudCapsuleId: '123'),
          ).called(1);
        });

        test('then the project is not zipped or uploaded.', () async {
          await cliCommandFuture;
          expect(
            logger.progressCalls.map((final call) => call.message),
            isNot(contains('Zipping project')),
          );
          verifyNever(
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
          );
        });

        test('then restart success message is logged.', () async {
          await cliCommandFuture;
          expect(
            logger.successCalls,
            contains(
              equalsSuccessCall(
                message: 'Restart started.',
                followUp:
                    'Your changes take effect once the deployment finishes.',
                newParagraph: true,
              ),
            ),
          );
        });

        test('then a "status" command hint is logged.', () async {
          await cliCommandFuture;
          expect(logger.terminalCommandCalls, hasLength(1));
          expect(
            logger.terminalCommandCalls.single.command,
            equals('scloud status'),
          );
        });
      });

      group('when running deploy with --redeploy and --wet-run', () {
        late Future cliCommandFuture;
        setUp(() {
          cliCommandFuture = cli.run([
            'deploy',
            '--redeploy',
            '--wet-run',
            '--project',
            '123',
          ]);
        });

        test('then redeployCapsule is not called.', () async {
          await cliCommandFuture.catchError((final _) {});
          verifyNever(
            () => client.capsules.redeployCapsule(
              cloudCapsuleId: any(named: 'cloudCapsuleId'),
            ),
          );
        });

        test('then UsageException naming --restart is thrown.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(
              isA<UsageException>().having(
                (final e) => e.message,
                'message',
                contains('--restart option cannot be combined'),
              ),
            ),
          );
        });
      });

      group('when running deploy with --restart', () {
        late Future cliCommandFuture;
        setUp(() {
          cliCommandFuture = cli.run([
            'deploy',
            '--restart',
            '--project',
            '123',
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test('then redeployCapsule is called for the project.', () async {
          await cliCommandFuture;
          verify(
            () => client.capsules.redeployCapsule(cloudCapsuleId: '123'),
          ).called(1);
        });

        test('then the project is not zipped or uploaded.', () async {
          await cliCommandFuture;
          verifyNever(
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
          );
        });

        test('then restart success message is logged.', () async {
          await cliCommandFuture;
          expect(
            logger.successCalls,
            contains(
              equalsSuccessCall(
                message: 'Restart started.',
                followUp:
                    'Your changes take effect once the deployment finishes.',
                newParagraph: true,
              ),
            ),
          );
        });

        test('then a "status" command hint is logged.', () async {
          await cliCommandFuture;
          expect(
            logger.terminalCommandCalls.single.command,
            equals('scloud status'),
          );
        });
      });

      group('when running deploy with --restart and --wet-run', () {
        late Future cliCommandFuture;
        setUp(() {
          cliCommandFuture = cli.run([
            'deploy',
            '--restart',
            '--wet-run',
            '--project',
            '123',
          ]);
        });

        test('then UsageException naming --restart is thrown.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(
              isA<UsageException>().having(
                (final e) => e.message,
                'message',
                contains('--restart option cannot be combined'),
              ),
            ),
          );
        });

        test('then redeployCapsule is not called.', () async {
          await cliCommandFuture.catchError((final _) {});
          verifyNever(
            () => client.capsules.redeployCapsule(
              cloudCapsuleId: any(named: 'cloudCapsuleId'),
            ),
          );
        });
      });
    });

    group('and redeployCapsule throws NoPriorDeploymentException '
        'when running deploy with --restart', () {
      late Future cliCommandFuture;
      setUp(() {
        reset(client.capsules);
        when(
          () => client.capsules.redeployCapsule(
            cloudCapsuleId: any(named: 'cloudCapsuleId'),
          ),
        ).thenThrow(NoPriorDeploymentException(capsuleId: '123'));

        cliCommandFuture = cli.run(['deploy', '--restart', '--project', '123']);
      });

      test('then ErrorExitException is thrown.', () async {
        await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
      });

      test('then not-deployed error is logged.', () async {
        await cliCommandFuture.catchError((final _) {});
        expect(
          logger.errorCalls.first,
          equalsErrorCall(
            message: "This project hasn't been deployed yet.",
            hint: 'Deploy it first with: scloud deploy',
          ),
        );
      });
    });

    group('and redeployCapsule throws NotFoundException '
        'when running deploy with --restart', () {
      late Future cliCommandFuture;
      setUp(() {
        reset(client.capsules);
        when(
          () => client.capsules.redeployCapsule(
            cloudCapsuleId: any(named: 'cloudCapsuleId'),
          ),
        ).thenThrow(NotFoundException(message: 'Capsule not found: 123'));

        cliCommandFuture = cli.run(['deploy', '--restart', '--project', '123']);
      });

      test('then ErrorExitException is thrown.', () async {
        await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
      });

      test('then not-found error is logged.', () async {
        await cliCommandFuture.catchError((final _) {});
        expect(
          logger.errorCalls.first,
          equalsErrorCall(message: 'Capsule not found: 123'),
        );
      });
    });

    group('and redeployCapsule throws NoPriorDeploymentException', () {
      late Future cliCommandFuture;
      setUp(() {
        reset(client.capsules);
        when(
          () => client.capsules.redeployCapsule(
            cloudCapsuleId: any(named: 'cloudCapsuleId'),
          ),
        ).thenThrow(NoPriorDeploymentException(capsuleId: '123'));

        cliCommandFuture = cli.run([
          'deploy',
          '--redeploy',
          '--project',
          '123',
        ]);
      });

      test('when running deploy with --redeploy '
          'then ErrorExitException is thrown.', () async {
        await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
      });

      test('when running deploy with --redeploy '
          'then not-deployed error is logged.', () async {
        await cliCommandFuture.catchError((final _) {});
        expect(
          logger.errorCalls.first,
          equalsErrorCall(
            message: "This project hasn't been deployed yet.",
            hint: 'Deploy it first with: scloud deploy',
          ),
        );
      });
    });

    group('and redeployCapsule throws NotFoundException', () {
      late Future cliCommandFuture;
      setUp(() {
        reset(client.capsules);
        when(
          () => client.capsules.redeployCapsule(
            cloudCapsuleId: any(named: 'cloudCapsuleId'),
          ),
        ).thenThrow(NotFoundException(message: 'Capsule not found: 123'));

        cliCommandFuture = cli.run([
          'deploy',
          '--redeploy',
          '--project',
          '123',
        ]);
      });

      test('when running deploy with --redeploy '
          'then ErrorExitException is thrown.', () async {
        await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
      });

      test('when running deploy with --redeploy '
          'then not-found error is logged.', () async {
        await cliCommandFuture.catchError((final _) {});
        expect(
          logger.errorCalls.first,
          equalsErrorCall(message: 'Capsule not found: 123'),
        );
      });
    });

    group(
      'and invalid concurrency option value when running deploy command',
      () {
        test('then UsageException is thrown.', () async {
          await expectLater(
            cli.run(['deploy', '--concurrency', 'invalid', '--project', '123']),
            throwsA(
              isA<UsageException>().having(
                (e) => e.message,
                'message',
                contains('Invalid value for option "--concurrency" <integer>'),
              ),
            ),
          );
        });
      },
    );

    group(
      'and legacy Serverpod constraint with multi-instance compute when deploying',
      () {
        late String testProjectDir;

        setUp(() async {
          await d.dir(ProjectFactory.defaultDirectoryName, [
            d.file('pubspec.yaml', '''
name: ${ProjectFactory.defaultPackageName}
environment:
  sdk: ${ProjectFactory.validSdkVersion}
dependencies:
  serverpod: ">=3.2.0 <3.3.0"
'''),
            d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
          ]).create();
          testProjectDir = p.join(
            d.sandbox,
            ProjectFactory.defaultDirectoryName,
          );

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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);

          when(
            () => client.status.getDeployAttemptId(
              cloudCapsuleId: any(named: 'cloudCapsuleId'),
              attemptNumber: any(named: 'attemptNumber'),
            ),
          ).thenAnswer(
            (_) async => UuidValue.raw('00000000-0000-4000-8000-000000000000'),
          );
          when(
            () => client.status.tailDeployAttemptStatus(
              cloudCapsuleId: any(named: 'cloudCapsuleId'),
              attemptId: any(named: 'attemptId'),
            ),
          ).thenAnswer(
            (_) => Stream.value(DeployAttemptStageBuilder().build()),
          );

          readComputeMaxInstancesForTest = 2;
        });

        test('then logs multi-instance scaling warning', () async {
          await cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);

          expect(logger.warningCalls, isNotEmpty);
          expect(
            logger.warningCalls.first.message,
            contains(VersionConstants.serverpodMultiPodletSafeMinVersion),
          );
        });
      },
    );

    group(
      'and Serverpod ^3.3.0 with multi-instance compute when deploying',
      () {
        late String testProjectDir;

        setUp(() async {
          await d.dir(ProjectFactory.defaultDirectoryName, [
            d.file('pubspec.yaml', '''
name: ${ProjectFactory.defaultPackageName}
environment:
  sdk: ${ProjectFactory.validSdkVersion}
dependencies:
  serverpod: "^3.3.0"
'''),
            d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
          ]).create();
          testProjectDir = p.join(
            d.sandbox,
            ProjectFactory.defaultDirectoryName,
          );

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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
          readComputeMaxInstancesForTest = 2;
        });

        test('then logs no warning', () async {
          await cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
          expect(logger.warningCalls, isEmpty);
        });
      },
    );

    group('and invalid output option value when running deploy command', () {
      late Future cliCommandFuture;
      setUp(() async {
        await ProjectFactory.serverpodServerDir().create();
        final testProjectDir = p.join(
          d.sandbox,
          ProjectFactory.defaultDirectoryName,
        );

        cliCommandFuture = cli.run([
          'deploy',
          '--output',
          'deployment.txt',
          '--project',
          '123',
          '--project-dir',
          testProjectDir,
        ]);
      });

      test('then UsageException is thrown.', () async {
        await expectLater(
          cliCommandFuture,
          throwsA(
            isA<UsageException>().having(
              (e) => e.message,
              'message',
              endsWith('The path must end with .zip.'),
            ),
          ),
        );
      });
    });

    group(
      'and current directory is not Serverpod server directory when running deploy command',
      () {
        late String testProjectDir;
        late Future cliCommandFuture;

        setUp(() async {
          await d.dir('project', [
            d.file('pubspec.yaml', '''
name: my_project
environment:
  sdk: '>=3.1.0 <4.0.0'
'''),
          ]).create();
          testProjectDir = p.join(d.sandbox, 'project');

          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            '123',
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then ExitErrorException is thrown.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(isA<ErrorExitException>()),
          );
        });

        test('then error message is logged', () async {
          await cliCommandFuture.catchError((_) {});
          expect(logger.errorCalls, isNotEmpty);
          expect(
            logger.errorCalls.first,
            equalsErrorCall(
              message: '`$testProjectDir` is not a Serverpod server directory.',
              hint: "Provide the project's server directory and try again.",
            ),
          );
        });
      },
    );

    group('and a proj_a server directory with an scloud.yaml '
        'and a proj_b server directory without one '
        'when running deploy command in the directory that contains both '
        'with another project ID', () {
      late Future cliCommandFuture;

      setUp(() async {
        await d.dir('proj_a', [
          ProjectFactory.serverpodServerDir(
            withDirectoryName: 'proj_a_server',
            contents: [
              d.file('scloud.yaml', '''
project:
  projectId: "proj-a-id"
'''),
            ],
          ),
        ]).create();
        await d.dir('proj_b', [
          ProjectFactory.serverpodServerDir(withDirectoryName: 'proj_b_server'),
        ]).create();
        pushCurrentDirectory(d.sandbox);

        cliCommandFuture = cli.run([
          'deploy',
          '--project',
          'proj-b-id',
          '--skip-dart-pub-get',
        ]);
      });

      test('then ExitErrorException is thrown.', () async {
        await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
      });

      test('then logs that the server directory is ambiguous', () async {
        await cliCommandFuture.catchError((_) {});

        expect(
          logger.errorCalls.map((call) => call.message),
          contains(contains('Ambiguous search, multiple candidates found')),
        );
      });

      test('then does not upload any project', () async {
        await cliCommandFuture.catchError((_) {});

        expect(mockFileUploader.uploadedData, isEmpty);
      });
    });

    group('and current directory is a Serverpod server directory '
        'with outdated sdk dependency '
        'when running deploy command', () {
      late String testProjectDir;
      late Future cliCommandFuture;

      setUp(() async {
        when(() => client.platform.getDartSdkVersionPolicy()).thenAnswer(
          (_) async => DartSdkVersionPolicyBuilder()
              .withSupportedVersions(['3.8', '3.9', '3.10'])
              .withMinVersionInclusive('3.8.0')
              .withMaxVersionExclusive('3.11.0')
              .build(),
        );

        await d.dir('project', [
          d.file('pubspec.yaml', '''
name: my_project
environment:
  sdk: ">=3.1.0 <3.8.0"
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
'''),
        ]).create();
        testProjectDir = p.join(d.sandbox, 'project');

        cliCommandFuture = cli.run([
          'deploy',
          '--project',
          '123',
          '--project-dir',
          testProjectDir,
          '--skip-dart-pub-get',
        ]);
      });

      test('then ExitErrorException is thrown.', () async {
        await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
      });

      test('then error message is logged', () async {
        await cliCommandFuture.catchError((_) {});
        expect(logger.errorCalls, isNotEmpty);
        expect(
          logger.errorCalls.first.message,
          allOf(
            contains(
              'No Dart SDK version supported by Serverpod Cloud satisfies',
            ),
            contains('pubspec.yaml'),
          ),
        );
      });
    });

    group('and current directory is a Serverpod server directory '
        'with compatible pubspec sdk but outdated lockfile sdk '
        'when running deploy command', () {
      late String testProjectDir;
      late Future cliCommandFuture;

      setUp(() async {
        when(() => client.platform.getDartSdkVersionPolicy()).thenAnswer(
          (_) async => DartSdkVersionPolicyBuilder()
              .withSupportedVersions(['3.8', '3.9', '3.10'])
              .withMinVersionInclusive('3.8.0')
              .withMaxVersionExclusive('3.11.0')
              .build(),
        );

        await d.dir('project', [
          d.file('pubspec.yaml', '''
name: my_project
environment:
  sdk: ${ProjectFactory.highValidSdkVersion}
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
'''),
          d.file('pubspec.lock', '''
sdks:
  dart: ">=3.12.0 <4.0.0"
'''),
        ]).create();
        testProjectDir = p.join(d.sandbox, 'project');

        cliCommandFuture = cli.run([
          'deploy',
          '--project',
          '123',
          '--project-dir',
          testProjectDir,
          '--skip-dart-pub-get',
        ]);
      });

      test('then ExitErrorException is thrown.', () async {
        await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
      });

      test('then error message is logged', () async {
        await cliCommandFuture.catchError((_) {});
        expect(logger.errorCalls, isNotEmpty);
        expect(
          logger.errorCalls.first.message,
          allOf(
            contains(
              'No Dart SDK version supported by Serverpod Cloud satisfies',
            ),
            contains('pubspec.lock'),
          ),
        );
      });
    });

    group(
      'and a workspace with compatible pubspec sdk but outdated root lockfile sdk '
      'when running deploy command',
      () {
        late String testProjectDir;
        late Future cliCommandFuture;

        setUp(() async {
          when(() => client.platform.getDartSdkVersionPolicy()).thenAnswer(
            (_) async => DartSdkVersionPolicyBuilder()
                .withSupportedVersions(['3.8', '3.9', '3.10'])
                .withMinVersionInclusive('3.8.0')
                .withMaxVersionExclusive('3.11.0')
                .build(),
          );

          await d.dir('monorepo', [
            d.file('pubspec.yaml', '''
name: monorepo
environment:
  sdk: ${ProjectFactory.validSdkVersion}
workspace:
  - project/project_server
'''),
            d.file('pubspec.lock', '''
sdks:
  dart: ">=3.12.0 <4.0.0"
'''),
            d.dir('project', [
              d.dir('project_server', [
                d.file('pubspec.yaml', '''
name: project_server
environment:
  sdk: ${ProjectFactory.validSdkVersion}
resolution: workspace
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
'''),
              ]),
            ]),
          ]).create();
          testProjectDir = p.join(
            d.sandbox,
            'monorepo',
            'project',
            'project_server',
          );

          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            '123',
            '--project-dir',
            testProjectDir,
            '--skip-dart-pub-get',
          ]);
        });

        test('then ExitErrorException is thrown.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(isA<ErrorExitException>()),
          );
        });

        test('then error message is logged', () async {
          await cliCommandFuture.catchError((_) {});
          expect(logger.errorCalls, isNotEmpty);
          expect(
            logger.errorCalls.first.message,
            allOf(
              contains(
                'No Dart SDK version supported by Serverpod Cloud satisfies',
              ),
              contains('pubspec.lock'),
            ),
          );
        });
      },
    );

    group('and the fetched policy has a higher minimum '
        'than the project sdk constraint '
        'when running deploy command', () {
      late String testProjectDir;
      late Future cliCommandFuture;

      setUp(() async {
        when(() => client.platform.getDartSdkVersionPolicy()).thenAnswer(
          (_) async => DartSdkVersionPolicyBuilder()
              .withSupportedVersions(['3.9', '3.10', '3.11', '3.12'])
              .withMinVersionInclusive('3.9.0')
              .withMaxVersionExclusive('3.13.0')
              .build(),
        );

        await d.dir('project', [
          d.file('pubspec.yaml', '''
name: my_project
environment:
  sdk: '>=3.8.0 <3.9.0'
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
'''),
        ]).create();
        testProjectDir = p.join(d.sandbox, 'project');

        cliCommandFuture = cli.run([
          'deploy',
          '--project',
          '123',
          '--project-dir',
          testProjectDir,
          '--skip-dart-pub-get',
        ]);
      });

      test('then ExitErrorException is thrown.', () async {
        await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
      });

      test('then the supported versions are in the error message', () async {
        await cliCommandFuture.catchError((_) {});
        expect(logger.errorCalls, isNotEmpty);
        expect(
          logger.errorCalls.first.message,
          contains('Available Dart SDK versions: 3.9, 3.10, 3.11, 3.12.'),
        );
      });
    });

    group('and no supported version satisfies both the pubspec sdk constraint '
        'and the lockfile sdk constraint '
        'when running deploy command', () {
      late String testProjectDir;
      late Future cliCommandFuture;

      setUp(() async {
        await d.dir('project', [
          d.file('pubspec.yaml', '''
name: my_project
environment:
  sdk: ">=3.12.0 <4.0.0"
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
'''),
          d.file('pubspec.lock', '''
sdks:
  dart: ">=3.9.0 <3.11.0"
'''),
        ]).create();
        testProjectDir = p.join(d.sandbox, 'project');

        cliCommandFuture = cli.run([
          'deploy',
          '--project',
          '123',
          '--project-dir',
          testProjectDir,
          '--skip-dart-pub-get',
        ]);
      });

      test('then ExitErrorException is thrown.', () async {
        await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
      });

      test('then the error names both constraint sources', () async {
        await cliCommandFuture.catchError((_) {});
        expect(logger.errorCalls, isNotEmpty);
        expect(
          logger.errorCalls.first.message,
          allOf(contains('pubspec.yaml'), contains('pubspec.lock')),
        );
      });
    });

    group('and the Dart SDK version policy cannot be fetched '
        'when running deploy command with --wet-run', () {
      late Future cliCommandFuture;

      setUp(() async {
        when(
          () => client.platform.getDartSdkVersionPolicy(),
        ).thenThrow(ServerpodClientNetworkException('connection failed'));

        await ProjectFactory.serverpodServerDir().create();
        final testProjectDir = p.join(
          d.sandbox,
          ProjectFactory.defaultDirectoryName,
        );

        cliCommandFuture = cli.run([
          'deploy',
          '--wet-run',
          '--project',
          '123',
          '--project-dir',
          testProjectDir,
          '--skip-dart-pub-get',
        ]);
      });

      test('then ExitErrorException is thrown.', () async {
        await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
      });

      test(
        'then the error states that the fault is not the project.',
        () async {
          await cliCommandFuture.catchError((_) {});
          expect(logger.errorCalls, isNotEmpty);
          expect(
            logger.errorCalls.first.hint,
            contains('not with your project'),
          );
        },
      );
    });

    group('and current directory is a Serverpod server directory', () {
      late String testProjectDir;

      setUp(() async {
        await ProjectFactory.serverpodServerDir(
          contents: [
            d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
          ],
        ).create();
        testProjectDir = p.join(d.sandbox, ProjectFactory.defaultDirectoryName);
      });

      group('and 403 response for creating file upload request', () {
        setUp(() async {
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
          ).thenThrow(ServerpodClientForbidden());
        });

        group('when deploying through CLI', () {
          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--concurrency',
              '1',
              '--project',
              '123',
              '--project-dir',
              testProjectDir,
            ]);
          });

          test('then ExitErrorException is thrown.', () async {
            await expectLater(
              cliCommandFuture,
              throwsA(isA<ErrorExitException>()),
            );
          });

          test(
            'then failed to fetch upload description error message is logged.',
            () async {
              await cliCommandFuture.catchError((_) {});
              expect(logger.errorCalls, isNotEmpty);
              expect(
                logger.errorCalls.first.message,
                startsWith('Failed to fetch upload description'),
              );
            },
          );
        });
      });

      group(
        'and valid upload description response and the project directory contains directory symlink',
        () {
          setUp(() async {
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
            ).thenAnswer(
              (_) async => BucketUploadDescription.uploadDescription,
            );

            const symlinkedDirectoryName = 'symlinked_directory';
            DirectoryFactory(
              withSubDirectories: [
                DirectoryFactory(
                  withDirectoryName: symlinkedDirectoryName,
                  withFiles: [
                    FileFactory(withName: 'file1.txt', withContents: 'file1'),
                  ],
                ),
              ],
              withSymLinks: [
                SymLinkFactory(
                  withName: 'symlinked_directory_link',
                  withTarget: symlinkedDirectoryName,
                ),
              ],
            ).construct(testProjectDir);
          });

          group('when deploying through CLI', () {
            late Future cliCommandFuture;
            setUp(() async {
              cliCommandFuture = cli.run([
                'deploy',
                '--concurrency',
                '1',
                '--project',
                BucketUploadDescription.projectId,
                '--project-dir',
                testProjectDir,
              ]);
            });

            test('then ExitErrorException is thrown.', () async {
              await expectLater(
                cliCommandFuture,
                throwsA(isA<ErrorExitException>()),
              );
            });

            test(
              'then directory symlinks are unsupported message is logged.',
              () async {
                await cliCommandFuture.catchError((_) {});
                expect(logger.errorCalls, isNotEmpty);
                expect(
                  logger.errorCalls.first.message,
                  startsWith(
                    'Serverpod Cloud does not support directory symlinks:',
                  ),
                );
              },
            );
          });
        },
        onPlatform: {'windows': Skip('Symlinks are not supported on Windows')},
      );

      group(
        'Given valid upload description response but project contains unresolved symlink',
        () {
          setUp(() async {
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
            ).thenAnswer(
              (_) async => BucketUploadDescription.uploadDescription,
            );

            DirectoryFactory(
              withSymLinks: [
                SymLinkFactory(
                  withName: 'non-resolving-symlink',
                  withTarget: 'non-existing-file',
                ),
              ],
            ).construct(testProjectDir);
          });

          group('when deploying through CLI', () {
            late Future cliCommandFuture;
            setUp(() async {
              cliCommandFuture = cli.run([
                'deploy',
                '--concurrency',
                '1',
                '--project',
                BucketUploadDescription.projectId,
                '--project-dir',
                testProjectDir,
              ]);
            });

            test('then ExitErrorException is thrown.', () async {
              await expectLater(
                cliCommandFuture,
                throwsA(isA<ErrorExitException>()),
              );
            });

            test('then non-resolving symlinks message is logged.', () async {
              await cliCommandFuture.catchError((_) {});
              expect(logger.errorCalls, isNotEmpty);
              expect(
                logger.errorCalls.first.message,
                startsWith(
                  'Serverpod Cloud does not support non-resolving symlinks:',
                ),
              );
            });
          });
        },
        onPlatform: {'windows': Skip('Symlinks are not supported on Windows')},
      );

      group('and a resumable upload description response', () {
        setUp(() async {
          reset(client.status);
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
          ).thenAnswer(
            (_) async => BucketUploadDescription.resumableUploadDescription,
          );
          when(
            () => client.status.tailDeployAttemptStatus(
              cloudCapsuleId: any(named: 'cloudCapsuleId'),
              attemptId: any(named: 'attemptId'),
            ),
          ).thenAnswer(
            (_) => Stream.value(DeployAttemptStageBuilder().build()),
          );
        });

        group('when deploying through CLI and awaiting the status', () {
          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
            ]);
          });

          test('then the attempt id is read from the description '
              'and the status is tailed.', () async {
            await expectLater(cliCommandFuture, completes);

            verify(
              () => client.status.tailDeployAttemptStatus(
                cloudCapsuleId: BucketUploadDescription.projectId,
                attemptId: UuidValue.fromString(
                  BucketUploadDescription.projectUuid,
                ),
              ),
            ).called(1);
            expect(logger.errorCalls, isEmpty);
          });
        });
      });

      group('and the server rejects the archive size', () {
        setUp(() async {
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
          ).thenThrow(
            UploadTooLargeException(
              message:
                  'The project archive is 600 MB, which exceeds the '
                  'upload limit of 537 MB.',
              sizeBytes: 600000000,
              maxSizeBytes: 536870912,
            ),
          );
        });

        group('when deploying through CLI', () {
          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
            ]);
          });

          test('then the server message is shown with an ignore hint '
              'and nothing is uploaded.', () async {
            await cliCommandFuture.catchError((_) {});
            expect(logger.errorCalls, isNotEmpty);
            expect(
              logger.errorCalls.first.message,
              contains('exceeds the upload limit of 537 MB'),
            );
            expect(logger.errorCalls.first.hint, contains('.scloudignore'));
            expect(mockFileUploader.uploadedData, isEmpty);
          });
        });
      });

      group('and the upload times out', () {
        setUp(() async {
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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);

          mockFileUploader.init(
            uploadError: DioException.sendTimeout(
              timeout: const Duration(seconds: 1),
              requestOptions: RequestOptions(),
            ),
          );
        });

        group('when deploying through CLI', () {
          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
            ]);
          });

          test('then ExitErrorException is thrown.', () async {
            await expectLater(
              cliCommandFuture,
              throwsA(isA<ErrorExitException>()),
            );
          });

          test('then the error names the send timeout '
              'and hints at the timeout option.', () async {
            await cliCommandFuture.catchError((_) {});
            expect(logger.errorCalls, isNotEmpty);
            expect(logger.errorCalls.first.message, startsWith('Send Timeout'));
            expect(logger.errorCalls.first.hint, contains('--timeout'));
          });
        });
      });

      group('and the upload throws an unexpected exception', () {
        setUp(() async {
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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);

          mockFileUploader.init(uploadError: Exception('boom'));
        });

        group('when deploying through CLI', () {
          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
            ]);
          });

          test('then the failed to upload error message is logged.', () async {
            await cliCommandFuture.catchError((_) {});
            expect(logger.errorCalls, isNotEmpty);
            expect(
              logger.errorCalls.first.message,
              startsWith('Failed to upload project'),
            );
          });
        });
      });

      group('and upload description response but with invalid url', () {
        const projectId = 'my-project-id';
        const projectUuid = '586a138e-66f3-4dcb-b2e6-bb2d38ab4a4a';
        const bucketName = 'bucket';

        /// This url is missing the `bucketName` subdomain.
        final Map<String, dynamic> descriptionContent = {
          'url':
              "http://localhost:8000/$projectId%2F$projectUuid.zip?X-Goog-Algorithm=GOOG4-RSA-SHA256&X-Goog-Credential=test-service-bucket%40hosting-example-414217.iam.gserviceaccount.com%2F20240909%2Fauto%2Fstorage%2Fgoog4_request&X-Goog-Date=20240909T094501Z&X-Goog-Expires=600&X-Goog-SignedHeaders=accept%3Bcontent-type%3Bhost%3Bx-goog-meta-tenant-project-id&x-goog-signature=2a3432d7e650cd7f32e4b6ddb01051390ae40084fb45f7af25cfaa891f33425d7bf64939b78b9e339b28bcf5238dfb58c67fd8e1eb8957c2df22b1b91d1f01a3ecd1ad4217a570a7e7a80e2999164ca7d920058bfdf52851341fe3c85340da14917026c8efae8f733d5d6548a149ae0558f88307bfcf23f97c2a141317d2be5cf4035488bd7b01137333250be11a174e73096674d8eaffcc7c7d2849044a3eb7669c35f7e421f99ab9557610478c96b68b29962fa1ea002cf76a09a0f302c66157844bd1a2b4b8a36378fd18f8a8dab750d955ff1866c9b20105c56b1f3ebf88c4dcf75043518c74d3d25c54673557b397ba1e31336766004c06ddf7bbbe1940\\",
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

        setUp(() async {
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

          mockFileUploader.init(uploadResponse: false);
        });

        group('when deploying through CLI', () {
          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--concurrency',
              '1',
              '--project',
              projectId,
              '--project-dir',
              testProjectDir,
            ]);
          });

          test('then ExitErrorException is thrown.', () async {
            await expectLater(
              cliCommandFuture,
              throwsA(isA<ErrorExitException>()),
            );
          });

          test(
            'then failed to upload project error message is logged.',
            () async {
              await cliCommandFuture.catchError((_) {});
              expect(logger.errorCalls, isNotEmpty);
              expect(
                logger.errorCalls.first.message,
                startsWith('Failed to upload project'),
              );
            },
          );
        });
      });

      group('and valid upload description response', () {
        setUp(() async {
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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
        });

        group('when deploying through CLI', () {
          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
            ]);
          });

          test('then zipped project is accessible in bucket.', () async {
            await cliCommandFuture;

            expect(mockFileUploader.uploadedData, isNotEmpty);
          });
        });

        group('when deploying through CLI without awaiting the status', () {
          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
              '--no-await',
            ]);
          });

          test('then a resumable upload description is requested.', () async {
            await cliCommandFuture;

            verify(
              () => client.deploy.createUploadDescription(
                BucketUploadDescription.projectId,
                serverpodVersion: any(named: 'serverpodVersion'),
                dartVersion: any(named: 'dartVersion'),
                commitHash: any(named: 'commitHash'),
                commitMessage: any(named: 'commitMessage'),
                branch: any(named: 'branch'),
                resumable: true,
                archiveSize: any(named: 'archiveSize'),
              ),
            );
          });
        });
      });
    });

    group('and valid upload description response', () {
      late String testProjectDir;

      setUp(() async {
        await ProjectFactory.serverpodServerDir(
          contents: [
            d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
          ],
        ).create();
        testProjectDir = p.join(d.sandbox, ProjectFactory.defaultDirectoryName);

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
        ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
      });

      group('when deploying through CLI with --no-await', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--no-await',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test('then zipping and upload progress messages are logged.', () async {
          await cliCommandFuture;
          expect(logger.progressCalls, isNotEmpty);
          expect(
            logger.progressCalls.map((call) => call.message),
            containsAllInOrder(['Zipping project', 'Uploading project...']),
          );
        });

        test('then cloud build awaiting message is not logged.', () async {
          await cliCommandFuture;
          expect(logger.progressCalls, isNotEmpty);
          expect(
            logger.progressCalls.map((call) => call.message),
            isNot(contains(contains('build awaiting'))),
          );
        });

        test('then a "deployment show" command hint is logged.', () async {
          await cliCommandFuture;
          expect(logger.terminalCommandCalls, hasLength(1));
          expect(
            logger.terminalCommandCalls.single.command,
            equals('scloud status deployment show'),
          );
        });
      });

      group('when deploying through CLI with --wet-run', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--wet-run',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test('then wet run message is logged.', () async {
          await cliCommandFuture;
          expect(logger.progressCalls, isNotEmpty);
          expect(
            logger.progressCalls.last.message,
            'Wet run, skipping deployment.',
          );
        });

        test('then not deployed message is logged.', () async {
          await cliCommandFuture;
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
      });

      group('when deploying through CLI with the --dry-run alias', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--dry-run',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then wet run message is logged.', () async {
          await cliCommandFuture;
          expect(logger.progressCalls, isNotEmpty);
          expect(
            logger.progressCalls.last.message,
            'Wet run, skipping deployment.',
          );
        });
      });

      group('when deploying through CLI with --output and --wet-run', () {
        late Future cliCommandFuture;
        late String outputZipPath;
        setUp(() async {
          outputZipPath = p.join(d.sandbox, 'deployment.zip');
          cliCommandFuture = cli.run([
            'deploy',
            '--wet-run',
            '--output',
            outputZipPath,
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test('then zip file is created at output path.', () async {
          await cliCommandFuture;

          final outputFile = File(outputZipPath);
          expect(outputFile.existsSync(), isTrue);
          expect(outputFile.lengthSync(), greaterThan(0));
        });
      });

      group('when deploying through CLI with --show-files and --wet-run', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--show-files',
            '--wet-run',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test('then file tree is printed to stdout.', () async {
          await cliCommandFuture;

          expect(logger.rawCalls, isNotEmpty);
          final rawOutput = logger.rawCalls
              .map((call) => call.content)
              .join('');
          expect(rawOutput, contains('pubspec.yaml'));
          expect(rawOutput, anyOf(contains('╰─'), contains('├─')));
        });

        test('then wet run message is logged.', () async {
          await cliCommandFuture;
          expect(logger.progressCalls, isNotEmpty);
          expect(
            logger.progressCalls.last.message,
            'Wet run, skipping deployment.',
          );
        });
      });

      group('when deploying through CLI without --show-files', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--wet-run',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test('then file tree is not printed to stdout.', () async {
          await cliCommandFuture;

          final rawOutput = logger.rawCalls
              .map((call) => call.content)
              .join('');
          expect(rawOutput, isNot(contains('╰─')));
          expect(rawOutput, isNot(contains('├─')));
        });
      });

      group('when deploying through CLI and the cloud build fails', () {
        late Future cliCommandFuture;
        final failedBuildAttemptId = UuidValue.raw(
          '00000000-0000-4000-8000-000000000001',
        );

        setUp(() async {
          final attemptStages = [
            DeployAttemptStageBuilder()
                .withCloudCapsuleId(BucketUploadDescription.projectId)
                .withAttemptId(failedBuildAttemptId)
                .withStageType(DeployStageType.upload)
                .withStageStatus(DeployProgressStatus.success)
                .build(),
            DeployAttemptStageBuilder()
                .withCloudCapsuleId(BucketUploadDescription.projectId)
                .withAttemptId(failedBuildAttemptId)
                .withStageType(DeployStageType.build)
                .withStageStatus(DeployProgressStatus.failure)
                .build(),
          ];

          when(
            () => client.status.tailDeployAttemptStatus(
              cloudCapsuleId: any(named: 'cloudCapsuleId'),
              attemptId: any(named: 'attemptId'),
            ),
          ).thenAnswer((_) => Stream.fromIterable(attemptStages));

          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        tearDown(() {
          reset(client.status);
        });

        test('then an error exit exception is thrown.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(isA<ErrorExitException>()),
          );
        });

        test('then the build log command hint is logged.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(isA<ErrorExitException>()),
          );

          expect(
            logger.terminalCommandCalls,
            contains(
              equalsTerminalCommandCall(
                command: 'scloud status deployment log',
                message: 'To view the build log again, run this command:',
                newParagraph: true,
              ),
            ),
          );
        });
      });
    });

    group(
      'and a non-workspace directory structure and a valid upload description response',
      () {
        setUp(() async {
          await ProjectFactory.serverpodServerDir(
            contents: [
              d.file('scloud.yaml', '''
project:
  projectId: "my-project-id"
'''),
              d.dir('subdir', [
                d.file('subdir_file.txt', 'file_content'),
                d.dir('subsubdir', [
                  d.file('subsubdir_file.txt', 'file_content'),
                ]),
              ]),
            ],
          ).create();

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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
        });

        group(
          'when deploying through CLI without explicit project dir and with --wet-run',
          () {
            late Future cliCommandFuture;
            setUp(() async {
              pushCurrentDirectory(d.sandbox);

              cliCommandFuture = cli.run(['deploy', '--wet-run']);
            });

            test('then command completes successfully.', () async {
              await expectLater(cliCommandFuture, completes);
            });

            test('then wet run message is logged.', () async {
              await cliCommandFuture;
              expect(logger.progressCalls, isNotEmpty);
              expect(
                logger.progressCalls.last.message,
                'Wet run, skipping deployment.',
              );
            });
          },
        );
      },
    );

    group('and a non-workspace serverpod project with a flutter dependency', () {
      setUp(() async {
        await d.dir('project', [
          d.file('pubspec.yaml', '''
name: "project"
environment:
  sdk: ${ProjectFactory.validSdkVersion}
  flutter: ^3.29.0
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
'''),
          d.file('scloud.yaml', '''
project:
  projectId: "my-project-id"
'''),
        ]).create();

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
        ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
      });

      group('when deploying through CLI and with --wet-run', () {
        late Future cliCommandFuture;
        setUp(() async {
          pushCurrentDirectory(d.sandbox);

          cliCommandFuture = cli.run(['deploy', '--wet-run']);
        });

        test('then command throws ErrorExitException.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(isA<ErrorExitException>()),
          );
        });

        test(
          'then an unsupported flutter dependency error message is logged.',
          () async {
            await cliCommandFuture.catchError((_) {});

            expect(logger.errorCalls, hasLength(1));
            expect(
              logger.errorCalls.single.message,
              equals(
                'A Flutter dependency is not allowed in a server package: project',
              ),
            );
          },
        );
      });
    });

    group('and a valid workspace directory structure without a lock file', () {
      setUp(() async {
        await d.dir('monorepo', [
          d.file('pubspec.yaml', '''
name: monorepo
environment:
  sdk: ${ProjectFactory.validSdkVersion}
  flutter: 3.29.0
workspace:
  - packages/dart_utilities
  - project/project_server
'''),
          d.dir('packages', [
            d.dir('dart_utilities', [
              d.file('pubspec.yaml', '''
name: dart_utilities
version: 1.0.0
environment:
  sdk: ${ProjectFactory.validSdkVersion}
resolution: workspace
'''),
            ]),
          ]),
          d.dir('project', [
            d.dir('project_server', [
              d.file('pubspec.yaml', '''
name: project_server
environment:
  sdk: ${ProjectFactory.validSdkVersion}
resolution: workspace
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
  dart_utilities: ^1.0.0
'''),
              d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
            ]),
          ]),
        ]).create();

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
        ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
      });

      group(
        'when deploying through CLI without explicit project dir and with --wet-run',
        () {
          late Future cliCommandFuture;
          setUp(() async {
            pushCurrentDirectory(p.join(d.sandbox, 'monorepo', 'project'));

            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--wet-run',
            ]);
          });

          test('then command completes successfully.', () async {
            await expectLater(cliCommandFuture, completes);
          });

          test('then the included packages are logged.', () async {
            await cliCommandFuture;

            expect(logger.listCalls, hasLength(1));
            expect(
              logger.listCalls.single,
              equalsListCall(
                title: 'Including workspace packages',
                items: ['project/project_server', 'packages/dart_utilities'],
                newParagraph: true,
              ),
            );
          });

          test('then .scloud/scloud_server_dir file is created.', () async {
            await cliCommandFuture;

            final descriptor = d.dir('.scloud', [
              d.file('scloud_server_dir', 'project/project_server'),
            ]);

            await expectLater(
              descriptor.validate(p.join(d.sandbox, 'monorepo')),
              completes,
            );
          });
        },
      );

      group('when deploying through CLI without explicit project dir', () {
        late Future cliCommandFuture;
        setUpAll(() async {
          when(
            () => client.status.getDeployAttemptId(
              cloudCapsuleId: any(named: 'cloudCapsuleId'),
              attemptNumber: any(named: 'attemptNumber'),
            ),
          ).thenAnswer(
            (_) async => UuidValue.raw('00000000-0000-4000-8000-000000000000'),
          );
          when(
            () => client.status.tailDeployAttemptStatus(
              cloudCapsuleId: any(named: 'cloudCapsuleId'),
              attemptId: any(named: 'attemptId'),
            ),
          ).thenAnswer(
            (_) => Stream.value(DeployAttemptStageBuilder().build()),
          );
        });

        setUp(() async {
          pushCurrentDirectory(p.join(d.sandbox, 'monorepo', 'project'));

          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });
      });
    });

    group(
      'and a valid workspace directory structure with a lock file but without package_graph.json',
      // reflects the case where "dart pub get" has not been run
      () {
        setUp(() async {
          await d.dir('monorepo', [
            d.file('pubspec.yaml', '''
name: monorepo
environment:
  sdk: ${ProjectFactory.validSdkVersion}
  flutter: 3.29.0
workspace:
  - packages/dart_utilities
  - project/project_server
'''),
            d.file('pubspec.lock', '''
# Generated by pub
# See https://dart.dev/tools/pub/glossary#lockfile
packages:
  dart_utilities:
    dependency: "direct main"
    description:
      name: dart_utilities
      version: 1.0.0
    source: path
    version: 1.0.0
  project_server:
    dependency: "direct main"
    description:
      name: project_server
      version: 1.0.0
    source: path
    version: 1.0.0
sdks:
  dart: ${ProjectFactory.validSdkVersion}
  flutter: 3.29.0
'''),
            d.dir('packages', [
              d.dir('dart_utilities', [
                d.file('pubspec.yaml', '''
name: dart_utilities
version: 1.0.0
environment:
  sdk: ${ProjectFactory.validSdkVersion}
resolution: workspace
'''),
              ]),
            ]),
            d.dir('project', [
              d.dir('project_server', [
                d.file('pubspec.yaml', '''
name: project_server
environment:
  sdk: ${ProjectFactory.validSdkVersion}
resolution: workspace
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
  dart_utilities: ^1.0.0
'''),
                d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
              ]),
            ]),
          ]).create();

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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
        });

        group(
          'when deploying through CLI without explicit project dir and with --wet-run',
          () {
            late Future cliCommandFuture;
            setUp(() async {
              pushCurrentDirectory(p.join(d.sandbox, 'monorepo', 'project'));

              cliCommandFuture = cli.run([
                'deploy',
                '--project',
                BucketUploadDescription.projectId,
                '--wet-run',
                '--skip-dart-pub-get',
              ]);
            });

            test('then command throws ErrorExitException.', () async {
              await expectLater(
                cliCommandFuture,
                throwsA(isA<ErrorExitException>()),
              );
            });

            test('then an error message is logged.', () async {
              await cliCommandFuture.catchError((_) {});

              expect(logger.errorCalls, hasLength(1));
              expect(
                logger.errorCalls.single,
                anyOf(
                  equalsErrorCall(
                    message: '.dart_tool/package_graph.json not found.',
                    hint: 'Run "dart pub get"',
                  ),
                  equalsErrorCall(
                    message: '.dart_tool\\package_graph.json not found.',
                    hint: 'Run "dart pub get"',
                  ),
                ),
              );
            });
          },
        );
      },
    );

    group('and a valid workspace directory structure with package_graph.json', () {
      setUp(() async {
        await d.dir('monorepo', [
          d.file('pubspec.yaml', '''
name: monorepo
environment:
  sdk: ${ProjectFactory.validSdkVersion}
  flutter: 3.29.0
workspace:
  - packages/dart_utilities
  - project/project_server
'''),
          d.dir('.dart_tool', [
            d.file('package_graph.json', '''
{
  "roots": [
    "dart_utilities",
    "project_server"
  ],
  "packages": [
    {
      "name": "dart_utilities",
      "version": "0.0.0",
      "dependencies": []
    },
    {
      "name": "project_server",
      "version": "0.0.0",
      "dependencies": []
    }
  ],
  "configVersion": 1
}
'''),
          ]),
          d.dir('packages', [
            d.dir('dart_utilities', [
              d.file('pubspec.yaml', '''
name: dart_utilities
version: 1.0.0
environment:
  sdk: ${ProjectFactory.validSdkVersion}
resolution: workspace
'''),
            ]),
          ]),
          d.dir('project', [
            d.dir('project_server', [
              d.file('pubspec.yaml', '''
name: project_server
environment:
  sdk: ${ProjectFactory.validSdkVersion}
resolution: workspace
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
  dart_utilities: ^1.0.0
'''),
              d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
            ]),
          ]),
        ]).create();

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
        ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
      });

      group('and a lock file', () {
        setUp(() async {
          await d.dir('monorepo', [
            d.file('pubspec.lock', '''
# Generated by pub
# See https://dart.dev/tools/pub/glossary#lockfile
packages:
  dart_utilities:
    dependency: "direct main"
    description:
      name: dart_utilities
      version: 1.0.0
    source: path
    version: 1.0.0
  project_server:
    dependency: "direct main"
    description:
      name: project_server
      version: 1.0.0
    source: path
    version: 1.0.0
sdks:
  dart: ${ProjectFactory.validSdkVersion}
  flutter: 3.29.0
'''),
          ]).create();
        });

        group(
          'when deploying through CLI without explicit project dir and with --wet-run',
          () {
            late Future cliCommandFuture;
            late String outputZipPath;

            setUp(() async {
              pushCurrentDirectory(p.join(d.sandbox, 'monorepo', 'project'));
              outputZipPath = p.join(d.sandbox, 'output.zip');

              cliCommandFuture = cli.run([
                'deploy',
                '--project',
                BucketUploadDescription.projectId,
                '--wet-run',
                '--output',
                outputZipPath,
                '--skip-dart-pub-get',
              ]);
            });

            test('then command completes successfully.', () async {
              await expectLater(cliCommandFuture, completes);
            });

            test(
              'then "Skipping dart pub get --enforce-lockfile" is logged.',
              () async {
                await cliCommandFuture;

                expect(
                  logger.infoCalls,
                  contains(
                    equalsInfoCall(
                      message:
                          'Skipping "dart pub get --enforce-lockfile" since it is disabled.',
                      newParagraph: true,
                    ),
                  ),
                );
              },
            );

            test('then pubspec.lock file is filtered.', () async {
              await cliCommandFuture;

              final archive = ZipDecoder().decodeBytes(
                File(outputZipPath).readAsBytesSync(),
              );
              final pubspecLockFile = archive.findFile('pubspec.lock');
              expect(pubspecLockFile, isNotNull);

              final pubspecLockContent = utf8.decode(pubspecLockFile!.content);
              expect(
                pubspecLockContent,
                stringContainsInOrder([
                  '# Generated by scloud',
                  'packages:',
                  'sdks:',
                ]),
              );
            });
          },
        );
      });
    });

    group(
      'and a workspace whose server package gitignores its generated code',
      () {
        setUp(() async {
          await ProjectFactory.serverpodAppWorkspace(
            extraContents: [
              d.dir('project_server', [
                d.file('.gitignore', 'lib/src/generated\n'),
                d.dir('lib', [
                  d.dir('src', [
                    d.dir('generated', [
                      d.file('protocol.dart', ''),
                      d.file('endpoints.dart', ''),
                    ]),
                  ]),
                ]),
              ]),
            ],
          ).create();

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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
        });

        group('when deploying through CLI with --wet-run', () {
          late Future cliCommandFuture;
          late String outputZipPath;

          setUp(() async {
            outputZipPath = p.join(d.sandbox, 'output.zip');

            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              p.join(d.sandbox, 'monorepo', 'project_server'),
              '--wet-run',
              '--output',
              outputZipPath,
              '--skip-dart-pub-get',
            ]);
          });

          test('then the generated code is in the archive', () async {
            await cliCommandFuture;

            final archive = ZipDecoder().decodeBytes(
              File(outputZipPath).readAsBytesSync(),
            );
            expect(
              archive.files.map((file) => file.name),
              containsAll([
                'project_server/lib/src/generated/protocol.dart',
                'project_server/lib/src/generated/endpoints.dart',
              ]),
            );
          });

          test(
            'then a .scloudignore is written in the server package',
            () async {
              await cliCommandFuture;

              await expectLater(
                d.dir('monorepo', [
                  d.dir('project_server', [
                    d.file('.scloudignore', contains('!lib/src/generated/**')),
                  ]),
                ]).validate(),
                completes,
              );
            },
          );
        });

        group('and a custom .scloudignore in the server package '
            'when deploying through CLI with --wet-run', () {
          late Future cliCommandFuture;

          setUp(() async {
            await d.dir('monorepo', [
              d.dir('project_server', [
                d.file('.scloudignore', '# Custom .scloudignore\n'),
              ]),
            ]).create();

            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              p.join(d.sandbox, 'monorepo', 'project_server'),
              '--wet-run',
              '--output',
              p.join(d.sandbox, 'output.zip'),
              '--skip-dart-pub-get',
            ]);
          });

          test('then the custom .scloudignore is kept', () async {
            await cliCommandFuture;

            await expectLater(
              d.dir('monorepo', [
                d.dir('project_server', [
                  d.file('.scloudignore', '# Custom .scloudignore\n'),
                ]),
              ]).validate(),
              completes,
            );
          });
        });
      },
    );

    group('and a non-workspace project for pubspec filtering', () {
      late String testProjectDir;
      late String outputZipPath;

      group('without a lock file', () {
        setUp(() async {
          await d.dir('project', [
            d.file('pubspec.yaml', '''
name: test_server
version: 1.0.0
environment:
  sdk: ${ProjectFactory.validSdkVersion}
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
dev_dependencies:
  test: ^1.0.0
  lints: ^5.0.0
'''),
            d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
            d.dir('bin', [d.file('main.dart', 'void main() {}')]),
          ]).create();
          testProjectDir = p.join(d.sandbox, 'project');
          outputZipPath = p.join(d.sandbox, 'deployment.zip');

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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
        });

        group('when deploying with --wet-run and --output', () {
          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
              '--wet-run',
              '--output',
              outputZipPath,
              '--skip-dart-pub-get',
            ]);
          });

          test('then command completes successfully.', () async {
            await expectLater(cliCommandFuture, completes);
          });

          test('then pubspec.yaml has dev_dependencies stripped.', () async {
            await cliCommandFuture;

            final archive = ZipDecoder().decodeBytes(
              File(outputZipPath).readAsBytesSync(),
            );
            final pubspecFile = archive.findFile('pubspec.yaml');
            expect(pubspecFile, isNotNull);

            final pubspecContent = utf8.decode(pubspecFile!.content);
            final doc = yamlDecode(pubspecContent) as Map;
            expect(doc.containsKey('dev_dependencies'), isFalse);
            expect(doc['name'], equals('test_server'));
            expect(doc['dependencies'], contains('serverpod'));
          });

          test('then pubspec.lock is not included in the zip.', () async {
            await cliCommandFuture;

            final archive = ZipDecoder().decodeBytes(
              File(outputZipPath).readAsBytesSync(),
            );
            expect(archive.findFile('pubspec.lock'), isNull);
          });

          test('then the on-disk pubspec.yaml is unchanged.', () async {
            await cliCommandFuture;

            final onDisk = File(
              p.join(testProjectDir, 'pubspec.yaml'),
            ).readAsStringSync();
            expect(onDisk, contains('dev_dependencies:'));
            expect(onDisk, contains('test: ^1.0.0'));
          });
        });
      });

      group('with a lock file', () {
        setUp(() async {
          await d.dir('project', [
            d.file('pubspec.yaml', '''
name: test_server
version: 1.0.0
environment:
  sdk: ${ProjectFactory.validSdkVersion}
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
  collection: ^1.19.0
dev_dependencies:
  test: ^1.0.0
'''),
            d.file('pubspec.lock', '''
# Generated by pub
# See https://dart.dev/tools/pub/glossary#lockfile
packages:
  collection:
    dependency: "direct main"
    description:
      name: collection
      sha256: "1111111111111111111111111111111111111111111111111111111111111111"
      url: "https://pub.dev"
    source: hosted
    version: "1.19.0"
  serverpod:
    dependency: "direct main"
    description:
      name: serverpod
      sha256: "0000000000000000000000000000000000000000000000000000000000000000"
      url: "https://pub.dev"
    source: hosted
    version: "2.9.0"
  test:
    dependency: "direct dev"
    description:
      name: test
      sha256: "2222222222222222222222222222222222222222222222222222222222222222"
      url: "https://pub.dev"
    source: hosted
    version: "1.25.0"
sdks:
  dart: ">=3.0.0 <4.0.0"
'''),
            d.dir('.dart_tool', [
              d.file('package_graph.json', '''
{
  "configVersion": 1,
  "roots": ["test_server"],
  "packages": [
    {
      "name": "test_server",
      "version": "1.0.0",
      "dependencies": ["serverpod", "collection"],
      "devDependencies": ["test"]
    },
    {
      "name": "serverpod",
      "version": "2.9.0",
      "dependencies": [],
      "devDependencies": []
    },
    {
      "name": "collection",
      "version": "1.19.0",
      "dependencies": [],
      "devDependencies": []
    },
    {
      "name": "test",
      "version": "1.25.0",
      "dependencies": [],
      "devDependencies": []
    }
  ]
}
'''),
            ]),
            d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
            d.dir('bin', [d.file('main.dart', 'void main() {}')]),
          ]).create();
          testProjectDir = p.join(d.sandbox, 'project');
          outputZipPath = p.join(d.sandbox, 'deployment.zip');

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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
        });

        group('when deploying with --wet-run and --output', () {
          late Future cliCommandFuture;
          late Archive archive;

          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
              '--wet-run',
              '--output',
              outputZipPath,
              '--skip-dart-pub-get',
            ]);
            await cliCommandFuture;
            archive = ZipDecoder().decodeBytes(
              File(outputZipPath).readAsBytesSync(),
            );
          });

          test('then command completes successfully.', () async {
            await expectLater(cliCommandFuture, completes);
          });

          test('then pubspec.yaml has dev_dependencies stripped.', () async {
            final pubspecFile = archive.findFile('pubspec.yaml');
            expect(pubspecFile, isNotNull);

            final pubspecContent = utf8.decode(pubspecFile!.content);
            final doc = yamlDecode(pubspecContent) as Map;
            expect(doc.containsKey('dev_dependencies'), isFalse);
            expect(doc['dependencies'], contains('serverpod'));
            expect(doc['dependencies'], contains('collection'));
          });

          test('then pubspec.lock is filtered.', () async {
            final pubspecLockFile = archive.findFile('pubspec.lock');
            expect(pubspecLockFile, isNotNull);

            final pubspecLockContent = utf8.decode(pubspecLockFile!.content);
            expect(
              pubspecLockContent,
              stringContainsInOrder([
                '# Generated by scloud',
                'packages:',
                'sdks:',
              ]),
            );

            final packages =
                (yamlDecode(pubspecLockContent) as Map)['packages'] as Map;
            expect(packages.keys, containsAll(['serverpod', 'collection']));
            expect(packages.containsKey('test'), isFalse);
          });

          test('then the on-disk pubspec files are unchanged.', () async {
            final onDiskYaml = File(
              p.join(testProjectDir, 'pubspec.yaml'),
            ).readAsStringSync();
            expect(onDiskYaml, contains('dev_dependencies:'));
            expect(onDiskYaml, contains('test: ^1.0.0'));

            final onDiskLock = File(
              p.join(testProjectDir, 'pubspec.lock'),
            ).readAsStringSync();
            expect(onDiskLock, startsWith('# Generated by pub'));
            expect(onDiskLock, contains('test:'));
          });
        });
      });
    });

    group(
      'and an invalid workspace directory structure with an indirect flutter dependency',
      () {
        setUp(() async {
          await d.dir('monorepo', [
            d.file('pubspec.yaml', '''
name: monorepo
environment:
  sdk: ${ProjectFactory.validSdkVersion}
  flutter: 3.29.0
workspace:
  - packages/flutter_utilities
  - project/project_server
'''),
            d.dir('packages', [
              d.dir('flutter_utilities', [
                d.file('pubspec.yaml', '''
name: flutter_utilities
version: 1.0.0
environment:
  sdk: ${ProjectFactory.validSdkVersion}
  flutter: 3.29.0
resolution: workspace
'''),
              ]),
            ]),
            d.dir('project', [
              d.dir('project_server', [
                d.file('pubspec.yaml', '''
name: project_server
environment:
  sdk: ${ProjectFactory.validSdkVersion}
resolution: workspace
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
  flutter_utilities: ^1.0.0
'''),
                d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
              ]),
            ]),
          ]).create();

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
          ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
        });

        group('when deploying through CLI and with --wet-run', () {
          late Future cliCommandFuture;
          setUp(() async {
            pushCurrentDirectory(p.join(d.sandbox, 'monorepo', 'project'));

            cliCommandFuture = cli.run([
              'deploy',
              '--project',
              BucketUploadDescription.projectId,
              '--wet-run',
            ]);
          });

          test('then command throws ErrorExitException.', () async {
            await expectLater(
              cliCommandFuture,
              throwsA(isA<ErrorExitException>()),
            );
          });

          test(
            'then an unsupported flutter dependency error message is logged.',
            () async {
              await cliCommandFuture.catchError((_) {});

              expect(logger.errorCalls, hasLength(1));
              expect(
                logger.errorCalls.single.message,
                equals(
                  'A Flutter dependency is not allowed in a server package: flutter_utilities',
                ),
              );
            },
          );
        });
      },
    );
  });

  group('Given a project with dev_dependencies in pubspec.yaml', () {
    late String testProjectDir;

    setUp(() async {
      await d.dir('project', [
        d.file('pubspec.yaml', '''
name: test_server
version: 1.0.0
environment:
  sdk: ${ProjectFactory.validSdkVersion}
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
dev_dependencies:
  test: ^1.0.0
  build_runner: ^2.0.0
  mockito: ^5.0.0
'''),
        d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
        d.dir('bin', [d.file('main.dart', 'void main() {}')]),
      ]).create();
      testProjectDir = p.join(d.sandbox, 'project');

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
      ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);

      when(
        () => client.status.tailDeployAttemptStatus(
          cloudCapsuleId: any(named: 'cloudCapsuleId'),
          attemptId: any(named: 'attemptId'),
        ),
      ).thenAnswer((_) => Stream.value(DeployAttemptStageBuilder().build()));
    });

    group('when deploying through CLI', () {
      late Future cliCommandFuture;
      setUp(() async {
        cliCommandFuture = cli.run([
          'deploy',
          '--project',
          BucketUploadDescription.projectId,
          '--project-dir',
          testProjectDir,
          '--skip-dart-pub-get',
        ]);
      });

      test(
        'then dev_dependencies are stripped from pubspec.yaml in zip',
        () async {
          await cliCommandFuture;

          expect(mockFileUploader.uploadedData, isNotEmpty);

          final archive = ZipDecoder().decodeBytes(
            mockFileUploader.uploadedData,
          );
          final pubspecFile = archive.findFile('pubspec.yaml');
          expect(pubspecFile, isNotNull);

          final pubspecContent = utf8.decode(pubspecFile!.content);
          expect(pubspecContent, isNot(contains('dev_dependencies:')));
          expect(pubspecContent, isNot(contains('test: ^1.0.0')));
          expect(pubspecContent, isNot(contains('build_runner: ^2.0.0')));
          expect(pubspecContent, isNot(contains('mockito: ^5.0.0')));
          expect(pubspecContent, contains('dependencies:'));
          expect(pubspecContent, contains('serverpod:'));
        },
      );
    });
  });

  group('Given authenticated and valid upload description response', () {
    late String testProjectDir;

    setUp(() async {
      await ProjectFactory.serverpodServerDir().create();
      testProjectDir = p.join(d.sandbox, ProjectFactory.defaultDirectoryName);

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
      ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
    });

    group('and scloud.yaml with pre-deploy and post-deploy scripts', () {
      setUp(() async {
        await d
            .file('scloud.yaml', '''
project:
  projectId: ${BucketUploadDescription.projectId}
  scripts:
    pre_deploy:
      - echo "pre-deploy-1" > pre_deploy_output.txt
      - echo "pre-deploy-2" >> pre_deploy_output.txt
    post_deploy:
      - echo "post-deploy-1" > post_deploy_output.txt
      - echo "post-deploy-2" >> post_deploy_output.txt
''')
            .create(testProjectDir);
      });

      group('when deploying through CLI', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test(
          'then pre-deploy scripts are executed and echoed string can be read.',
          () async {
            await cliCommandFuture;

            final preDeployFile = File(
              p.join(testProjectDir, 'pre_deploy_output.txt'),
            );
            expect(preDeployFile.existsSync(), isTrue);
            final echoedContent = preDeployFile.readAsStringSync();
            expect(echoedContent, contains('pre-deploy-1'));
            expect(echoedContent, contains('pre-deploy-2'));
          },
        );

        test(
          'then post-deploy scripts are executed and echoed string can be read.',
          () async {
            await cliCommandFuture;

            final postDeployFile = File(
              p.join(testProjectDir, 'post_deploy_output.txt'),
            );
            expect(postDeployFile.existsSync(), isTrue);
            final echoedContent = postDeployFile.readAsStringSync();
            expect(echoedContent, contains('post-deploy-1'));
            expect(echoedContent, contains('post-deploy-2'));
          },
        );

        test('then script execution is logged.', () async {
          await cliCommandFuture;

          expect(
            logger.infoCalls.map((call) => call.message),
            containsAllInOrder([
              'Running pre-deploy scripts:',
              'Running post-deploy scripts:',
            ]),
          );
        });
      });
    });

    group('and scloud.yaml with failing pre-deploy script', () {
      setUp(() async {
        await d
            .file('scloud.yaml', '''
project:
  projectId: ${BucketUploadDescription.projectId}
  scripts:
    pre_deploy: 
      - echo "pre-deploy-1" > pre_deploy_output.txt
      - exit 1
      - echo "pre-deploy-2" > pre_deploy_output.txt
    post_deploy:
      - echo "post-deploy-1" > post_deploy_output.txt
''')
            .create(testProjectDir);
      });

      group('when deploying through CLI', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command fails with ErrorExitException.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(isA<ErrorExitException>()),
          );
        });

        test('then subsequent pre-deploy scripts are not executed', () async {
          await cliCommandFuture.catchError((_) {});

          final preDeployFile = d.dir(testProjectDir, [
            d.file('pre_deploy_output.txt', contains('pre-deploy-1')),
          ]);
          await expectLater(preDeployFile.validate(), completes);
        });

        test('then post-deploy scripts are not executed', () async {
          await cliCommandFuture.catchError((_) {});

          final postDeployFile = d.dir(testProjectDir, [
            d.nothing('post_deploy_output.txt'),
          ]);
          await expectLater(postDeployFile.validate(), completes);
        });
      });
    });

    group('and scloud.yaml with failing post-deploy script', () {
      setUp(() async {
        await d
            .file('scloud.yaml', '''
project:
  projectId: ${BucketUploadDescription.projectId}
  scripts:
    post_deploy:
      - echo "post-deploy-1" > post_deploy_output.txt
      - exit 1
      - echo "post-deploy-2" > post_deploy_output.txt
''')
            .create(testProjectDir);
      });

      group('when deploying through CLI', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command fails with ErrorExitException.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(isA<ErrorExitException>()),
          );
        });

        test('then subsequent post-deploy scripts are not executed', () async {
          await cliCommandFuture.catchError((_) {});

          final postDeployFile = d.dir(testProjectDir, [
            d.file('post_deploy_output.txt', contains('post-deploy-1')),
          ]);
          await expectLater(postDeployFile.validate(), completes);
        });
      });
    });

    group('and scloud.yaml with single string pre-deploy script', () {
      setUp(() async {
        await d
            .file('scloud.yaml', '''
project:
  projectId: ${BucketUploadDescription.projectId}
  scripts:
    pre_deploy: echo "single-pre-deploy" > single_pre_deploy_output.txt
    post_deploy: echo "single-post-deploy" > single_post_deploy_output.txt
''')
            .create(testProjectDir);
      });

      group('when deploying through CLI', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test(
          'then single pre-deploy script is executed and echoed string can be read.',
          () async {
            await cliCommandFuture;

            final preDeployFile = File(
              p.join(testProjectDir, 'single_pre_deploy_output.txt'),
            );
            expect(preDeployFile.existsSync(), isTrue);
            final echoedContent = preDeployFile.readAsStringSync();
            expect(echoedContent.trim(), contains('single-pre-deploy'));
          },
        );

        test(
          'then single post-deploy script is executed and echoed string can be read.',
          () async {
            await cliCommandFuture;

            final postDeployFile = File(
              p.join(testProjectDir, 'single_post_deploy_output.txt'),
            );
            expect(postDeployFile.existsSync(), isTrue);
            final echoedContent = postDeployFile.readAsStringSync();
            expect(echoedContent.trim(), contains('single-post-deploy'));
          },
        );
      });
    });

    group('and scloud.yaml without scripts', () {
      setUp(() async {
        await d
            .file('scloud.yaml', '''
project:
  projectId: ${BucketUploadDescription.projectId}
''')
            .create(testProjectDir);
      });

      group('when deploying through CLI', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test('then upload is performed after zipping the project.', () async {
          await cliCommandFuture;

          final progressMessages = logger.progressCalls
              .map((c) => c.message)
              .toList();
          expect(
            progressMessages,
            containsAllInOrder(['Zipping project', 'Uploading project...']),
          );
        });
      });
    });

    group('and no scloud.yaml file', () {
      group('when deploying through CLI', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test('then scloud.yaml is not created on disk.', () async {
          await cliCommandFuture;

          final scloudYaml = File(p.join(testProjectDir, 'scloud.yaml'));
          expect(scloudYaml.existsSync(), isFalse);
        });

        test(
          'then upload runs after zipping; zip has pubspec, no scloud.yaml.',
          () async {
            await cliCommandFuture;

            final progressMessages = logger.progressCalls
                .map((c) => c.message)
                .toList();
            expect(
              progressMessages,
              containsAllInOrder(['Zipping project', 'Uploading project...']),
            );

            expect(mockFileUploader.uploadedData, isNotEmpty);
            final archive = ZipDecoder().decodeBytes(
              mockFileUploader.uploadedData,
            );
            expect(archive.findFile('pubspec.yaml'), isNotNull);
            expect(archive.findFile('scloud.yaml'), isNull);
          },
        );
      });
    });

    group('and a valid non-workspace project', () {
      late String testProjectDir;

      setUp(() async {
        await d.dir('dart_version_project', [
          d.file('pubspec.yaml', '''
name: dart_version_project
environment:
  sdk: ${ProjectFactory.validSdkVersion}
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
'''),
        ]).create();
        testProjectDir = p.join(d.sandbox, 'dart_version_project');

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
        ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
      });

      group('when deploying with --dart-version flag and --wet-run', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--skip-dart-pub-get',
            '--wet-run',
            '--dart-version',
            '3.10.0',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test(
          'then .tool-versions is not created when it did not exist.',
          () async {
            await cliCommandFuture;
            final toolVersions = File(p.join(testProjectDir, '.tool-versions'));
            expect(toolVersions.existsSync(), isFalse);
          },
        );
      });

      group('when deploying with dartSdk in scloud.yaml and --wet-run', () {
        setUp(() async {
          await d
              .file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
  dartSdk: "3.9.5"
''')
              .create(testProjectDir);
        });

        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--skip-dart-pub-get',
            '--wet-run',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });
      });

      group(
        'when deploying with --dart-version overriding scloud.yaml and --wet-run',
        () {
          setUp(() async {
            await d
                .file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
  dartSdk: "3.9.5"
''')
                .create(testProjectDir);
          });

          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--skip-dart-pub-get',
              '--wet-run',
              '--dart-version',
              '3.10.0',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
            ]);
          });

          test('then command completes successfully.', () async {
            await expectLater(cliCommandFuture, completes);
          });

          test(
            'then scloud.yaml dartSdk from file is unchanged by CLI flag.',
            () async {
              await cliCommandFuture;

              final scloudYaml = File(p.join(testProjectDir, 'scloud.yaml'));
              expect(
                scloudYaml.readAsStringSync(),
                contains('dartSdk: "3.9.5"'),
              );
            },
          );
        },
      );

      group('when deploying without any version configured and --wet-run', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--skip-dart-pub-get',
            '--wet-run',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });
      });

      group(
        'when deploying with a --dart-version below the pubspec sdk constraint '
        'and --wet-run',
        () {
          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--skip-dart-pub-get',
              '--wet-run',
              '--dart-version',
              '3.7.0',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
            ]);
          });

          test('then command completes successfully.', () async {
            await expectLater(cliCommandFuture, completes);
          });
        },
      );

      group('when deploying with a --dart-version above the supported versions '
          'and --wet-run', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--skip-dart-pub-get',
            '--wet-run',
            '--dart-version',
            '3.20.0',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command throws ErrorExitException.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(isA<ErrorExitException>()),
          );
        });

        test('then the error lists the supported versions.', () async {
          await cliCommandFuture.catchError((_) {});

          expect(logger.errorCalls, isNotEmpty);
          expect(
            logger.errorCalls.first.message,
            allOf(
              contains(
                'No Dart SDK version supported by Serverpod Cloud satisfies',
              ),
              contains('Available Dart SDK versions'),
            ),
          );
        });
      });

      group('when deploying with unparseable --dart-version and --wet-run', () {
        late Future cliCommandFuture;
        setUp(() async {
          cliCommandFuture = cli.run([
            'deploy',
            '--skip-dart-pub-get',
            '--wet-run',
            '--dart-version',
            'not-a-constraint',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command throws ErrorExitException.', () async {
          await expectLater(
            cliCommandFuture,
            throwsA(isA<ErrorExitException>()),
          );
        });

        test('then error message mentions invalid constraint.', () async {
          await cliCommandFuture.catchError((_) {});
          expect(logger.errorCalls, isNotEmpty);
          expect(
            logger.errorCalls.first.message,
            contains('Invalid Dart SDK version constraint'),
          );
        });
      });

      group(
        'when deploying with --dart-version and existing .tool-versions and --wet-run',
        () {
          setUp(() async {
            await d
                .file('.tool-versions', 'dart 3.9.1\n')
                .create(testProjectDir);
          });

          late Future cliCommandFuture;
          setUp(() async {
            cliCommandFuture = cli.run([
              'deploy',
              '--skip-dart-pub-get',
              '--wet-run',
              '--dart-version',
              '3.10.0',
              '--project',
              BucketUploadDescription.projectId,
              '--project-dir',
              testProjectDir,
            ]);
          });

          test('then command completes successfully.', () async {
            await expectLater(cliCommandFuture, completes);
          });

          test('then .tool-versions is unchanged.', () async {
            await cliCommandFuture;

            final toolVersions = File(p.join(testProjectDir, '.tool-versions'));
            expect(toolVersions.existsSync(), isTrue);
            expect(toolVersions.readAsStringSync(), contains('dart 3.9.1'));
          });
        },
      );

      group('when deploying (non-wet-run) with --dart-version', () {
        late Future cliCommandFuture;
        setUp(() async {
          clearInteractions(client.deploy);
          cliCommandFuture = cli.run([
            'deploy',
            '--skip-dart-pub-get',
            '--dart-version',
            '3.10.0',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test(
          'then createUploadDescription gets CLI dartVersion; zip has pubspec, no scloud.yaml.',
          () async {
            await cliCommandFuture;

            verify(
              () => client.deploy.createUploadDescription(
                BucketUploadDescription.projectId,
                serverpodVersion: any(named: 'serverpodVersion'),
                dartVersion: '3.10.0',
                commitHash: any(named: 'commitHash'),
                commitMessage: any(named: 'commitMessage'),
                branch: any(named: 'branch'),
                resumable: any(named: 'resumable'),
                archiveSize: any(named: 'archiveSize'),
              ),
            ).called(1);

            expect(mockFileUploader.uploadedData, isNotEmpty);
            final archive = ZipDecoder().decodeBytes(
              mockFileUploader.uploadedData,
            );
            expect(archive.findFile('scloud.yaml'), isNull);
          },
        );

        test('then scloud.yaml is not created on disk.', () async {
          await cliCommandFuture;

          final scloudYaml = File(p.join(testProjectDir, 'scloud.yaml'));
          expect(scloudYaml.existsSync(), isFalse);
        });
      });

      group('when deploying (non-wet-run) with two-segment --dart-version', () {
        late Future cliCommandFuture;
        setUp(() async {
          clearInteractions(client.deploy);
          cliCommandFuture = cli.run([
            'deploy',
            '--skip-dart-pub-get',
            '--dart-version',
            '3.10',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then command completes successfully.', () async {
          await expectLater(cliCommandFuture, completes);
        });

        test(
          'then createUploadDescription gets normalized patch dartVersion.',
          () async {
            await cliCommandFuture;

            verify(
              () => client.deploy.createUploadDescription(
                BucketUploadDescription.projectId,
                serverpodVersion: any(named: 'serverpodVersion'),
                dartVersion: '3.10.0',
                commitHash: any(named: 'commitHash'),
                commitMessage: any(named: 'commitMessage'),
                branch: any(named: 'branch'),
                resumable: any(named: 'resumable'),
                archiveSize: any(named: 'archiveSize'),
              ),
            ).called(1);
          },
        );
      });
    });
  });

  group('Given authenticated and a project with a Dart SDK constraint '
      'in pubspec.yaml', () {
    late String testProjectDir;

    Future<void> deploy({List<String> withArguments = const []}) {
      clearInteractions(client.deploy);
      return cli.run([
        'deploy',
        '--no-await',
        '--skip-dart-pub-get',
        ...withArguments,
        '--project',
        BucketUploadDescription.projectId,
        '--project-dir',
        testProjectDir,
      ]);
    }

    setUp(() async {
      await d.dir('version_hierarchy_project', [
        d.file('pubspec.yaml', '''
name: version_hierarchy_project
environment:
  sdk: ${ProjectFactory.validSdkVersion}
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
'''),
      ]).create();
      testProjectDir = p.join(d.sandbox, 'version_hierarchy_project');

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
      ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
    });

    group('when deploying', () {
      setUp(() async {
        await deploy();
      });

      test('then the highest supported version within the pubspec sdk '
          'constraint is sent as the Dart version', () {
        verify(
          () => client.deploy.createUploadDescription(
            BucketUploadDescription.projectId,
            serverpodVersion: any(named: 'serverpodVersion'),
            dartVersion: '3.14.0',
            commitHash: any(named: 'commitHash'),
            commitMessage: any(named: 'commitMessage'),
            branch: any(named: 'branch'),
            resumable: any(named: 'resumable'),
            archiveSize: any(named: 'archiveSize'),
          ),
        ).called(1);
      });
    });

    group('and a dart entry in .tool-versions in the project directory', () {
      setUp(() async {
        await d.file('.tool-versions', 'dart 3.9.1\n').create(testProjectDir);
      });

      group('when deploying', () {
        setUp(() async {
          await deploy();
        });

        test(
          'then the .tool-versions minor line is sent as the Dart version',
          () {
            verify(
              () => client.deploy.createUploadDescription(
                BucketUploadDescription.projectId,
                serverpodVersion: any(named: 'serverpodVersion'),
                dartVersion: '3.9.0',
                commitHash: any(named: 'commitHash'),
                commitMessage: any(named: 'commitMessage'),
                branch: any(named: 'branch'),
                resumable: any(named: 'resumable'),
                archiveSize: any(named: 'archiveSize'),
              ),
            ).called(1);
          },
        );
      });

      group('and a dartSdk field in scloud.yaml', () {
        setUp(() async {
          await d
              .file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
  dartSdk: "3.10.5"
''')
              .create(testProjectDir);
        });

        group('when deploying', () {
          setUp(() async {
            await deploy();
          });

          test(
            'then the scloud.yaml minor line is sent as the Dart version',
            () {
              verify(
                () => client.deploy.createUploadDescription(
                  BucketUploadDescription.projectId,
                  serverpodVersion: any(named: 'serverpodVersion'),
                  dartVersion: '3.10.0',
                  commitHash: any(named: 'commitHash'),
                  commitMessage: any(named: 'commitMessage'),
                  branch: any(named: 'branch'),
                  resumable: any(named: 'resumable'),
                  archiveSize: any(named: 'archiveSize'),
                ),
              ).called(1);
            },
          );
        });

        group('when deploying with the --dart-version flag', () {
          setUp(() async {
            await deploy(withArguments: ['--dart-version', '3.11.0']);
          });

          test('then the flag version is sent as the Dart version', () {
            verify(
              () => client.deploy.createUploadDescription(
                BucketUploadDescription.projectId,
                serverpodVersion: any(named: 'serverpodVersion'),
                dartVersion: '3.11.0',
                commitHash: any(named: 'commitHash'),
                commitMessage: any(named: 'commitMessage'),
                branch: any(named: 'branch'),
                resumable: any(named: 'resumable'),
                archiveSize: any(named: 'archiveSize'),
              ),
            ).called(1);
          });
        });
      });
    });
  });

  group('Given authenticated and a workspace project with a dart entry '
      'in .tool-versions in the workspace root', () {
    late String testProjectDir;

    Future<void> deploy() {
      clearInteractions(client.deploy);
      return cli.run([
        'deploy',
        '--no-await',
        '--skip-dart-pub-get',
        '--project',
        BucketUploadDescription.projectId,
        '--project-dir',
        testProjectDir,
      ]);
    }

    setUp(() async {
      await d.dir('version_hierarchy_monorepo', [
        d.file('pubspec.yaml', '''
name: version_hierarchy_monorepo
environment:
  sdk: ${ProjectFactory.validSdkVersion}
workspace:
  - project_server
'''),
        d.file('.tool-versions', 'dart 3.12.0\n'),
        d.dir('.dart_tool', [
          d.file('package_graph.json', '''
{
  "roots": [
    "project_server"
  ],
  "packages": [
    {
      "name": "project_server",
      "version": "0.0.0",
      "dependencies": []
    }
  ],
  "configVersion": 1
}
'''),
        ]),
        d.dir('project_server', [
          d.file('pubspec.yaml', '''
name: project_server
environment:
  sdk: ${ProjectFactory.validSdkVersion}
resolution: workspace
dependencies:
  serverpod: ${ProjectFactory.validServerpodVersion}
'''),
        ]),
      ]).create();
      testProjectDir = p.join(
        d.sandbox,
        'version_hierarchy_monorepo',
        'project_server',
      );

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
      ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);
    });

    group('when deploying', () {
      setUp(() async {
        await deploy();
      });

      test('then the workspace root version is sent as the Dart version', () {
        verify(
          () => client.deploy.createUploadDescription(
            BucketUploadDescription.projectId,
            serverpodVersion: any(named: 'serverpodVersion'),
            dartVersion: '3.12.0',
            commitHash: any(named: 'commitHash'),
            commitMessage: any(named: 'commitMessage'),
            branch: any(named: 'branch'),
            resumable: any(named: 'resumable'),
            archiveSize: any(named: 'archiveSize'),
          ),
        ).called(1);
      });
    });

    group('and a dart entry in .tool-versions in the project directory', () {
      setUp(() async {
        await d.file('.tool-versions', 'dart 3.13.0\n').create(testProjectDir);
      });

      group('when deploying', () {
        setUp(() async {
          await deploy();
        });

        test(
          'then the project directory version is sent as the Dart version',
          () {
            verify(
              () => client.deploy.createUploadDescription(
                BucketUploadDescription.projectId,
                serverpodVersion: any(named: 'serverpodVersion'),
                dartVersion: '3.13.0',
                commitHash: any(named: 'commitHash'),
                commitMessage: any(named: 'commitMessage'),
                branch: any(named: 'branch'),
                resumable: any(named: 'resumable'),
                archiveSize: any(named: 'archiveSize'),
              ),
            ).called(1);
          },
        );
      });
    });
  });

  group('Given authenticated and a project with a pre-deploy script '
      'and an unsupported Dart SDK version in scloud.yaml', () {
    late String testProjectDir;
    late String zipOutputPath;
    late Future cliCommandFuture;

    setUp(() async {
      await ProjectFactory.serverpodServerDir(
        contents: [
          d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
  dartSdk: "3.20.0"
  scripts:
    pre_deploy:
      - echo "pre-deploy" > pre_deploy_output.txt
'''),
        ],
      ).create();
      testProjectDir = p.join(d.sandbox, ProjectFactory.defaultDirectoryName);
      zipOutputPath = p.join(d.sandbox, 'unsupported_project.zip');

      clearInteractions(client.deploy);
      cliCommandFuture = cli.run([
        'deploy',
        '--skip-dart-pub-get',
        '--output',
        zipOutputPath,
        '--project',
        BucketUploadDescription.projectId,
        '--project-dir',
        testProjectDir,
      ]);
    });

    test('then the command throws ErrorExitException.', () async {
      await expectLater(cliCommandFuture, throwsA(isA<ErrorExitException>()));
    });

    test('then the pre-deploy script has not run.', () async {
      await cliCommandFuture.catchError((_) {});

      final preDeployFile = File(
        p.join(testProjectDir, 'pre_deploy_output.txt'),
      );
      expect(preDeployFile.existsSync(), isFalse);
    });

    test('then no zip file was written.', () async {
      await cliCommandFuture.catchError((_) {});

      expect(File(zipOutputPath).existsSync(), isFalse);
    });

    test('then no upload description was requested.', () async {
      await cliCommandFuture.catchError((_) {});

      verifyNever(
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
      );
    });
  });

  group(
    'Given authenticated and a git repository with a committed project',
    () {
      late String testProjectDir;

      setUp(() async {
        await ProjectFactory.serverpodServerDir(
          contents: [
            d.file('scloud.yaml', '''
project:
  projectId: "${BucketUploadDescription.projectId}"
'''),
          ],
        ).create();
        testProjectDir = p.join(d.sandbox, ProjectFactory.defaultDirectoryName);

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
        ).thenAnswer((_) async => BucketUploadDescription.uploadDescription);

        when(
          () => client.status.tailDeployAttemptStatus(
            cloudCapsuleId: any(named: 'cloudCapsuleId'),
            attemptId: any(named: 'attemptId'),
          ),
        ).thenAnswer((_) => Stream.value(DeployAttemptStageBuilder().build()));

        await initGitRepo(testProjectDir);
        await gitCommitAll(testProjectDir, 'Initial commit');
      });

      group('when deploying through CLI', () {
        late Future cliCommandFuture;
        setUp(() async {
          clearInteractions(client.deploy);
          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
            '--skip-dart-pub-get',
          ]);
        });

        test(
          'then createUploadDescription receives the git commit metadata.',
          () async {
            await cliCommandFuture;

            verify(
              () => client.deploy.createUploadDescription(
                BucketUploadDescription.projectId,
                serverpodVersion: any(named: 'serverpodVersion'),
                dartVersion: any(named: 'dartVersion'),
                commitHash: any(named: 'commitHash', that: isNotNull),
                commitMessage: 'Initial commit',
                resumable: true,
                archiveSize: any(named: 'archiveSize'),
                branch: 'main',
              ),
            ).called(1);
          },
        );

        test('then no uncommitted changes warning is logged.', () async {
          await cliCommandFuture;

          expect(
            logger.warningCalls.where(
              (call) => call.message.contains('uncommitted changes'),
            ),
            isEmpty,
          );
        });
      });

      group('and an uncommitted file when deploying through CLI', () {
        late Future cliCommandFuture;
        setUp(() async {
          clearInteractions(client.deploy);
          await d
              .file('uncommitted.txt', 'work in progress')
              .create(testProjectDir);
          cliCommandFuture = cli.run([
            'deploy',
            '--project',
            BucketUploadDescription.projectId,
            '--project-dir',
            testProjectDir,
          ]);
        });

        test('then an uncommitted changes warning is logged.', () async {
          await cliCommandFuture;

          expect(
            logger.warningCalls.any(
              (call) => call.message.contains('uncommitted changes'),
            ),
            isTrue,
          );
        });

        test('then createUploadDescription still receives the last commit '
            'metadata.', () async {
          await cliCommandFuture;

          verify(
            () => client.deploy.createUploadDescription(
              BucketUploadDescription.projectId,
              serverpodVersion: any(named: 'serverpodVersion'),
              dartVersion: any(named: 'dartVersion'),
              commitHash: any(named: 'commitHash', that: isNotNull),
              commitMessage: 'Initial commit',
              resumable: true,
              archiveSize: any(named: 'archiveSize'),
              branch: 'main',
            ),
          ).called(1);
        });
      });
    },
    skip: isGitExecutableAvailable()
        ? null
        : 'Requires the git executable, which was not found on PATH.',
  );
}
