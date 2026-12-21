/// Prints markdown showing the outputs of the main scloud subcommands.
///
/// Invokes [CloudCliCommandRunner] in-process with a mocked API client, the
/// same way as the CLI integration tests. No backend or child process is used.
/// Interactive commands `launch` and `auth login` are omitted, as is
/// `status deployment show` with `--await`.
///
/// Usage, from `packages/serverpod_cloud_cli`:
///
/// ```sh
/// dart run scloud_book/print_command_outputs.dart
/// dart run scloud_book/print_command_outputs.dart --format json
/// dart run scloud_book/print_command_outputs.dart --format yaml
/// dart run scloud_book/print_command_outputs.dart --format csv
/// ```
library;

import 'dart:io';

import 'package:cli_tools/cli_tools.dart';
import 'package:ground_control_client_mock/ground_control_client_mock.dart';
import 'package:serverpod_cloud_cli/command_logger/command_logger.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command_runner.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cloud_cli_service_provider.dart';
import 'package:serverpod_cloud_cli/persistent_storage/models/serverpod_cloud_auth_data.dart';
import 'package:serverpod_cloud_cli/persistent_storage/resource_manager.dart';
import 'package:serverpod_cloud_cli/shared/base_command.dart';
import 'package:serverpod_cloud_cli/util/output/output.dart' show OutputFormat;
import 'package:serverpod_cloud_cli/util/scloud_version.dart';

import '../test_utils/mock_file_downloader.dart';
import '../test_utils/recording_file_uploader.dart';
import '../test_utils/render_command_ui.dart';
import 'stub_cloud_client.dart';

const _projectId = 'my-project';
const _uploadId = '3f2b0c4e-1d5a-4b8e-9c7f-2a6d8e1b4c90';

class _Scenario {
  const _Scenario(this.heading, this.args);

  final String heading;
  final List<String> args;
}

