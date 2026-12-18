import 'dart:io';

import 'package:cli_tools/better_command_runner.dart';
import 'package:cli_tools/cli_tools.dart' show RawLogType;
import 'package:config/command.dart'
    show
        CommandContext,
        CommandLineRun,
        Middlewares,
        UsageOutputHandler,
        OutputSinks,
        CommandMiddleware,
        CommandRunMode,
        CompletionCommand,
        ContextValueNotFound,
        UsageSettings,
        UsageExceptionSettings,
        StandardUsageExceptionPrinter;
import 'package:config/config.dart';
import 'package:ground_control_client/ground_control_client.dart'
    show ConsoleRoutes;
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:serverpod_cloud_cli/command_logger/command_logger.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/auth/auth_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/auth/auth_login.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/builds/builds_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/custom_domain/custom_domain_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/db/db_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/deploy/deploy_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/deployments/deployments_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/launch/launch_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/log/log_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/me/me_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/password/password_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/project/project_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/app/app_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/status/status_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/top/top_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/storage/storage_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/variable/variable_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/version/version_command.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cli_auto_update.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cli_run_context_resolver.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cli_custom_build.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cli_updater.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cloud_cli_service_provider.dart';
import 'package:serverpod_cloud_cli/constants.dart';
import 'package:serverpod_cloud_cli/persistent_storage/resource_manager.dart';
import 'package:serverpod_cloud_cli/shared/base_command.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/cloud_cli_usage_exception.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';
import 'package:serverpod_cloud_cli/util/activation_checker.dart';
import 'package:serverpod_cloud_cli/util/cli_authentication_key_manager.dart';
import 'package:serverpod_cloud_cli/util/common.dart';
import 'package:serverpod_cloud_cli/util/output/command_output.dart';
import 'package:serverpod_cloud_cli/util/output/output.dart' show OutputFormat;
import 'package:serverpod_cloud_cli/util/pubspec_validator.dart';
import 'package:serverpod_cloud_cli/util/scloud_config/scloud_config.dart';
import 'package:serverpod_cloud_cli/util/scloud_version.dart';

import 'commands/admin/admin_command.dart';
import 'commands/settings/settings_command.dart';

/// The resolved context of a CLI run.
///
/// [command] is the space-separated command name path including subcommands
/// (e.g. `variable set`), or null when the run resolved no command.
/// [flags] holds the names of the flags and options passed on the command
/// line (e.g. `['--project']`), without their values.
/// Neither contains option values or positional arguments.
/// [cloudUserId] is the id of the logged in cloud user, or null when the
/// user is not logged in.
/// [baseCommand] is the invocation path the CLI was run through.
typedef CliRunContext = ({
  bool analyticsConsent,
  String? command,
  List<String> flags,
  String apiServerUrl,
  String? cloudUserId,
  BaseCommandInvocation baseCommand,
});

typedef OnRunContextResolved = void Function(CliRunContext context);

/// Reports an analytics event with its [properties].
///
/// [userAuthId] is the auth id of the logged in cloud user, or null when the
/// user is not logged in or the id is not stored.
typedef OnCloudAnalyticsEvent =
    void Function(
      String event,
      Map<String, dynamic> properties, {
      String? userAuthId,
    });

/// Reports an error for diagnostics.
typedef OnErrorReport =
    Future<void> Function(Object error, StackTrace stackTrace);

/// Represents the Serverpod Cloud CLI main command, its global options, and subcommands.
class CloudCliCommandRunner extends BetterCommandRunner<GlobalOption, void> {
  final Version version;
  final CommandLogger logger;

  /// If true, analytics will be not be suppressed for non-production usage.
  final bool _enableAnalyticsForAllEnvs;

  /// If true, the admin subcommands are enabled.
  final bool _adminUserMode;

  /// The invocation path the CLI was run through, as reported to telemetry.
  final BaseCommandInvocation _baseCommandInvocation;

