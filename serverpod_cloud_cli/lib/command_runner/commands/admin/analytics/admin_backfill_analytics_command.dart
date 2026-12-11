import 'package:config/command.dart' show CommandContext;
import 'package:config/config.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/admin/analytics/analytics_backfill_ops.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/admin/analytics/analytics_backfill_ui.dart';
import 'package:serverpod_cloud_cli/util/output/output.dart' show CommandOutput;

class AdminBackfillAnalyticsCommand extends CloudCliCommand {
  @override
  final name = 'backfill-analytics';

  @override
  final description =
      'Send the analytics events from before Serverpod Cloud reported them '
      'live, calling the server until it is done, and print each call.';

  AdminBackfillAnalyticsCommand({required super.logger});

  @override
  Future<void> runWithOutput(
    final CommandContext<OptionDefinition, void> context,
    final CommandOutput output,
  ) async {
    await renderCommand(
      output,
      operation: () async =>
          AnalyticsBackfillOperations.backfillAnalyticsEvents(
            context.cloudApiClient,
          ),
      textOutputUi: const AnalyticsBackfillTextUi(),
    );
  }
}
