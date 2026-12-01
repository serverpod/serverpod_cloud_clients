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
    addSubcommand(AdminSetInvoicingThresholdsCommand(logger: logger));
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
    final Configuration<AdminReissueInvoiceOption> commandConfig,
    final CommandOutput output,
  ) async {
    final invoiceId = commandConfig.value(AdminReissueInvoiceOption.invoiceId);

    await renderCommand(
      output,
      operation: () => BillingAdminOperations.reissueInvoice(
        runner.serviceProvider.cloudApiClient,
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
    final Configuration<AdminRecordPaymentFailedOption> commandConfig,
    final CommandOutput output,
  ) async {
    final invoiceId = commandConfig.value(
      AdminRecordPaymentFailedOption.invoiceId,
    );

    await renderCommand(
      output,
      operation: () => BillingAdminOperations.recordPaymentFailed(
        runner.serviceProvider.cloudApiClient,
        invoiceId: invoiceId,
      ),
      textOutputUi: const RecordPaymentFailedTextUi(),
    );
  }
}

/// The options of [AdminSetInvoicingThresholdsCommand].
///
/// Temporary: remove when the backfill has run in every environment
/// (CLD-1810).
enum AdminSetInvoicingThresholdsOption<V> implements OptionDefinition<V> {
  dryRun(
    FlagOption(
      argName: 'dry-run',
      helpText: 'List what would be set without setting it.',
      defaultsTo: false,
      negatable: false,
    ),
  );

  const AdminSetInvoicingThresholdsOption(this.option);

  @override
  final ConfigOptionBase<V> option;
}

/// Sets a starting invoicing threshold on every active subscription that
/// has none.
///
/// Temporary: remove when the backfill has run in every environment
/// (CLD-1810).
class AdminSetInvoicingThresholdsCommand
    extends CloudCliCommand<AdminSetInvoicingThresholdsOption> {
  @override
  final name = 'set-invoicing-thresholds';

  @override
  final description =
      'Set an invoicing threshold on every active subscription that has '
      'none: 50 for a Growth subscription older than 15 days, 10 for any '
      'other.';

  AdminSetInvoicingThresholdsCommand({required super.logger})
    : super(options: AdminSetInvoicingThresholdsOption.values);

  @override
  Future<void> runWithOutput(
    final Configuration<AdminSetInvoicingThresholdsOption> commandConfig,
    final CommandOutput output,
  ) async {
    final dryRun = commandConfig.value(
      AdminSetInvoicingThresholdsOption.dryRun,
    );

    if (!dryRun) {
      await confirmToContinue(
        output,
        message:
            'Are you sure you want to set an invoicing threshold on every '
            'active subscription that has none? Their usage is then invoiced '
            'and charged when it reaches the threshold.',
        defaultValue: false,
      );
    }

    await renderCommand(
      output,
      operation: () => BillingAdminOperations.setMissingInvoicingThresholds(
        runner.serviceProvider.cloudApiClient,
        dryRun: dryRun,
      ),
      textOutputUi: const SetInvoicingThresholdsTextUi(),
    );
  }
}