  CloudCliCommandRunner._({
    required this.logger,
    required this.version,
    required String baseCommand,
    required bool enableAnalyticsForAllEnvs,
    required bool adminUserMode,
    super.onAnalyticsEvent,
    super.setLogLevel,
    super.prependMiddlewares,
  }) : _enableAnalyticsForAllEnvs = enableAnalyticsForAllEnvs,
       _adminUserMode = adminUserMode,
       _baseCommandInvocation = BaseCommandInvocation.from(baseCommand),
       super(
         baseCommand,
         'Manage your Serverpod Cloud projects',
         rootFooter:
             'See the full documentation at: https://docs.serverpod.dev/cloud',
         globalOptions: GlobalOption.values,
         usageOutput: UsageOutputHandler(
           sinks: OutputSinks(
             out: _LoggerStringSink(
               (message) => logger.info(message, type: const RawLogType()),
             ),
             err: _LoggerStringSink(
               (message) => logger.error(message, type: const RawLogType()),
             ),
           ),
           usageSettings: UsageSettings(usageLineLength: logger.wrapTextColumn),
           exceptionSettings: UsageExceptionSettings(
             exceptionPrinter: CloudUsageExceptionPrinter(),
           ),
         ),
       );

  /// The environment variable that overrides the base command name shown in
  /// user-facing text.
  ///
  /// It holds the literal display name, such as `serverpod cloud`, and is
  /// written by the wrapper that invokes this CLI under another name - above
  /// all the `serverpod cloud` command of the Serverpod framework. The value
  /// is used verbatim, and an unset or empty value means [defaultBaseCommand].
  static const baseCommandEnvName = 'SERVERPOD_CLOUD_BASE_COMMAND';

  static CloudCliCommandRunner create({
    required CommandLogger logger,
    Version? version,
    CloudCliServiceProvider? serviceProvider,
    OnCloudAnalyticsEvent? onAnalyticsEvent,
    OnRunContextResolved? onRunContextResolved,
    OnErrorReport? onErrorReport,
    bool enableAnalyticsForAllEnvs = false,
    bool? adminUserMode,
    CliUpdater? cliUpdater,
    CustomBuildVersionFetcher? customBuildVersionFetcher,
    Version? attemptedUpdateVersion,
    String? baseCommand,
  }) {
    adminUserMode ??=
        bool.tryParse(
          Platform.environment['SERVERPOD_CLOUD_ADMIN_USER_MODE'] ?? 'false',
          caseSensitive: false,
        ) ??
        false;

    baseCommand ??= Platform.environment[baseCommandEnvName];
    final resolvedBaseCommand = baseCommand == null || baseCommand.isEmpty
        ? defaultBaseCommand
        : baseCommand;
    final resolvedVersion = version ?? cliVersion;

    final middlewares = <CommandMiddleware<GlobalOption, void>>[];

    middlewares.add(
      Middlewares.onBeforeRun((context) {
        final gc = GlobalConfiguration.from(configuration: context.config);
        context.provider.store(gc);
        logger.configuration = gc;
      }),
    );

    final actualServiceProvider = serviceProvider ?? CloudCliServiceProvider();
    middlewares.add(
      Middlewares.withHooks(
        onRun: (context) {
          context.provider.store(actualServiceProvider);
          final lineIsInvalid = context.provider
              .fetch<CommandLineRun>()
              .isInvalid;
          if (!actualServiceProvider.initialized && !lineIsInvalid) {
            final gc = context.provider.fetch<GlobalConfiguration>();
            actualServiceProvider.initialize(
              globalConfiguration: gc,
              logger: logger,
            );
          }
          return context;
        },
        onFinally: (context) {
          context.provider.fetch<CloudCliServiceProvider>().shutdown();
        },
      ),
    );

    final runner = CloudCliCommandRunner._(
      logger: logger,
      version: resolvedVersion,
      baseCommand: resolvedBaseCommand,
      enableAnalyticsForAllEnvs: enableAnalyticsForAllEnvs,
      adminUserMode: adminUserMode,
      onAnalyticsEvent: onAnalyticsEvent == null
          ? null
          : _onAnalyticsEventCloudWrapper(
              BaseCommandInvocation.from(resolvedBaseCommand),
              onAnalyticsEvent,
            ),
      setLogLevel:
          ({
            String? commandName,
            required CommandRunnerLogLevel parsedLogLevel,
          }) => _configureLogLevel(
            logger: logger,
            parsedLogLevel: parsedLogLevel,
            commandName: commandName,
          ),
      prependMiddlewares: middlewares,
    );

    runner.addMiddleware(
      Middlewares.onBeforeRun((context) {
        final gc = context.provider.fetch<GlobalConfiguration>();
        final output = CommandOutput(format: gc.format, logger: logger);
        context.provider.store(output);
      }),
    );

    if (onRunContextResolved != null) {
      runner.addMiddleware(
        Middlewares.onBeforeRun((context) {
          if (context.runMode == CommandRunMode.completion) return;
          try {
            onRunContextResolved(runner._makeRunContext(context));
          } catch (e, stackTrace) {
            logger.debug('Failed to resolve the run context: $e\n$stackTrace');
          }
        }),
      );
    }

    final autoUpdate = CliAutoUpdate(
      logger: logger,
      currentVersion: resolvedVersion,
      updater: cliUpdater ?? const DartCliUpdater(),
      attemptedVersion: attemptedUpdateVersion ?? attemptedCliUpdateVersion(),
      customBuildVersionFetcher:
          customBuildVersionFetcher ?? fetchLatestCustomBuildVersion,
      onErrorReport: onErrorReport,
    );
    runner.addMiddleware((final next) {
      return (final context) async {
        if (_shallCheckForUpdate(context)) {
          final updatedAndReran = await autoUpdate.attempt(context);
          if (updatedAndReran) return;
        }
        return next(context);
      };
    });

    // Add commands (which may in turn have their own options and subcommands)
    runner.addCommands([
      VersionCommand(logger: logger),
      CloudAuthCommand(logger: logger),
      CloudMeCommand(logger: logger),
      CloudProjectCommand(logger: logger),
      CloudDeployCommand(logger: logger),
      CloudAppCommand(logger: logger),
      CloudVariableCommand(logger: logger),
      CloudCustomDomainCommand(logger: logger),
      CloudLogCommand(logger: logger),
      CloudStatusCommand(logger: logger),
      CloudTopCommand(logger: logger),
      CloudBuildCommand(logger: logger),
      CloudDeploymentsCommand(logger: logger, asOldAlias: true),
      CloudPasswordCommand(logger: logger),
      CloudDbCommand(logger: logger),
      CloudStorageCommand(logger: logger),
      CloudLaunchCommand(logger: logger),
      CloudSettingsCommand(logger: logger),
      if (adminUserMode) CloudAdminCommand(logger: logger, hidden: false),
    ]);

    return runner;
  }

