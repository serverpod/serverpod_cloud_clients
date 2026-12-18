import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command.dart';

import 'analytics/admin_backfill_analytics_command.dart';
import 'billing/admin_billing_command.dart';
import 'database_scaling/admin_database_scaling_command.dart';
import 'notification/admin_test_push_command.dart';
import 'plan/admin_plan_command.dart';
import 'product/admin_product_commands.dart';
import 'projects/admin_projects_commands.dart';
import 'redeploy/admin_redeploy_command.dart';
import 'subscription_ends/admin_record_subscription_ends_command.dart';
import 'users/admin_users_commands.dart';
import 'voucher/admin_voucher_command.dart';

/// The admin command is used internally for Serverpod Cloud administration.
///
/// It is not intended to be used by end users and is hidden from the help command.
class CloudAdminCommand extends CloudCliCommand {
  @override
  final name = 'admin';

  @override
  final description = 'Serverpod Cloud administration.';

  @override
  final bool hidden;

  CloudAdminCommand({required super.logger, this.hidden = true}) {
    addSubcommand(AdminListUsersCommand(logger: logger));
    addSubcommand(AdminInviteUserCommand(logger: logger));
    addSubcommand(AdminUserCommand(logger: logger));
    addSubcommand(AdminProjectCommand(logger: logger));
    addSubcommand(AdminRedeployCommand(logger: logger));
    addSubcommand(AdminProductCommand(logger: logger));
    addSubcommand(AdminPlanCommand(logger: logger));
    addSubcommand(AdminBillingCommand(logger: logger));
    addSubcommand(AdminVoucherCommand(logger: logger));
    addSubcommand(AdminReconcileDatabaseScalingCommand(logger: logger));
    addSubcommand(AdminTestPushCommand(logger: logger));
    addSubcommand(AdminBackfillAnalyticsCommand(logger: logger));
    addSubcommand(AdminRecordSubscriptionEndsCommand(logger: logger));
  }
}