const _scenarios = [
  _Scenario('version', ['version']),
  _Scenario('settings list', ['settings', 'list']),
  _Scenario('settings set', ['settings', 'set', 'analytics', 'false']),
  _Scenario('settings unset', ['settings', 'unset', 'analytics']),
  _Scenario('settings set', ['settings', 'set', 'projectContext', _projectId]),
  _Scenario('settings unset', ['settings', 'unset', 'projectContext']),
  _Scenario('me', ['me']),
  _Scenario('auth list', ['auth', 'list']),
  _Scenario('auth list', ['auth', 'list', '--utc']),
  _Scenario('auth create-token', ['auth', 'create-token']),
  _Scenario('auth revoke-token', ['auth', 'revoke-token', 'tid-2']),
  _Scenario('auth logout', ['auth', 'logout']),
  _Scenario('project list', ['project', 'list']),
  _Scenario('project list', ['project', 'list', '--all']),
  _Scenario('project show', ['project', 'show', _projectId]),
  _Scenario('project show', ['project', 'show', _projectId, '--utc']),
  _Scenario('project create', ['project', 'create', _projectId, '--enable-db']),
  _Scenario('project link', ['project', 'link', _projectId]),
  _Scenario('project delete', ['project', 'delete', _projectId]),
  _Scenario('project user list', [
    'project',
    'user',
    'list',
    '--project',
    _projectId,
  ]),
  _Scenario('project user invite', [
    'project',
    'user',
    'invite',
    'user@example.com',
    '--project',
    _projectId,
  ]),
  _Scenario('project user revoke', [
    'project',
    'user',
    'revoke',
    'user@example.com',
    '--project',
    _projectId,
  ]),
  _Scenario('deploy --restart', [
    'deploy',
    '--restart',
    '--project',
    _projectId,
  ]),
  _Scenario('variable list', ['variable', 'list', '--project', _projectId]),
  _Scenario('variable set', [
    'variable',
    'set',
    'LOG_LEVEL',
    'debug',
    '--project',
    _projectId,
  ]),
  _Scenario('variable set', [
    'variable',
    'set',
    '--secret',
    'API_KEY',
    'sk-example',
    '--project',
    _projectId,
  ]),
  _Scenario('variable unset', [
    'variable',
    'unset',
    'LOG_LEVEL',
    '--project',
    _projectId,
  ]),
  _Scenario('password list', ['password', 'list', '--project', _projectId]),
  _Scenario('password set', [
    'password',
    'set',
    'database',
    'secret-value',
    '--project',
    _projectId,
  ]),
  _Scenario('password unset', [
    'password',
    'unset',
    'database',
    '--project',
    _projectId,
  ]),
  _Scenario('domain list', ['domain', 'list', '--project', _projectId]),
  _Scenario('domain attach', [
    'domain',
    'attach',
    'example.com',
    'api',
    '--project',
    _projectId,
  ]),
  _Scenario('domain detach', [
    'domain',
    'detach',
    'api.example.com',
    '--project',
    _projectId,
  ]),
  _Scenario('domain verify', [
    'domain',
    'verify',
    'api.example.com',
    '--project',
    _projectId,
  ]),
  _Scenario('log', ['log', '--project', _projectId]),
  _Scenario('log', ['log', '--project', _projectId, '--utc']),
  _Scenario('log', ['log', '--project', _projectId, '--tail']),
  _Scenario('log', ['log', '--project', _projectId, '--tail', '--utc']),
  _Scenario('status live', ['status', 'live', '--project', _projectId]),
  _Scenario('status live', [
    'status',
    'live',
    '--project',
    _projectId,
    '--utc',
  ]),
  _Scenario('status deployment list', [
    'status',
    'deployment',
    'list',
    '--project',
    _projectId,
  ]),
  _Scenario('status deployment show', [
    'status',
    'deployment',
    'show',
    '--no-await',
    '--project',
    _projectId,
  ]),
  _Scenario('status deployment show', [
    'status',
    'deployment',
    'show',
    '--no-await',
    '--output-overall-status',
    '--project',
    _projectId,
  ]),
  _Scenario('status deployment log', [
    'status',
    'deployment',
    'log',
    '--project',
    _projectId,
  ]),
  _Scenario('build log', ['build', 'log', '--project', _projectId]),
  _Scenario('build secret list', [
    'build',
    'secret',
    'list',
    '--project',
    _projectId,
  ]),
  _Scenario('build secret set', [
    'build',
    'secret',
    'set',
    'SECRET_1',
    'secret-value',
    '--project',
    _projectId,
  ]),
  _Scenario('build secret unset', [
    'build',
    'secret',
    'unset',
    'SECRET_1',
    '--project',
    _projectId,
  ]),
  _Scenario('db connection', ['db', 'connection', '--project', _projectId]),
  _Scenario('db user create', [
    'db',
    'user',
    'create',
    'wernher',
    '--project',
    _projectId,
  ]),
  _Scenario('db user list', ['db', 'user', 'list', '--project', _projectId]),
  _Scenario('db user list', [
    'db',
    'user',
    'list',
    '--project',
    _projectId,
    '--utc',
  ]),
  _Scenario('db user reset-password', [
    'db',
    'user',
    'reset-password',
    'wernher',
    '--project',
    _projectId,
  ]),
  _Scenario('db user delete', [
    'db',
    'user',
    'delete',
    'wernher',
    '--project',
    _projectId,
  ]),
  _Scenario('db wipe', ['db', 'wipe', '--project', _projectId]),
  _Scenario('db backup list', [
    'db',
    'backup',
    'list',
    '--project',
    _projectId,
  ]),
  _Scenario('db backup list', [
    'db',
    'backup',
    'list',
    '--project',
    _projectId,
    '--utc',
  ]),
  _Scenario('db backup create', [
    'db',
    'backup',
    'create',
    '--project',
    _projectId,
  ]),
  _Scenario('db backup delete', [
    'db',
    'backup',
    'delete',
    'snap-1',
    '--project',
    _projectId,
  ]),
  _Scenario('db backup restore', [
    'db',
    'backup',
    'restore',
    'snap-1',
    '--project',
    _projectId,
  ]),
  _Scenario('db schedule show', [
    'db',
    'schedule',
    'show',
    '--project',
    _projectId,
  ]),
  _Scenario('db schedule set', [
    'db',
    'schedule',
    'set',
    '--frequency',
    'weekly',
    '--day',
    '2',
    '--hour',
    '4',
    '--project',
    _projectId,
  ]),
  _Scenario('db schedule unset', [
    'db',
    'schedule',
    'unset',
    '--project',
    _projectId,
  ]),
  _Scenario('app list', ['app', 'list', '--project', _projectId]),
  _Scenario('app list', [
    'app',
    'list',
    '--project',
    _projectId,
    '--platforms',
    'ios',
  ]),
  _Scenario('app list', [
    'app',
    'list',
    '--project',
    _projectId,
    '--platforms',
    'ios,android',
  ]),
  _Scenario('app setup', [
    'app',
    'setup',
    '--project',
    _projectId,
    '--app-dir',
    '../app',
  ]),
  _Scenario('app doctor', [
    'app',
    'doctor',
    '--project',
    _projectId,
    '--app-dir',
    '../app',
  ]),
  _Scenario('app status', ['app', 'status', '--project', _projectId]),
  _Scenario('app log', [
    'app',
    'log',
    _uploadId,
    '--platform',
    'ios',
    '--project',
    _projectId,
  ]),
  _Scenario('storage list', ['storage', 'list', '--project', _projectId]),
  _Scenario('storage create', [
    'storage',
    'create',
    'user-uploads',
    '--project',
    _projectId,
  ]),
  _Scenario('storage delete', [
    'storage',
    'delete',
    'user-uploads',
    '--project',
    _projectId,
  ]),
  _Scenario('storage file list', [
    'storage',
    'file',
    'list',
    'public',
    '--project',
    _projectId,
  ]),
  _Scenario('storage file list', [
    'storage',
    'file',
    'list',
    'public',
    '--project',
    _projectId,
    '--utc',
  ]),
  _Scenario('storage file list', [
    'storage',
    'file',
    'list',
    'public',
    '--project',
    _projectId,
    '--tree',
  ]),
  _Scenario('storage file upload', [
    'storage',
    'file',
    'upload',
    'public',
    'avatar.png',
    '--project',
    _projectId,
  ]),
  _Scenario('storage file download', [
    'storage',
    'file',
    'download',
    'public',
    'docs/report.pdf',
    '--project',
    _projectId,
  ]),
  _Scenario('storage file delete', [
    'storage',
    'file',
    'delete',
    'public',
    'docs/report.pdf',
    '--project',
    _projectId,
  ]),
  _Scenario('admin list-users', ['admin', 'list-users']),
  _Scenario('admin list-users', ['admin', 'list-users', '--include-archived']),
  _Scenario('admin invite-user', ['admin', 'invite-user', 'user@example.com']),
  _Scenario('admin user attach', [
    'admin',
    'user',
    'attach',
    'my-project',
    'user@example.com',
  ]),
  _Scenario('admin user detach', [
    'admin',
    'user',
    'detach',
    'my-project',
    'user@example.com',
  ]),
  _Scenario('admin user status', [
    'admin',
    'user',
    'status',
    'user@example.com',
  ]),
  _Scenario('admin project list', ['admin', 'project', 'list']),
  _Scenario('admin project status', ['admin', 'project', 'status', _projectId]),
  _Scenario('admin project delete', ['admin', 'project', 'delete', _projectId]),
  _Scenario('admin project suspend', [
    'admin',
    'project',
    'suspend',
    _projectId,
  ]),
  _Scenario('admin project reactivate', [
    'admin',
    'project',
    'reactivate',
    _projectId,
  ]),
  _Scenario('admin project change-owner', [
    'admin',
    'project',
    'change-owner',
    _projectId,
    'user@example.com',
  ]),
  _Scenario('admin project update-plan', [
    'admin',
    'project',
    'update-plan',
    _projectId,
    'growth',
  ]),
  _Scenario('admin project reprocure-subscription', [
    'admin',
    'project',
    'reprocure-subscription',
    _projectId,
    'starter',
  ]),
  _Scenario('admin project set-grant', [
    'admin',
    'project',
    'set-grant',
    _projectId,
    'databaseBackups',
    '--amount',
    '1',
  ]),
  _Scenario('admin product list-procured', [
    'admin',
    'product',
    'list-procured',
    'user@example.com',
  ]),
  _Scenario('admin product procure-plan', [
    'admin',
    'product',
    'procure-plan',
    'user@example.com',
    'starter',
  ]),
  _Scenario('admin product cancel-plan', [
    'admin',
    'product',
    'cancel-plan',
    'user@example.com',
    '--project',
    _projectId,
  ]),
  _Scenario('admin plan list', ['admin', 'plan', 'list']),
  _Scenario('admin plan update', ['admin', 'plan', 'update', 'starter']),
  _Scenario('admin billing reissue', [
    'admin',
    'billing',
    'reissue',
    '--invoice-id',
    'inv_1',
  ]),
  _Scenario('admin billing record-payment-failed', [
    'admin',
    'billing',
    'record-payment-failed',
    '--invoice-id',
    'inv_1',
  ]),
  _Scenario('admin billing set-usage-spend-caps --dry-run', [
    'admin',
    'billing',
    'set-usage-spend-caps',
    '--dry-run',
  ]),
  _Scenario('admin voucher create', [
    'admin',
    'voucher',
    'create',
    'SHIPIT60',
    '--name',
    'Ship it',
    '--amount',
    '60',
    '--pays-for',
    'starterFee,growthFee',
    '--credit-lifetime-days',
    '95',
  ]),
  _Scenario('admin voucher list', ['admin', 'voucher', 'list']),
  _Scenario('admin voucher list', [
    'admin',
    'voucher',
    'list',
    '--include-archived',
  ]),
  _Scenario('admin voucher archive', ['admin', 'voucher', 'archive', 'OLD']),
  _Scenario('admin redeploy', ['admin', 'redeploy', _projectId]),
  _Scenario('admin test-push', ['admin', 'test-push', 'test']),
  _Scenario('admin backfill-analytics', ['admin', 'backfill-analytics']),
  _Scenario('admin record-subscription-ends', [
    'admin',
    'record-subscription-ends',
  ]),
];