  CliRunContext _makeRunContext(
    final CommandContext<GlobalOption, void> context,
  ) {
    final globalConfig = context.provider.fetch<GlobalConfiguration>();
    return (
      analyticsConsent: context.provider.fetch<AnalyticsEnabled>().enabled,
      command: CliRunContextResolver.commandPath(context),
      flags: CliRunContextResolver.commandFlags(context),
      apiServerUrl: globalConfig.apiServer,
      cloudUserId: CliRunContextResolver.fetchCloudUserId(
        globalConfig.scloudDir.path,
      ),
      baseCommand: _baseCommandInvocation,
    );
  }

  /// Sends the `serverpod_cli_signed_in` analytics event, provided the
  /// analytics are enabled and the auth id of the signed in user is stored.
  void sendSignedInAnalyticsEvent(final CommandContext context) {
    final analyticsConsent = context.provider.fetch<AnalyticsEnabled>().enabled;
    if (!analyticsConsent || _storedUserAuthId(context) == null) {
      return;
    }
    sendAnalyticsEvent(context, 'serverpod_cli_signed_in');
  }

  /// Stores the user auth id of the logged in user if it is missing from
  /// the stored user data.
  ///
  /// Never throws, so the backfill cannot break the command being run.
  Future<void> _backfillUserAuthId(
    final CommandContext<GlobalOption, void> context,
  ) async {
    try {
      final client = context.provider
          .fetch<CloudCliServiceProvider>()
          .cloudApiClient;
      if (await client.authKeyProvider?.isAuthenticated != true) {
        return;
      }
      final globalConfig = context.provider.fetch<GlobalConfiguration>();
      await AuthLoginCommands.backfillUserAuthId(
        cloudApiClient: client,
        localStoragePath: globalConfig.scloudDir.path,
        logger: logger,
      );
    } catch (e, stackTrace) {
      logger.debug('Failed to backfill the user auth id: $e\n$stackTrace');
    }
  }

