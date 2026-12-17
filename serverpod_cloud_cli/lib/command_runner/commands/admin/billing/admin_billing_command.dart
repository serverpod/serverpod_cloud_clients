import 'package:config/command.dart' show CommandContext;
import 'package:config/config.dart';
import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/admin/billing/billing_admin_ops.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/admin/billing/billing_admin_ui.dart';
import 'package:serverpod_cloud_cli/command_runner/ui/ui.dart';

class AdminBillingCommand extends CloudCliCommand {
  @override
  final name = 'billing';

  @override
  final description = 'Billing administration.';

  AdminBillingCommand({required super.logger}) {
    addSubcommand(AdminReissueInvoiceCommand(logger: logger));
    addSubcommand(AdminRecordPaymentFailedCommand(logger: logger));
    addSubcommand(AdminSetUsageSpendCapsCommand(logger: logger));
  }
}

enum AdminReissueInvoiceOption<V> implements OptionDefinition<V> {
  invoiceId(
    StringOption(
      argName: 'invoice-id',
      mandatory: true,
      helpText: 'The invoice id in the billing system.',
    ),
  );

  const AdminReissueInvoiceOption(this.option);

  @override
  final ConfigOptionBase<V> option;
}

class AdminReissueInvoiceCommand
    extends CloudCliCommand<AdminReissueInvoiceOption> {
  @override
  final name = 'reissue';

  @override
  final description =
      'Issue an invoice again. An incomplete customer address is recorded as an issue failure.';

  AdminReissueInvoiceCommand({required super.logger})
    : super(options: AdminReissueInvoiceOption.values);

  @override
  Future<void> runWithOutput(
    final CommandContext<AdminReissueInvoiceOption, void> context,
    final CommandOutput output,
  ) async {
    final invoiceId = context.config.value(AdminReissueInvoiceOption.invoiceId);

    await renderCommand(
      output,
      operation: () => BillingAdminOperations.reissueInvoice(
        context.cloudApiClient,
        invoiceId: invoiceId,
      ),
      textOutputUi: const ReissueInvoiceTextUi(),
    );
  }
}

enum AdminRecordPaymentFailedOption<V> implements OptionDefinition<V> {
  invoiceId(
    StringOption(
      argName: 'invoice-id',
      mandatory: true,
      helpText: 'The invoice id in the billing system.',
    ),
  );

  const AdminRecordPaymentFailedOption(this.option);

  @override
  final ConfigOptionBase<V> option;
}

class AdminRecordPaymentFailedCommand
    extends CloudCliCommand<AdminRecordPaymentFailedOption> {
  @override
  final name = 'record-payment-failed';

  @override
  final description =
      'Record a missed payment failure and run the payment-failed flow.';

  AdminRecordPaymentFailedCommand({required super.logger})
    : super(options: AdminRecordPaymentFailedOption.values);

  @override
  Future<void> runWithOutput(
    final CommandContext<AdminRecordPaymentFailedOption, void> context,
    final CommandOutput output,
  ) async {
    final invoiceId = context.config.value(
      AdminRecordPaymentFailedOption.invoiceId,
    );

    await renderCommand(
      output,
      operation: () => BillingAdminOperations.recordPaymentFailed(
        context.cloudApiClient,
        invoiceId: invoiceId,
      ),
      textOutputUi: const RecordPaymentFailedTextUi(),
    );
  }
}

/// The options of [AdminSetUsageSpendCapsCommand].
///
/// Temporary: remove when the backfill has run in every environment
/// (CLD-2239).
enum AdminSetUsageSpendCapsOption<V> implements OptionDefinition<V> {
  dryRun(
    FlagOption(
      argName: 'dry-run',
      helpText: 'List what would be set without setting it.',
      defaultsTo: false,
      negatable: false,
    ),
  );

  const AdminSetUsageSpendCapsOption(this.option);

  @override
  final ConfigOptionBase<V> option;
}

/// Sets the default usage spend cap on every active Starter subscription that
/// has none.
///
/// Temporary: remove when the backfill has run in every environment
/// (CLD-2239).
class AdminSetUsageSpendCapsCommand
    extends CloudCliCommand<AdminSetUsageSpendCapsOption> {
  @override
  final name = 'set-usage-spend-caps';

  @override
  final description =
      'Set the default usage spend cap of 5.00 on every active Starter '
      'subscription that has none.';

  AdminSetUsageSpendCapsCommand({required super.logger})
    : super(options: AdminSetUsageSpendCapsOption.values);

  @override
  Future<void> runWithOutput(
    final CommandContext<AdminSetUsageSpendCapsOption, void> context,
    final CommandOutput output,
  ) async {
    final dryRun = context.config.value(AdminSetUsageSpendCapsOption.dryRun);

    if (!dryRun) {
      await confirmToContinue(
        context,
        output,
        message:
            'Are you sure you want to set a usage spend cap of 5.00 on every '
            'active Starter subscription that has none? The projects of a '
            'subscription with a usage of 5.00 or more are then suspended.',
        defaultValue: false,
      );
    }

    await renderCommand(
      output,
      operation: () => BillingAdminOperations.setMissingUsageSpendCaps(
        context.cloudApiClient,
        dryRun: dryRun,
      ),
      textOutputUi: const SetUsageSpendCapsTextUi(),
    );
  }
}