Future<void> main(final List<String> args) async {
  final format = _parseFormat(args);
  final workDir = Directory.systemTemp.createTempSync('scloud-output-');
  final configDir = Directory('${workDir.path}/config')..createSync();
  final projectDir = Directory('${workDir.path}/server')..createSync();
  final appDir = Directory('${workDir.path}/app')..createSync();

  try {
    await _prepareConfigDir(configDir);
    _prepareProjectDir(projectDir);
    _prepareAppDir(appDir);
    await _printOutputs(
      configDir: configDir,
      projectDir: projectDir,
      format: format,
    );
  } finally {
    if (workDir.existsSync()) {
      workDir.deleteSync(recursive: true);
    }
  }
}

OutputFormat _parseFormat(final List<String> args) {
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--format') {
      if (i + 1 >= args.length) {
        stderr.writeln(
          'Missing value for --format. Use ${OutputFormat.values.map((final f) => f.name).join('|')}.',
        );
        exit(64);
      }
      final value = args[i + 1];
      for (final format in OutputFormat.values) {
        if (format.name == value) {
          return format;
        }
      }
      stderr.writeln(
        'Unknown format "$value". Use ${OutputFormat.values.map((final f) => f.name).join('|')}.',
      );
      exit(64);
    }
  }
  return OutputFormat.text;
}

