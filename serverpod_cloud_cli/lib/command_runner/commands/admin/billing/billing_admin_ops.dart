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
  /// (CLD-1810).
  static const invoicingThresholdPageSize = 5;

  /// Asks Ground Control to set a starting invoicing threshold on every
  /// active subscription that has none, one page of subscriptions at a
  /// time. With [dryRun], nothing is set.
  ///
  /// Temporary: remove when the backfill has run in every environment
  /// (CLD-1810).
  ///
  /// A Growth subscription that has been active for more than 15 days,
  /// counted from the end of the trial while a trial runs, gets the second
  /// step of the invoicing threshold ladder, and any other subscription the
  /// first.
  ///
  /// Returns one row per subscription with its `subscriptionId`, its
  /// `outcome` (`set`, `dryRun` or `skipped`), the `invoicingThreshold` it
  /// was given, would be given in a dry run, or has already, and the
  /// `reason` it was skipped for.
  /// Throws [FailureException] when a request fails. The subscriptions of
  /// the pages before it are already handled.
  static Future<List<Map<String, Object?>>> setMissingInvoicingThresholds(
    final Client cloudApiClient, {
    required final bool dryRun,
  }) async {
    final rows = <Map<String, Object?>>[];
    try {
      var offset = 0;
      while (true) {
        final page = await cloudApiClient.adminBilling
            .setMissingInvoicingThresholds(
              offset: offset,
              limit: invoicingThresholdPageSize,
              dryRun: dryRun,
            );
        rows.addAll(page);
        if (page.length < invoicingThresholdPageSize) {
          return rows;
        }
        offset += invoicingThresholdPageSize;
      }
    } on Exception catch (e, s) {
      throw FailureException.nested(
        e,
        s,
        'Failed to set invoicing thresholds after ${rows.length} '
        'subscriptions',
      );
    }
  }
}
