import 'package:cli_tools/better_command_runner.dart';
import 'package:cli_tools/logger.dart' show TextLogType;
import 'package:config/command.dart' show Command, CommandContext;
import 'package:config/config.dart';
import 'package:ground_control_client/ground_control_client.dart' show Client;
import 'package:serverpod_cloud_cli/command_logger/command_logger.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command_runner.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/auth/auth_login.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/billing_commands.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/cloud_cli_usage_exception.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/non_interactive_exceptions.dart';
import 'package:serverpod_cloud_cli/shared/helpers/common_exceptions_handler.dart'
    show commonClientExceptionExit, processCommonClientExceptions;
import 'package:serverpod_cloud_cli/util/cli_authentication_key_manager.dart';
import 'package:serverpod_cloud_cli/util/scloud_config/scloud_config_broker.dart'
    show scloudCliConfigBroker;

import 'helpers/cloud_cli_service_provider.dart' show CloudCliServiceProvider;
import 'ui/ui.dart';

abstract class CloudCliCommand<O extends OptionDefinition>
    extends BetterCommand<O, void> {
  final CommandLogger logger;

  /// Whether the command requires the user to be logged in.
  /// The default is true, subclasses can override to false.
  final bool requireLogin = true;

  /// Whether to warn the user if their account is not in good standing.
  /// The default is true, subclasses can override to false.
  final bool warnIfBillingOverdue = true;

  /// Whether the command is interactive by design and cannot run in
  /// `--non-interactive` mode. The default is false, subclasses can override
  /// to true.
  bool get interactiveOnly => false;

  /// The non-interactive alternative shown when an [interactiveOnly] command
  /// is refused in `--non-interactive` mode.
  String? get nonInteractiveHint => null;

  CloudCliCommand({required this.logger, super.options});

  /// Gets the top parent command for this command.
  Command get _topCommand {
    Command command = this;
    while (command.hasParent) {
      if (command.parent case final Command par) {
        command = par;
      } else {
        return command;
      }
    }
    return command;
  }

  static const String commandDocBaseUrl =
      'https://docs.serverpod.dev/cloud/reference/cli/commands/';

  @override
  String? get usageFooter =>
      '''${usageExamples ?? ''}
See the full documentation at: $commandDocBaseUrl${_topCommand.name}
''';

  /// Commands can override this getter to add examples to the usage help text.
  String? get usageExamples => null;

  /// Gets the command runner [CloudCliCommandRunner].
  @override
  CloudCliCommandRunner get runner => super.runner as CloudCliCommandRunner;

  /// The base command name the CLI was invoked under, e.g. `scloud`.
  ///
  /// Valid once the command has been added to the command runner.
  String get baseCommand => runner.executableName;

  /// Runs this command. Subclasses should instead override [runWithOutput].
  ///
  /// The command options are resolved before the login is required, so a
  /// usage error is reported without starting a login.
  @override
  Future<void> run(final CommandContext<O, void> context) async {
    try {
      await runWithContext(context);
    } on FailureException catch (e, stackTrace) {
      _processFailureException(e, stackTrace);
    } on UsageException catch (_) {
      rethrow;
    } on ExitException catch (_) {
      rethrow;
    } on Exception catch (e, stackTrace) {
      processCommonClientExceptions(logger, baseCommand, e, stackTrace);
      logger.error(
        'Error when running command `$name`',
        exception: e,
        stackTrace: stackTrace,
      );
      throw UnexpectedErrorExitException(e.toString(), e, stackTrace);
    }
  }

  /// Process a [FailureException] by displaying relevant messages to the user
  /// and throw an [ErrorExitException].
  Never _processFailureException(FailureException e, StackTrace stackTrace) {
    final nested = e.nestedException;
    if (nested != null) {
      processCommonClientExceptions(
        logger,
        baseCommand,
        nested,
        e.nestedStackTrace ?? stackTrace,
      );
    }

    if (e.errors.isNotEmpty) {
      logger.error(
        e.errors.join('\n'),
        hint: e.hint,
        exception: nested,
        stackTrace: e.nestedStackTrace,
      );
    } else if (e.hint case final String hint) {
      logger.log(hint, level: LogLevel.info, type: TextLogType.hint);
    }

    if (nested != null) {
      throw UnexpectedErrorExitException(e.reason, nested, e.nestedStackTrace);
    }
    throw ErrorExitException(e.reason, null, e.nestedStackTrace);
  }

  @override
  ConfigurationBroker? configBroker(
    final CommandContext<OptionDefinition, void>? prevContext,
  ) {
    if (prevContext == null) {
      throw StateError('prevContext should not be null in CloudCliCommand');
    }
    if (prevContext.root().config case final GlobalConfiguration globalConfig) {
      return scloudCliConfigBroker(globalConfig: globalConfig, logger: logger);
    }
    throw StateError('The root configuration is not a GlobalConfiguration.');
  }

  /// Runs this command with prepared configuration (options).
  ///
  /// Refuses an [interactiveOnly] command in `--non-interactive` mode,
  /// requires the login if [requireLogin] is set, then delegates to
  /// [runWithOutput] with the command output stored on [context].
  /// Subclasses should override [runWithOutput].
  ///
  /// Throws [CloudCliUsageException] if the command is [interactiveOnly] and
  /// `--non-interactive` is set.
  Future<void> runWithContext(CommandContext<O, void> context) async {
    if (interactiveOnly && context.globalConfiguration.nonInteractive) {
      throw CloudCliUsageException(
        'Interactive commands cannot run with "--non-interactive".',
        this,
        hint: nonInteractiveHint,
      );
    }

    await _requireLogin(context);

    final output = context.commandOutput;
    await runWithOutput(context, output);
  }

  /// Logs in if the command requires it and there is no active session,
  /// and warns if the billing is overdue.
  ///
  /// Throws [NotLoggedInException] in `--non-interactive` mode instead of
  /// starting the interactive login.
  Future<void> _requireLogin(CommandContext<O, void> context) async {
    final isAuthenticated = await isLoggedIn(context);

    if (requireLogin && !isAuthenticated) {
      await logIn(context);
    }

    if (isAuthenticated &&
        warnIfBillingOverdue &&
        context.globalConfiguration.warnBillingOverdue) {
      await BillingCommands.warnIfOverdue(
        logger: logger,
        billing: context.cloudApiClient.billing,
      );
    }
  }

  /// Whether the user of the command run in [context] has an active login.
  Future<bool> isLoggedIn(CommandContext<O, void> context) async {
    final client = context.cloudApiClient;
    return await client.authKeyProvider?.isAuthenticated == true;
  }

  /// Logs in through the console in the browser and stores the login.
  ///
  /// The login uses the global configuration and the API client of [context].
  /// When [selectProject] is true, the console also lets the user select or
  /// create a project after logging in.
  ///
  /// Returns the id of the project selected in the console, or `null` if no
  /// project was selected.
  ///
  /// Throws [NotLoggedInException] in `--non-interactive` mode instead of
  /// starting the interactive login.
  Future<String?> logIn(
    CommandContext<O, void> context, {
    bool selectProject = false,
  }) async {
    final globalConfiguration = context.globalConfiguration;
    if (globalConfiguration.nonInteractive) {
      throw NotLoggedInException(baseCommand: baseCommand);
    }

    final selectedProjectId = await AuthLoginCommands.login(
      logger: logger,
      scloudDir: globalConfiguration.scloudDir,
      consoleServer: globalConfiguration.consoleServer,
      openBrowser: globalConfiguration.browser,
      cloudApiClient: context.cloudApiClient,
      persistent: true,
      signInPath: globalConfiguration.signInPath,
      selectProject: selectProject,
      referrer: globalConfiguration.referrer,
    );
    runner.sendSignedInAnalyticsEvent(context);
    return selectedProjectId;
  }

  /// Runs this command with the prepared [context] and [output].
  ///
  /// Subclasses should override this method.
  Future<void> runWithOutput(
    CommandContext<O, void> context,
    CommandOutput output,
  ) async {
    throw UnimplementedError(
      'CLI command $name has not implemented runWithOutput.',
    );
  }

  /// Confirms with the user whether to continue with the action.
  ///
  /// Skips the prompt when [context] has confirmation disabled.
  /// Throws a [UserAbortException] if the user does not confirm.
  /// Throws a [CloudCliUsageException] if the configured format and interaction
  /// mode is not supported.
  Future<void> confirmToContinue(
    CommandContext<O, void> context,
    CommandOutput output, {
    required String message,
    bool? defaultValue,
  }) async {
    if (context.globalConfiguration.skipConfirmation == true) {
      return;
    }

    if (output.format.isStructured) {
      throw CloudCliUsageException(
        'Interactive UI is not supported with structured format "${output.format.name}".',
        this,
        hint: 'Use "--yes" with "--format json|yaml" for interactive commands.',
      );
    }

    final confirmed = await output.renderInteractive(
      ui: ConfirmationWidget(message, defaultValue: defaultValue),
    );
    if (!confirmed) {
      throw UserAbortException();
    }
  }

  Future<OutputContext> renderCommand<T extends Object>(
    CommandOutput output, {
    required Operation<T> operation,
    required OutputWidget textOutputUi,
    OutputWidget? jsonOutputUi,
    OutputWidget? yamlOutputUi,
    OutputWidget? fallbackErrorUi,
  }) async {
    final exceptionHandlingUi = CommonClientExceptionsWidget(
      baseCommand: baseCommand,
      elseWidget: ExceptionHandlingWidget<FailureException>(
        errorWidgetMaker: (e) => FailureExceptionWidget(e),
        elseWidget: fallbackErrorUi,
      ),
    );

    final ui = <T>[] is List<Stream>
        ? CommandWidget.stream(
            textOutputUi: textOutputUi,
            jsonOutputUi: jsonOutputUi,
            yamlOutputUi: yamlOutputUi,
            textErrorUi: exceptionHandlingUi,
          )
        : CommandWidget.text(
            textOutputUi: textOutputUi,
            jsonOutputUi: jsonOutputUi,
            yamlOutputUi: yamlOutputUi,
            textErrorUi: exceptionHandlingUi,
          );

    final context = await output.render(operation: operation, ui: ui);

    // Re-throw exceptions as appropriate so that Sentry reporting and process exit
    // are performed.
    final qe = context.find<QualifiedException>();
    if (qe != null) {
      if (qe.exception case final FailureException f) {
        final nested = f.nestedException;
        if (nested != null) {
          throw UnexpectedErrorExitException(
            f.reason,
            nested,
            f.nestedStackTrace,
          );
        }
        throw ErrorExitException(f.reason, null, f.nestedStackTrace);
      }
      final exitException = commonClientExceptionExit(
        qe.exception,
        qe.stackTrace,
      );
      if (exitException != null) {
        throw exitException;
      }
      Error.throwWithStackTrace(qe.exception, qe.stackTrace);
    }

    return context;
  }
}

