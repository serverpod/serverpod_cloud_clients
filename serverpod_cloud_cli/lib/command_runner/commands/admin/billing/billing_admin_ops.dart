import 'package:ground_control_client/ground_control_client.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';

abstract class BillingAdminOperations {
  /// Asks Ground Control to issue [invoiceId] again.
  ///
  /// Returns the invoice id and `outcome` `issued` or `issueFailed`.
  /// Throws [FailureException] when the invoice is not found or Orb rejects
  /// the issue for a reason other than an incomplete customer address. The
  /// error is Orb's reason.
  static Future<Map<String, Object?>> reissueInvoice(
    final Client cloudApiClient, {
    required final String invoiceId,
  }) async {
    try {
      final result = await cloudApiClient.adminBilling.reissueInvoice(
        invoiceId: invoiceId,
      );
      return {
        'invoiceId': result['invoiceId'] ?? invoiceId,
        'outcome': result['outcome'],
      };
    } on NotFoundException catch (e) {
      throw FailureException(error: e.message);
    } on InvalidValueException catch (e) {
      throw FailureException(error: e.message);
    } on Exception catch (e, s) {
      throw FailureException.nested(e, s, 'Failed to reissue invoice');
    }
  }

  /// Asks Ground Control to record a missed payment failure of [invoiceId].
  ///
  /// Returns the invoice id and `outcome` `recorded`.
  /// Throws [FailureException] when the invoice is not found, its customer
  /// is not an owner, or the invoice cannot be recorded.
  static Future<Map<String, Object?>> recordPaymentFailed(
    final Client cloudApiClient, {
    required final String invoiceId,
  }) async {
    try {
      final result = await cloudApiClient.adminBilling.recordPaymentFailed(
        invoiceId: invoiceId,
      );
      return {
        'invoiceId': result['invoiceId'] ?? invoiceId,
        'outcome': result['outcome'],
      };
    } on NotFoundException catch (e) {
      throw FailureException(error: e.message);
    } on InvalidValueException catch (e) {
      throw FailureException(error: e.message);
    } on Exception catch (e, s) {
      throw FailureException.nested(e, s, 'Failed to record payment failure');
    }
  }

  /// The number of subscriptions Ground Control handles in one request.
  ///
  /// Temporary: remove when the backfill has run in every environment
  /// (CLD-2239).
  static const usageSpendCapPageSize = 5;

  /// Asks Ground Control to set the default usage spend cap on every active
  /// subscription that has none, one page of subscriptions at a time. With
  /// [dryRun], nothing is set.
  ///
  /// Temporary: remove when the backfill has run in every environment
  /// (CLD-2239).
  ///
  /// Returns one row per subscription with its `subscriptionId`, its
  /// `outcome` (`set`, `dryRun`, `skipped` or `failed`), and the `reason` it
  /// was skipped or failed for.
  /// Throws [FailureException] when a request fails. The subscriptions of
  /// the pages before it are already handled.
  static Future<List<Map<String, Object?>>> setMissingUsageSpendCaps(
    final Client cloudApiClient, {
    required final bool dryRun,
  }) async {
    final rows = <Map<String, Object?>>[];
    try {
      while (true) {
        final page = await cloudApiClient.adminBilling.setMissingUsageSpendCaps(
          offset: rows.length,
          limit: usageSpendCapPageSize,
          dryRun: dryRun,
        );
        rows.addAll(page);
        if (page.length < usageSpendCapPageSize) {
          return rows;
        }
      }
    } on Exception catch (e, s) {
      throw FailureException.nested(
        e,
        s,
        'Failed to set usage spend caps after ${rows.length} subscriptions',
      );
    }
  }
}
