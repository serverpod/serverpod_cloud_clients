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
      'live, and send again the ones reported without their owner group. '
      'Calls the server until it is done and prints each call. Stops when '
      'another backfill is running or the server asks to wait: run it again '
      'when that has passed.';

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