void _prepareProjectDir(final Directory projectDir) {
  File('${projectDir.path}/pubspec.yaml').writeAsStringSync('''
name: my_project_server
environment:
  sdk: ^3.8.0
dependencies:
  serverpod: ^2.3.0
''');
  File('${projectDir.path}/avatar.png').writeAsBytesSync(const [0x89, 0x50]);
}

/// Writes a Flutter app whose Android and iOS setup pass the checks of
/// `app setup` and `app doctor`, and that requests no Flutter version,
/// which is a warning.
void _prepareAppDir(final Directory appDir) {
  File('${appDir.path}/pubspec.yaml').writeAsStringSync('''
name: acme_flutter
environment:
  sdk: ^3.8.0
dependencies:
  flutter:
    sdk: flutter
''');
  File('${appDir.path}/pubspec.lock').writeAsStringSync('''
packages:
  flutter:
    dependency: "direct main"
    description: flutter
    source: sdk
    version: "0.0.0"
sdks:
  dart: ">=3.8.0 <4.0.0"
''');
  Directory('${appDir.path}/android/app').createSync(recursive: true);
  File('${appDir.path}/android/app/build.gradle.kts').writeAsStringSync("""
val isServerpodCloudBuild = System.getenv("SERVERPOD_APP_BUILD") != null

android {
    defaultConfig {
        applicationId = "com.acme.app"
    }
    signingConfigs {
        if (isServerpodCloudBuild) {
            create("release") {
                storeFile = file(System.getenv("ANDROID_KEYSTORE_PATH"))
                storePassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("ANDROID_KEY_ALIAS")
                keyPassword = System.getenv("ANDROID_KEY_PASSWORD")
            }
        }
    }
    buildTypes {
        release {
            signingConfig = if (isServerpodCloudBuild) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}
""");
  Directory('${appDir.path}/ios/Runner.xcodeproj').createSync(recursive: true);
  File('${appDir.path}/ios/Runner.xcodeproj/project.pbxproj').writeAsStringSync(
    """
		97C147071CF9000F007C117D /* Release */ = {
			buildSettings = {
				INFOPLIST_FILE = Runner/Info.plist;
				PRODUCT_BUNDLE_IDENTIFIER = com.acme.app;
			};
		};
""",
  );
  Directory('${appDir.path}/ios/Runner').createSync();
  File('${appDir.path}/ios/Runner/Info.plist').writeAsStringSync("""
<plist version="1.0">
<dict>
	<key>CFBundleDisplayName</key>
	<string>Acme</string>
	<key>ITSAppUsesNonExemptEncryption</key>
	<false/>
</dict>
</plist>
""");
  Directory('${appDir.path}/lib').createSync();
  File('${appDir.path}/lib/main.dart').writeAsStringSync('void main() {}\n');
}