  /// Returns the auth id of the logged in cloud user, or null if the user is
  /// not logged in or the id is not stored.
  ///
  /// Throws [ContextValueNotFound] when the global configuration is not stored
  /// on [context].
  static String? _storedUserAuthId(final CommandContext context) {
    final globalConfig = context.provider.fetch<GlobalConfiguration>();
    return CliRunContextResolver.fetchUserAuthId(globalConfig.scloudDir.path);
  }

  static OnAnalyticsEvent _onAnalyticsEventCloudWrapper(
    BaseCommandInvocation baseCommandInvocation,
    OnCloudAnalyticsEvent onCloudAnalyticsEvent,
  ) {
    return (context, event, properties) {
      final enrichedProperties = Map<String, dynamic>.from(properties);
      enrichedProperties['base_command'] = baseCommandInvocation.reportedName;

      final globalConfig = context?.provider.fetch<GlobalConfiguration>();
      final cloudUserId = globalConfig != null
          ? CliRunContextResolver.fetchCloudUserId(globalConfig.scloudDir.path)
          : null;
      if (cloudUserId != null) {
        enrichedProperties['cloud_user_id'] = cloudUserId;
      }

      final userAuthId = globalConfig != null
          ? CliRunContextResolver.fetchUserAuthId(globalConfig.scloudDir.path)
          : null;

      return onCloudAnalyticsEvent(
        event,
        enrichedProperties,
        userAuthId: userAuthId,
      );
    };
  }

  /// Whether the CLI shall look for an update before it runs the command line
  /// of [context].
  ///
  /// False for a completion request, for commands `completion` and `version`,
  /// and for the `--version` action option.
  static bool _shallCheckForUpdate(
    final CommandContext<GlobalOption, void> context,
  ) {
    if (context.runMode == CommandRunMode.completion) return false;
    final run = context.provider.fetch<CommandLineRun>();
    if (run.command is CompletionCommand) return false;
    if (run.command is VersionCommand) return false;
    if (run.actionOption is VersionOption) return false;
    return true;
  }

  @override
  Future<bool> determineAnalyticsSettings(
    final CommandContext<GlobalOption, void> context,
  ) async {
    final analyticsEnabled = await _resolveAnalyticsConsent(context);
    if (analyticsEnabled) {
      await _backfillUserAuthId(context);
    }
    return analyticsEnabled;
  }

  Future<bool> _resolveAnalyticsConsent(
    final CommandContext<GlobalOption, void> context,
  ) async {
    if (onAnalyticsEvent == null) return false;

    if (context.runMode == CommandRunMode.completion) return false;

    final analyticsOptionValue = context.config.optionalValue(
      GlobalOption.analytics,
    );
    if (analyticsOptionValue != null) {
      return analyticsOptionValue;
    }

    if (!_enableAnalyticsForAllEnvs && !_isTenantUser(context)) {
      return false;
    }

    final analyticsEnabled = await _getAnalyticsSetting(context);
    return analyticsEnabled;
  }

  Future<bool> _getAnalyticsSetting(
    final CommandContext<GlobalOption, void> context,
  ) async {
    final serviceProvider = context.provider.fetch<CloudCliServiceProvider>();
    final settings = serviceProvider.scloudSettings;
    final analyticsEnabled = await settings.enableAnalytics;
    if (analyticsEnabled != null) {
      return analyticsEnabled;
    }

    final globalConfiguration = context.provider.fetch<GlobalConfiguration>();
    if (globalConfiguration.nonInteractive) {
      return false;
    }

    final confirm = await logger.confirm(
      'Do you agree to sending command usage analytics to Serverpod?',
      defaultValue: true,
    );
    await settings.setEnableAnalytics(confirm);
    return confirm;
  }

  /// Returns true if the user likely is a production tenant user.
  bool _isTenantUser(final CommandContext<GlobalOption, void> context) {
    if (_adminUserMode) {
      return false;
    }
    if (!isActivatedFromPub()) {
      return false;
    }
    final globalConfiguration = context.provider.fetch<GlobalConfiguration>();
    if (globalConfiguration.apiServer != HostConstants.serverpodCloudApi) {
      return false;
    }
    return true;
  }