class FailureExceptionWidget extends OutputWidget {
  final FailureException exception;

  const FailureExceptionWidget(this.exception);

  @override
  OutputWidget build(OutputContext context) {
    return TextErrorOutputWidget(
      exception,
      message: exception.errors.join('\n'),
      hint: exception.hint,
      exception: exception.nestedException,
      stackTrace: exception.nestedStackTrace,
    );
  }
}

/// Service provider, API client, and global configuration for a command run.
extension GlobalContextExtension<O extends OptionDefinition, T>
    on CommandContext<O, T> {
  /// The [CloudCliCommandRunner] this command run belongs to.
  CloudCliCommandRunner get runner {
    if (root().command case final CloudCliCommandRunner runner) return runner;
    throw StateError('The root command is not a CloudCliCommandRunner.');
  }

  /// The service provider for this command run.
  CloudCliServiceProvider get serviceProvider =>
      provider.fetch<CloudCliServiceProvider>();

  /// The Ground Control client for this command run.
  Client get cloudApiClient => serviceProvider.cloudApiClient;

  /// The Ground Control client for this command run, or null when the run
  /// has no initialized service provider.
  Client? get maybeCloudApiClient {
    final serviceProvider = provider.maybeFetch<CloudCliServiceProvider>();
    if (serviceProvider == null || !serviceProvider.initialized) {
      return null;
    }
    return serviceProvider.cloudApiClient;
  }

  /// The global configuration for this command run.
  GlobalConfiguration get globalConfiguration =>
      provider.fetch<GlobalConfiguration>();

  /// The command output for this run, in the global `--format`.
  CommandOutput get commandOutput => provider.fetch<CommandOutput>();
}
