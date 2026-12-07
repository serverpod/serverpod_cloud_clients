@Tags(['concurrency_one']) // due to current directory manipulation
library;

import 'dart:async';
import 'dart:convert';

import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';
import 'package:test_descriptor/test_descriptor.dart' as d;
import 'package:test/test.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cloud_cli_service_provider.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command_runner.dart';
import 'package:ground_control_client/ground_control_client.dart';
import 'package:ground_control_client/ground_control_client_test_tools.dart';
import 'package:ground_control_client_mock/ground_control_client_mock.dart';

import 'package:yaml_codec/yaml_codec.dart';

import '../../../test_utils/command_logger_matchers.dart';
import '../../../test_utils/project_factory.dart';
import '../../../test_utils/push_current_dir.dart';
import '../../../test_utils/test_command_logger.dart';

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
  );

  const projectId = 'projectId';

  tearDown(() {
    logger.clear();
    clearInteractions(client.plans);
    clearInteractions(client.projects);
    clearInteractions(client.billing);
    clearInteractions(client.database);
  });

  group('Given authenticated', () {
    setUp(() async {
      when(
        () => client.projects.createProject(
          cloudProjectId: any(named: 'cloudProjectId'),
          projectProductName: any(named: 'projectProductName'),
          underSubscriptionId: any(named: 'underSubscriptionId'),
          source: any(named: 'source'),
        ),
      ).thenAnswer(
        (invocation) async => Future.value(
          ProjectBuilder()
              .withCloudProjectId(invocation.namedArguments[#cloudProjectId])
              .build(),
        ),
      );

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
        () => client.plans.listSubscriptions(),
      ).thenAnswer((invocation) async => Future.value([]));

      when(
        () => client.plans.procurePlan(
          planProductName: any(named: 'planProductName'),
        ),
      ).thenAnswer((invocation) async => Future.value(Uuid().v4obj()));

      when(() => client.billing.readOwner()).thenAnswer(
        (_) async => OwnerBuilder()
            .withBillingInfo(BillingInfoBuilder().withPrivateUser().build())
            .build(),
      );

      when(
        () => client.billing.ownerIsInGoodStanding(),
      ).thenAnswer((_) async => true);

      when(
        () => client.database.enableDatabase(
          cloudCapsuleId: any(named: 'cloudCapsuleId'),
        ),
      ).thenAnswer((_) async {});
    });

    group('and inside a serverpod directory', () {
      late String serverDir;

      setUp(() async {
        await ProjectFactory.serverpodServerDir(
          withDirectoryName: 'server_dir',
        ).create();
        serverDir = p.join(d.sandbox, 'server_dir');
        pushCurrentDirectory(serverDir);
      });

      group('when calling create and declining new project cost acceptance', () {
        late Future commandResult;
        setUp(() async {
          logger.answerNextConfirmWith(
            false, // decline new project cost acceptance
          );

          commandResult = cli.run([
            'project',
            'create',
            projectId,
            '--no-enable-db',
          ]);
        });

        test('then command completes successfully', () async {
          await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
        });

        test('then logs confirmation question', () async {
          await commandResult.catchError((_) {});

          expect(logger.confirmCalls, hasLength(1));
          expect(
            logger.confirmCalls.single,
            equalsConfirmCall(
              message:
                  'Depending on your subscription, a new project may incur additional costs. Continue?',
              defaultValue: true,
            ),
          );
        });
      });

      group('without scloud.yaml file when calling create', () {
        late Future commandResult;
        setUp(() async {
          logger.answerNextConfirmWith(
            true, // accept new project cost acceptance
          );

          commandResult = cli.run([
            'project',
            'create',
            projectId,
            '--no-enable-db',
          ]);
        });

        test('then command completes successfully', () async {
          await expectLater(commandResult, completes);
        });

        test('then logs confirmation question', () async {
          await commandResult.catchError((_) {});

          expect(logger.confirmCalls, hasLength(1));
          expect(
            logger.confirmCalls.single,
            equalsConfirmCall(
              message:
                  'Depending on your subscription, a new project may incur additional costs. Continue?',
              defaultValue: true,
            ),
          );
        });

        test('then logs success message', () async {
          await commandResult;

          expect(logger.successCalls, hasLength(1));
          expect(
            logger.successCalls.single,
            equalsSuccessCall(
              message: "Serverpod Cloud project created.",
              newParagraph: true,
            ),
          );
        });
      });

      group(
        'without scloud.yaml file when calling create with --format json',
        () {
          late Future commandResult;
          setUp(() async {
            commandResult = cli.run([
              'project',
              'create',
              projectId,
              '--no-enable-db',
              '--yes',
              '--format',
              'json',
            ]);
          });

          test('then emits a JSON object with the project id', () async {
            await commandResult;

            expect(logger.initCalls, isEmpty);
            expect(logger.lineCalls, isEmpty);
            expect(logger.rawCalls, hasLength(1));
            expect(jsonDecode(logger.rawCalls.single.content), {
              'projectId': projectId,
            });
          });
        },
      );

      group(
        'without scloud.yaml file when calling create with --format yaml',
        () {
          late Future commandResult;
          setUp(() async {
            commandResult = cli.run([
              'project',
              'create',
              projectId,
              '--no-enable-db',
              '--yes',
              '--format',
              'yaml',
            ]);
          });

          test('then emits a YAML object with the project id', () async {
            await commandResult;

            expect(logger.initCalls, isEmpty);
            expect(logger.lineCalls, isEmpty);
            expect(logger.rawCalls, hasLength(1));
            final payload = yamlDecode(logger.rawCalls.single.content) as Map;
            expect(payload['projectId'], projectId);
          });
        },
      );

      group(
        'without scloud.yaml file when calling create with --enable-db and --format json',
        () {
          late Future commandResult;
          setUp(() async {
            commandResult = cli.run([
              'project',
              'create',
              projectId,
              '--enable-db',
              '--yes',
              '--format',
              'json',
            ]);
          });

          test('then emits a single JSON object with the project id', () async {
            await commandResult;

            expect(logger.initCalls, isEmpty);
            expect(logger.lineCalls, isEmpty);
            expect(logger.rawCalls, hasLength(1));
            expect(jsonDecode(logger.rawCalls.single.content), {
              'projectId': projectId,
            });
          });

          test('then enableDatabase is invoked for the project', () async {
            await commandResult;

            verify(
              () => client.database.enableDatabase(cloudCapsuleId: projectId),
            ).called(1);
          });

          test('then the project is created with the CLI as source', () async {
            await commandResult;

            verify(
              () => client.projects.createProject(
                cloudProjectId: projectId,
                projectProductName: any(named: 'projectProductName'),
                underSubscriptionId: any(named: 'underSubscriptionId'),
                source: ProjectCreationSource.cli,
              ),
            ).called(1);
          });
        },
      );

      group(
        'without scloud.yaml file when calling create with --enable-db and --format yaml',
        () {
          late Future commandResult;
          setUp(() async {
            commandResult = cli.run([
              'project',
              'create',
              projectId,
              '--enable-db',
              '--yes',
              '--format',
              'yaml',
            ]);
          });

          test('then emits a single YAML object with the project id', () async {
            await commandResult;

            expect(logger.initCalls, isEmpty);
            expect(logger.lineCalls, isEmpty);
            expect(logger.rawCalls, hasLength(1));
            final payload = yamlDecode(logger.rawCalls.single.content) as Map;
            expect(payload['projectId'], projectId);
          });
        },
      );

      group(
        'and the project id is already taken when calling create with --yes and --format json',
        () {
          late Future commandResult;

          setUp(() async {
            when(
              () => client.projects.createProject(
                cloudProjectId: any(named: 'cloudProjectId'),
                projectProductName: any(named: 'projectProductName'),
                underSubscriptionId: any(named: 'underSubscriptionId'),
                source: any(named: 'source'),
              ),
            ).thenThrow(
              DuplicateEntryException(
                message:
                    'A project with the specified project id already exists.',
              ),
            );

            commandResult = cli.run([
              'project',
              'create',
              projectId,
              '--no-enable-db',
              '--yes',
              '--format',
              'json',
            ]);
          });

          test('then throws exception', () async {
            await expectLater(
              commandResult,
              throwsA(isA<ErrorExitException>()),
            );
          });

          test('then emits a JSON error for the duplicate project', () async {
            try {
              await commandResult;
            } catch (_) {}

            expect(logger.lineCalls, isEmpty);
            expect(logger.rawCalls, isEmpty);
            expect(logger.errorCalls, isNotEmpty);
            final payload = jsonDecode(logger.errorCalls.single.message);
            expect(payload, contains('Request to create a new project failed'));
            expect(
              payload,
              contains(
                'A project with the specified project id already exists.',
              ),
            );
          });
        },
      );

      group(
        'and the project id is already taken when calling create with --yes and --format yaml',
        () {
          late Future commandResult;

          setUp(() async {
            when(
              () => client.projects.createProject(
                cloudProjectId: any(named: 'cloudProjectId'),
                projectProductName: any(named: 'projectProductName'),
                underSubscriptionId: any(named: 'underSubscriptionId'),
                source: any(named: 'source'),
              ),
            ).thenThrow(
              DuplicateEntryException(
                message:
                    'A project with the specified project id already exists.',
              ),
            );

            commandResult = cli.run([
              'project',
              'create',
              projectId,
              '--no-enable-db',
              '--yes',
              '--format',
              'yaml',
            ]);
          });

          test('then throws exception', () async {
            await expectLater(
              commandResult,
              throwsA(isA<ErrorExitException>()),
            );
          });

          test('then emits a YAML error for the duplicate project', () async {
            try {
              await commandResult;
            } catch (_) {}

            expect(logger.lineCalls, isEmpty);
            expect(logger.rawCalls, isEmpty);
            expect(logger.errorCalls, isNotEmpty);
            expect(
              logger.errorCalls.single.message,
              contains('Request to create a new project failed'),
            );
            expect(
              logger.errorCalls.single.message,
              contains(
                'A project with the specified project id already exists.',
              ),
            );
          });
        },
      );

      group('with existing scloud.yaml file when calling create', () {
        late Future commandResult;
        setUp(() async {
          await d.dir(serverDir, [
            ProjectFactory.serverpodServerPubspec(),
            d.file('scloud.yaml', '''
project:
  projectId: "otherProjectId"
'''),
          ]).create();

          logger.answerNextConfirmWith(
            true, // accept new project cost acceptance
          );
          commandResult = cli.run([
            'project',
            'create',
            projectId,
            '--no-enable-db',
          ]);
        });

        test('then command completes successfully', () async {
          await expectLater(commandResult, completes);
        });

        test('then logs success message', () async {
          await commandResult;

          expect(logger.successCalls, hasLength(1));
          expect(
            logger.successCalls.single,
            equalsSuccessCall(
              message: "Serverpod Cloud project created.",
              newParagraph: true,
            ),
          );
        });
      });

      group('and an existing subscription that is a legacy plan', () {
        setUp(() async {
          logger.answerNextConfirmWith(true);

          when(() => client.plans.listSubscriptions()).thenAnswer(
            (_) async => [
              SubscriptionInfoBuilder()
                  .withPlanProductId('early-access:0')
                  .withSubscriptionId(Uuid().v4obj())
                  .build(),
            ],
          );
        });

        test('when calling create without specifying the plan'
            ' then no plan is procured', () async {
          await cli.run(['project', 'create', projectId, '--no-enable-db']);

          expect(logger.infoCalls, hasLength(1));
          expect(
            logger.infoCalls.single,
            equalsInfoCall(message: 'On plan: Early Access'),
          );
        });

        test('when calling create with --plan "growth"'
            ' then the growth plan is procured', () async {
          await cli.run([
            'project',
            'create',
            projectId,
            '--plan',
            'growth',
            '--no-enable-db',
          ]);

          expect(logger.infoCalls, hasLength(1));
          expect(
            logger.infoCalls.single,
            equalsInfoCall(message: 'On plan: growth'),
          );
        });
      });

      group('and an existing subscription that is not a legacy plan', () {
        setUp(() async {
          logger.answerNextConfirmWith(true);

          when(() => client.plans.listSubscriptions()).thenAnswer(
            (_) async => [
              SubscriptionInfoBuilder()
                  .withPlanProductId('growth:0')
                  .withSubscriptionId(Uuid().v4obj())
                  .build(),
            ],
          );
        });

        test('when calling create without specifying the plan'
            ' then the starter plan is procured', () async {
          await cli.run(['project', 'create', projectId, '--no-enable-db']);

          expect(logger.infoCalls, hasLength(1));
          expect(
            logger.infoCalls.single,
            equalsInfoCall(message: 'On plan: starter'),
          );
        });

        test('when calling create with --plan "growth"'
            ' then the growth plan is procured', () async {
          await cli.run([
            'project',
            'create',
            projectId,
            '--plan',
            'growth',
            '--no-enable-db',
          ]);

          expect(logger.infoCalls, hasLength(1));
          expect(
            logger.infoCalls.single,
            equalsInfoCall(message: 'On plan: growth'),
          );
        });
      });

      group('and no existing subscription', () {
        setUp(() async {
          logger.answerNextConfirmWith(true);

          when(
            () => client.plans.listSubscriptions(),
          ).thenAnswer((_) async => []);
        });

        test('when calling create without specifying the plan'
            ' then the starter plan is procured', () async {
          await cli.run(['project', 'create', projectId, '--no-enable-db']);

          expect(logger.infoCalls, hasLength(1));
          expect(
            logger.infoCalls.single,
            equalsInfoCall(message: 'On plan: starter'),
          );
        });

        test('when calling create with --plan "growth"'
            ' then the growth plan is procured', () async {
          await cli.run([
            'project',
            'create',
            projectId,
            '--plan',
            'growth',
            '--no-enable-db',
          ]);

          expect(logger.infoCalls, hasLength(1));
          expect(
            logger.infoCalls.single,
            equalsInfoCall(message: 'On plan: growth'),
          );
        });
      });

      group('when calling create with --enable-db', () {
        setUp(() async {
          logger.answerNextConfirmWith(true);
        });

        test('then enableDatabase is invoked for the project', () async {
          await cli.run(['project', 'create', projectId, '--enable-db']);

          verify(
            () => client.database.enableDatabase(cloudCapsuleId: projectId),
          ).called(1);
        });
      });
    });

    group(
      'and inside a dart (but not Serverpod) directory when calling create',
      () {
        late Future commandResult;

        setUp(() async {
          await d.dir('dart_dir', [
            d.file('pubspec.yaml', '''
name: my_own_server
dependencies:
  test: 1.0
'''),
          ]).create();
          final dartDir = p.absolute(d.sandbox, 'dart_dir');
          pushCurrentDirectory(dartDir);

          logger.answerNextConfirmWith(
            true, // accept new project cost acceptance
          );
          commandResult = cli.run([
            'project',
            'create',
            projectId,
            '--no-enable-db',
          ]);
        });

        test('then command completes successfully', () async {
          await expectLater(commandResult, completes);
        });

        test('then logs success message', () async {
          await commandResult;

          expect(logger.successCalls, hasLength(1));
          expect(
            logger.successCalls.single,
            equalsSuccessCall(
              message: "Serverpod Cloud project created.",
              newParagraph: true,
            ),
          );
        });
      },
    );

    group('and in a non-dart directory when calling create', () {
      late Future commandResult;

      setUp(() async {
        await d.dir('other_dir').create();
        final otherDir = p.absolute(d.sandbox, 'other_dir');
        pushCurrentDirectory(otherDir);

        logger.answerNextConfirmWith(
          true, // accept new project cost acceptance
        );
        commandResult = cli.run([
          'project',
          'create',
          projectId,
          '--no-enable-db',
        ]);
      });

      test('then command completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then logs success message', () async {
        await commandResult;

        expect(logger.successCalls, hasLength(1));
        expect(
          logger.successCalls.single,
          equalsSuccessCall(
            message: "Serverpod Cloud project created.",
            newParagraph: true,
          ),
        );
      });
    });

    group('and in a directory 3 levels up from a serverpod directory', () {
      late Future commandResult;

      setUp(() async {
        await d.dir('grandparent_dir', [
          d.dir('parent_dir', [
            d.dir('server_dir', [ProjectFactory.serverpodServerPubspec()]),
          ]),
        ]).create();
        pushCurrentDirectory(d.sandbox);
      });

      group('when calling create', () {
        setUp(() async {
          logger.answerNextConfirmWith(
            true, // accept new project cost acceptance
          );
          commandResult = cli.run([
            'project',
            'create',
            projectId,
            '--no-enable-db',
          ]);
        });

        test('then command completes successfully', () async {
          await expectLater(commandResult, completes);
        });

        test('then logs success message', () async {
          await commandResult;

          expect(logger.successCalls, hasLength(1));
          expect(
            logger.successCalls.single,
            equalsSuccessCall(
              message: "Serverpod Cloud project created.",
              newParagraph: true,
            ),
          );
        });
      });
    });
  });
}