  /// Selects and verifies the project directory that is either specified by the
  /// global configuration of [context], or found near the current directory.
  ///
  /// Verifies that the directory is a valid Serverpod server directory
  /// using [isServerpodServerDirectory] and gives feedback to the user.
  ///
  /// [projectId] is the ID of the project the command acts on, if known.
  /// A found directory that was chosen among several server directories
  /// because only it has a project config file is rejected when [projectId]
  /// differs from the project ID in that file, since the user may then mean
  /// one of the other directories.
  ///
  /// Throws [ExitException] if no valid project directory could be determined.
  Directory verifiedProjectDirectory<O extends OptionDefinition>(
    CommandContext<O, void> context, {
    String? projectId,
  }) {
    const hint =
        "Move to the project's server directory or use the `--project-dir` option and try again.";

    final selection = _selectProjectDirectory(context);
    if (selection == null) {
      logger.error('No valid Serverpod server directory located.', hint: hint);
      throw ErrorExitException('No project directory selected.');
    }

    final resolvedAmbiguity = selection.resolvedAmbiguity;
    if (resolvedAmbiguity != null && projectId != null) {
      final configFilePath = _projectConfigFileIn(selection.path);
      final configProjectId = configFilePath == null
          ? null
          : ScloudConfigIO.readFromFile(configFilePath)?.projectId;
      if (configProjectId != projectId) {
        logger.error(
          '${resolvedAmbiguity.message}\n'
          'The project ID "$projectId" differs from the one in '
          '$configFilePath.',
          hint: hint,
        );
        throw ErrorExitException('The project directory is ambiguous.');
      }
    }

    final projectDirectory = Directory(selection.path);

    if (!isServerpodServerDirectory(projectDirectory)) {
      logProjectDirIsNotAServerpodServerDirectory(logger, selection.path);
      throw ErrorExitException(
        'The directory is not a Serverpod server directory.',
      );
    }

    return projectDirectory;
  }

  /// Selects the project directory: the one specified by the global
  /// configuration of [context], the directory of a specified project config
  /// file, or else the project directory found near the current
  /// directory. Returns null if none is specified or found.
  ///
  /// Does not verify that the directory exists and is a valid
  /// Serverpod server directory.
  /// See [isServerpodServerDirectory] for verification.
  _ProjectDirectorySelection? _selectProjectDirectory<
    O extends OptionDefinition
  >(CommandContext<O, void> context) {
    final globalConfiguration = context.provider.fetch<GlobalConfiguration>();

    final specifiedDir = globalConfiguration.projectDir;
    if (specifiedDir != null) {
      return (path: specifiedDir.path, resolvedAmbiguity: null);
    }

    final configFile = globalConfiguration.projectConfigFile;
    if (configFile != null &&
        globalConfiguration.valueSourceType(GlobalOption.projectConfigFile) !=
            ValueSourceType.custom) {
      return (path: configFile.parent.path, resolvedAmbiguity: null);
    }

    try {
      return _findProjectDirectory();
    } on AmbiguousSearchException catch (e) {
      logger.error(e.message);
      return null;
    }
  }

  static void _configureLogLevel({
    required CommandLogger logger,
    required CommandRunnerLogLevel parsedLogLevel,
    String? commandName,
  }) {
    var logLevel = LogLevel.info;

    if (parsedLogLevel == CommandRunnerLogLevel.verbose) {
      logLevel = LogLevel.debug;
    } else if (parsedLogLevel == CommandRunnerLogLevel.quiet) {
      logLevel = LogLevel.nothing;
    }

    logger.logLevel = logLevel;
  }
}

class CloudUsageExceptionPrinter extends StandardUsageExceptionPrinter {
  @override
  void printException(
    final UsageException exception, {
    required final UsageOutputHandler usageOutput,
    final CommandDefinition? fromCommand,
  }) {
    super.printException(
      exception,
      usageOutput: usageOutput,
      fromCommand: fromCommand,
    );

    if (exception is CloudCliUsageException) {
      if (exception.hint != null) {
        usageOutput.sinks.err.writeln('\n${exception.hint}');
      }
    }
  }
}

