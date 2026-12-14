import 'package:ground_control_client/ground_control_client.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';

abstract class AnalyticsBackfillOperations {
  /// Calls the analytics backfill of the server until it is done, and emits
  /// the result of each call, numbered from 1 by `call`.
  ///
  /// A result has the number of internal events the call processed for each
  /// source, `dropped`: the analytics events the analytics system rejected
  /// for good, `done`: 1 when all events are sent, `busy`: 1 when another
  /// backfill is running, and `waitSeconds`: how long to wait before the
  /// events can be sent. The calls stop when the backfill is done, busy, or
  /// must wait.
  static Stream<Map<String, Object?>> backfillAnalyticsEvents(
    final Client cloudApiClient,
  ) async* {
    for (var call = 1; ; call++) {
      final Map<String, int> result;
      try {
        result = await cloudApiClient.adminMigration.backfillAnalyticsEvents();
      } on Exception catch (e, s) {
        throw FailureException.nested(
          e,
          s,
          'Failed to backfill the analytics events',
        );
      }
      yield {'call': call, ...result};
      if (result['done'] == 1 ||
          result['busy'] == 1 ||
          (result['waitSeconds'] ?? 0) > 0) {
        return;
      }
    }
  }
}