Future<void> _prepareConfigDir(final Directory configDir) async {
  final logger = CommandLogger.create();
  await ResourceManager.storeServerpodCloudAuthData(
    authData: ServerpodCloudAuthData('test-token'),
    localStoragePath: configDir.path,
  );
  await ResourceManager.storeLatestCliVersion(
    cliVersionData: PackageVersionData(
      cliVersion,
      DateTime.now().add(const Duration(days: 1)),
    ),
    logger: logger,
    localStoragePath: configDir.path,
  );
}

Future<void> _printOutputs({
  required final Directory configDir,
  required final Directory projectDir,
  required final OutputFormat format,
}) async {
  final logger = CommandLogger.create();
  final client = ClientMock(
    authKeyProvider: InMemoryKeyManager.authenticated(),
  );
  stubCloudClient(client, projectId: _projectId);
  final downloader = MockFileDownloader(bytes: const [0x25, 0x50, 0x44, 0x46]);
  final cli = CloudCliCommandRunner.create(
    logger: logger,
    serviceProvider: CloudCliServiceProvider(
      apiClientFactory: (final _) => client,
      fileUploaderFactory: RecordingFileUploader().factory,
      fileDownloaderFactory: downloader.factory,
      localFlutterVersionReader: (final _, final _) async => null,
    ),
    adminUserMode: true,
    baseCommand: defaultBaseCommand,
  );

  final previousCwd = Directory.current;
  Directory.current = projectDir;
  try {
    await _printScenarioOutputs(
      cli: cli,
      configDir: configDir,
      projectDir: projectDir,
      format: format,
    );
  } finally {
    Directory.current = previousCwd;
  }
}

Future<void> _printScenarioOutputs({
  required final CloudCliCommandRunner cli,
  required final Directory configDir,
  required final Directory projectDir,
  required final OutputFormat format,
}) async {
  String? lastHeading;
  for (final scenario in _scenarios) {
    if (lastHeading != scenario.heading) {
      if (lastHeading != null) {
        stdout.writeln();
      }
      stdout.writeln('## ${scenario.heading}');
      lastHeading = scenario.heading;
    }

    final captured = await _runScenario(
      cli: cli,
      configDir: configDir,
      projectDir: projectDir,
      format: format,
      args: scenario.args,
    );

    if (scenario.heading == 'auth logout' ||
        scenario.heading == 'auth revoke-token') {
      await ResourceManager.storeServerpodCloudAuthData(
        authData: ServerpodCloudAuthData('test-token'),
        localStoragePath: configDir.path,
      );
    }

    stdout.writeln();
    stdout.writeln('```');
    stdout.writeln(_displayedCommand(scenario.args, format: format));
    if (captured.isNotEmpty) {
      stdout.write(captured);
      if (!captured.endsWith('\n')) {
        stdout.writeln();
      }
    }
    stdout.writeln('```');
  }
}

Future<String> _runScenario({
  required final CloudCliCommandRunner cli,
  required final Directory configDir,
  required final Directory projectDir,
  required final OutputFormat format,
  required final List<String> args,
}) async {
  final runArgs = [
    '--config-dir',
    configDir.path,
    '--project-dir',
    projectDir.path,
    '--no-warn-billing-overdue',
    '--no-breaking-version-check',
    ..._visibleGlobalFlags(format),
    ...args,
  ];

  final io = await captureStdio(() async {
    try {
      await cli.run(runArgs);
    } on Object catch (error) {
      stderr.writeln(error);
    }
  });

  final buffer = StringBuffer();
  if (io.stdout.isNotEmpty) {
    buffer.write(io.stdout);
  }
  if (io.stderr.isNotEmpty) {
    if (buffer.isNotEmpty && !buffer.toString().endsWith('\n')) {
      buffer.writeln();
    }
    buffer.write(io.stderr);
  }
  return buffer.toString();
}

String _displayedCommand(
  final List<String> args, {
  required final OutputFormat format,
}) {
  return '\$ $defaultBaseCommand ${[..._visibleGlobalFlags(format), ...args].join(' ')}';
}

List<String> _visibleGlobalFlags(final OutputFormat format) {
  return [
    if (format != OutputFormat.text) ...['--format', format.name],
    '--yes',
  ];
}