Directory _getDefaultStorageDir() {
  return ResourceManager.localCloudStorageDirectory;
}

class _LoggerStringSink implements StringSink {
  final void Function(String message) log;

  const _LoggerStringSink(this.log);

  @override
  void write(final Object? object) {
    log('$object');
  }

  @override
  void writeAll(final Iterable objects, [final String separator = '']) {
    log(objects.join(separator));
  }

  @override
  void writeln([final Object? object = '']) {
    log('$object\n');
  }

  @override
  void writeCharCode(final int charCode) {
    throw UnimplementedError('writeCharCode unsupported by $runtimeType');
  }
}

/// The global configuration options for the Serverpod Cloud CLI.
enum GlobalOption<V> implements OptionDefinition<V> {
  quiet(BetterCommandRunnerFlags.quietOption),
  verbose(BetterCommandRunnerFlags.verboseOption),

  analytics(
    FlagOption(
      argName: BetterCommandRunnerFlags.analytics,
      argAbbrev: BetterCommandRunnerFlags.analyticsAbbr,
      envName: 'SERVERPOD_CLOUD_COMMAND_ANALYTICS',
      negatable: true,
      helpText: 'Toggles if analytics data is sent.',
    ),
  ),

  version(VersionOption()),
  authToken(
    StringOption(
      argName: 'token',
      envName: 'SERVERPOD_CLOUD_TOKEN',
      helpText: 'The authentication token to use for the current command.',
    ),
  ),
  scloudDir(
    DirOption(
      argName: 'config-dir',
      envName: 'SERVERPOD_CLOUD_DIR',
      helpText:
          'Override the directory path where Serverpod Cloud cache/authentication files are stored.',
      fromDefault: _getDefaultStorageDir,
      defaultValueHelp: '~/.serverpod/cloud/',
    ),
  ),
  projectDir(
    DirOption(
      argName: 'project-dir',
      argAbbrev: 'd',
      envName: 'SERVERPOD_CLOUD_PROJECT_DIR',
      helpText: 'The path to the Serverpod Cloud project server directory.',
      // (no general default value since significant whether explicitly specified)
      mode: PathExistMode.mustExist,
    ),
  ),
  projectConfigFile(
    FileOption(
      argName: 'project-config-file',
      envName: 'SERVERPOD_CLOUD_PROJECT_CONFIG_FILE',
      fromCustom: _projectConfigFileFinder,
      helpText:
          'The path to the Serverpod Cloud project configuration file (defaults to <server-package>/scloud.yaml)',
    ),
  ),
  connectionTimeout(
    DurationOption(
      argName: 'timeout',
      envName: 'SERVERPOD_CLOUD_CONNECTION_TIMEOUT',
      defaultsTo: Duration(seconds: 60),
      helpText:
          'The timeout for connections to the Serverpod Cloud API, '
          'and for an upload that makes no progress.',
    ),
  ),
  skipConfirmation(
    FlagOption(
      argName: 'yes',
      helpText: 'Automatically accept confirmation prompts.',
      negatable: false,
      defaultsTo: false,
    ),
  ),
  nonInteractive(
    FlagOption(
      argName: 'non-interactive',
      helpText:
          'Never wait for user input, fail with an error instead.'
          ' For use in non-interactive environments such as CI.'
          ' Combine with --yes to accept confirmation prompts.',
      negatable: false,
      defaultsTo: false,
    ),
  ),
  format(
    EnumOption<OutputFormat>(
      argName: 'format',
      envName: 'SERVERPOD_CLOUD_FORMAT',
      enumParser: EnumParser(OutputFormat.values),
      defaultsTo: OutputFormat.text,
      helpText: 'Selects the command output format.',
    ),
  ),
  autoCliUpgrade(
    FlagOption(
      argName: 'auto-cli-upgrade',
      helpText:
          'Automatically update the CLI when a newer version is available.',
      defaultsTo: true,
      negatable: true,
    ),
  ),

