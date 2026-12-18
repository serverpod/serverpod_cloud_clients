import 'package:config/command.dart' show CommandContext;
import 'package:config/config.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/admin/subscription_ends/subscription_ends_ops.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/admin/subscription_ends/subscription_ends_ui.dart';
import 'package:serverpod_cloud_cli/util/output/output.dart' show CommandOutput;

class AdminRecordSubscriptionEndsCommand extends CloudCliCommand {
  @override
  final name = 'record-subscription-ends';

  @override
  final description =
      'Record when each subscription that has already ended did so in the '
      'billing system, and publish the ends that were never published. '
      'Calls the server until none is left and prints each call. Run it when '
      'every server has the latest release, and before backfill-analytics. '
      'Safe to run again, which tries the failed subscriptions again.';

  AdminRecordSubscriptionEndsCommand({required super.logger});

  @override
  Future<void> runWithOutput(
    final CommandContext<OptionDefinition, void> context,
    final CommandOutput output,
  ) async {
    await renderCommand(
      output,
      operation: () async => SubscriptionEndsOperations.recordSubscriptionEnds(
        context.cloudApiClient,
      ),
      textOutputUi: const SubscriptionEndsTextUi(),
    );
  }
}
