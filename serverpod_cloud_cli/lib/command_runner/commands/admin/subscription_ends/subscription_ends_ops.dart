import 'package:ground_control_client/ground_control_client.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';

abstract class SubscriptionEndsOperations {
  /// Calls the recording of subscription ends on the server until no
  /// subscription remains, and emits the result of each call, numbered from 1
  /// by `call`.
  ///
  /// A result has the number of ends the call `recorded`, how many of those it
  /// `published`, the number that `failed`, and the number `remaining`. Each
  /// call continues after the `lastAllocationId` of the previous one. The calls
  /// also stop when one tried no subscription.
  ///
  /// Throws [FailureException] after the last result when the end of a
  /// subscription failed or remains.
  static Stream<Map<String, Object?>> recordSubscriptionEnds(
    final Client cloudApiClient,
  ) async* {
    var failed = 0;
    var remaining = 0;
    int? afterAllocationId;
    var call = 1;
    do {
      final Map<String, int> result;
      try {
        result = await cloudApiClient.adminMigration.recordSubscriptionEnds(
          afterAllocationId: afterAllocationId,
        );
      } on Exception catch (e, s) {
        throw FailureException.nested(
          e,
          s,
          'Failed to record the subscription ends',
        );
      }
      yield {'call': call++, ...result};
      final failedInCall = result['failed'];
      final remainingInCall = result['remaining'];
      if (failedInCall == null || remainingInCall == null) {
        throw FailureException(
          error: 'The server did not report failed and remaining ends: $result',
        );
      }
      failed += failedInCall;
      remaining = remainingInCall;
      afterAllocationId = result['lastAllocationId'];
    } while (remaining > 0 && afterAllocationId != null);

    if (failed > 0 || remaining > 0) {
      throw FailureException(
        error:
            'Not all subscription ends are recorded: $failed failed and '
            '$remaining remain.',
        hint:
            'See the server log for the reasons, and run the command again '
            'before backfilling the analytics events.',
      );
    }
  }
}