  // Developer options and flags
  projectConfigContent(
    StringOption(
      argName: 'project-config-content',
      envName: 'SERVERPOD_CLOUD_PROJECT_CONFIG_CONTENT',
      helpText: 'Override the scloud project configuration with a YAML string.',
      hide: true,
    ),
  ),
  apiServer(
    StringOption(
      argName: 'api-url',
      envName: 'SERVERPOD_CLOUD_API_SERVER_URL',
      helpText: 'The URL to the Serverpod Cloud api server.',
      hide: true,
      defaultsTo: HostConstants.serverpodCloudApi,
    ),
  ),
  browserOpt(
    FlagOption(
      argName: 'browser',
      helpText: 'Allow CLI to open browser for logging in.',
      defaultsTo: true,
      negatable: true,
      hide: true,
    ),
  ),
  warnBillingOverdue(
    FlagOption(
      argName: 'warn-billing-overdue',
      helpText: 'Enable / disable warning if the account has overdue payments.',
      defaultsTo: true,
      negatable: true,
      hide: true,
    ),
  ),
  breakingVersionCheck(
    FlagOption(
      argName: 'breaking-version-check',
      helpText: 'Enable / disable error if the CLI version is not the latest.',
      defaultsTo: true,
      negatable: true,
      hide: true,
    ),
  ),
  exitOnUpdated(
    FlagOption(
      argName: 'exit-on-updated',
      envName: 'SERVERPOD_CLOUD_EXIT_ON_UPDATED',
      helpText:
          'Exit with code '
          '${ExitCodeConstants.scloudUpdatedRerunRequired} after updating the '
          'CLI instead of rerunning the command.',
      defaultsTo: false,
      negatable: false,
      hide: true,
    ),
  ),
  consoleServer(
    StringOption(
      argName: 'console-url',
      envName: 'SERVERPOD_CLOUD_CONSOLE_SERVER_URL',
      helpText: 'The URL to the Serverpod Cloud console server.',
      hide: true,
      defaultsTo: HostConstants.serverpodCloudConsole,
    ),
  ),
  signInPath(
    StringOption(
      argName: 'sign-in-path',
      helpText: 'The path to the sign-in endpoint on the server.',
      hide: true,
      defaultsTo: ConsoleRoutes.login,
    ),
  ),
  referrer(
    StringOption(
      argName: 'referrer',
      envName: 'SERVERPOD_CLOUD_REFERRER',
      helpText:
          'The app that runs the CLI, such as appStudio. The console records '
          'it as the referrer of a sign-up or sign-in.',
      hide: true,
    ),
  );

  const GlobalOption(this.option);

  @override
  final ConfigOptionBase<V> option;
}

/// Finds the project config file in the project directory: the specified
/// one, or else the project directory found near the current
/// directory.
///
/// The file is only looked for in the project directory itself, so that the
/// config file of another project nearby is never used.
File? _projectConfigFileFinder(Configuration cfg) {
  final String? projectDir;
  final specifiedDir = cfg.optionalValue(GlobalOption.projectDir);
  if (specifiedDir != null) {
    projectDir = specifiedDir.path;
  } else {
    try {
      projectDir = _findProjectDirectory()?.path;
    } on AmbiguousSearchException catch (_) {
      return null;
    }
  }
  if (projectDir == null) {
    return null;
  }

  final path = _projectConfigFileIn(projectDir);
  return path != null ? File(path) : null;
}

/// A selected project directory.
///
/// `resolvedAmbiguity` is set when the directory was found among several
/// Serverpod server directories, and was chosen because only it has a
/// project config file.
typedef _ProjectDirectorySelection = ({
  String path,
  AmbiguousSearchException? resolvedAmbiguity,
});

/// Finds the project directory near the current directory.
///
/// A Serverpod server directory in or below the current directory takes
/// precedence. When there is none, the directory of a project config file in
/// or below the current directory is used. When there is none of either,
/// the server directory is searched for below the parent directories.
/// See [_findServerDirectory].
///
/// Returns null if no project directory is found.
/// Throws [AmbiguousSearchException] if several are found and they cannot be
/// told apart.
_ProjectDirectorySelection? _findProjectDirectory() {
  final serverDirInCurrentDir = _findServerDirectory(searchLevelsUp: 0);
  if (serverDirInCurrentDir != null) {
    return serverDirInCurrentDir;
  }

  final configFilePath = scloudFileFinder(
    fileBaseName: ProjectConfigFileConstants.fileBaseName,
    supportedExtensions: _projectConfigFileExtensions,
    searchLevelsUp: 0,
  )(null);
  if (configFilePath != null) {
    return (path: p.dirname(configFilePath), resolvedAmbiguity: null);
  }

  return _findServerDirectory(searchLevelsUp: 2);
}

/// Finds the Serverpod server directory from the current directory,
/// searching [searchLevelsUp] parent directories.
/// See [scloudFileFinder] for the search.
///
/// When a search step finds several server directories and exactly one of
/// them has a project config file, that directory is returned.
///
/// Returns null if no server directory is found.
/// Throws [AmbiguousSearchException] if several are found and they cannot be
/// told apart this way.
_ProjectDirectorySelection? _findServerDirectory({
  required int searchLevelsUp,
}) {
  final finder = scloudFileFinder(
    fileBaseName: 'pubspec',
    supportedExtensions: ['yaml', 'yml'],
    searchLevelsUp: searchLevelsUp,
    fileContentCondition: (filePath) =>
        isServerpodServerPackage(File(filePath)),
  );
  try {
    final pubspecPath = finder(null);
    if (pubspecPath == null) {
      return null;
    }
    return (path: p.dirname(pubspecPath), resolvedAmbiguity: null);
  } on AmbiguousSearchException catch (e) {
    final dirsWithConfigFile = e.matches
        .map(p.dirname)
        .where((dir) => _projectConfigFileIn(dir) != null)
        .toList();
    if (dirsWithConfigFile.length != 1) {
      rethrow;
    }
    return (path: dirsWithConfigFile.single, resolvedAmbiguity: e);
  }
}

const _projectConfigFileExtensions = ['yaml', 'yml', 'json'];

/// Returns the path of the project config file in [directory],
/// or null if it has none.
///
/// Throws [AmbiguousSearchException] if [directory] has several.
String? _projectConfigFileIn(String directory) {
  final paths = _projectConfigFileExtensions
      .map(
        (ext) => p.join(
          directory,
          '${ProjectConfigFileConstants.fileBaseName}.$ext',
        ),
      )
      .where((path) => File(path).existsSync())
      .toList();
  if (paths.length > 1) {
    throw AmbiguousSearchException(paths);
  }
  return paths.singleOrNull;
}

/// The current global configuration values for the Serverpod Cloud CLI.
typedef GlobalConfiguration = Configuration<GlobalOption>;

extension GlobalConfigurationOptions on Configuration<GlobalOption> {
  bool get quiet => value(GlobalOption.quiet);

  bool get browser => value(GlobalOption.browserOpt);

  bool get verbose => value(GlobalOption.verbose);

  bool? get analytics => optionalValue(GlobalOption.analytics);

  Directory get scloudDir => value(GlobalOption.scloudDir);

  Directory? get projectDir => optionalValue(GlobalOption.projectDir);

  File? get projectConfigFile => optionalValue(GlobalOption.projectConfigFile);

  String? get projectConfigContent =>
      optionalValue(GlobalOption.projectConfigContent);

  Duration get connectionTimeout => value(GlobalOption.connectionTimeout);

  String get apiServer => value(GlobalOption.apiServer);

  String get consoleServer => value(GlobalOption.consoleServer);

  String get signInPath => value(GlobalOption.signInPath);

  /// The app that runs the CLI, as the console names it, when set.
  String? get referrer => optionalValue(GlobalOption.referrer);

  bool get skipConfirmation => value(GlobalOption.skipConfirmation);

  bool get nonInteractive => value(GlobalOption.nonInteractive);

  OutputFormat get format => value(GlobalOption.format);

  bool get warnBillingOverdue => value(GlobalOption.warnBillingOverdue);

  bool get autoCliUpgrade => value(GlobalOption.autoCliUpgrade);

  bool get breakingVersionCheck => value(GlobalOption.breakingVersionCheck);

  bool get exitOnUpdated => value(GlobalOption.exitOnUpdated);

  String? get authToken => optionalValue(GlobalOption.authToken);
}
