/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// What happened to a deploy attempt, as published on the `deploy` topic.
enum DeployCause implements _isc.SerializableModel {
  /// A deploy attempt started.
  started,

  /// The build stage of a deploy attempt succeeded.
  buildSucceeded,

  /// The service stage of a deploy attempt succeeded, so the deploy is live.
  succeeded,

  /// A stage of a deploy attempt failed.
  failed,

  /// A stage of a deploy attempt was cancelled, for example because a newer
  /// deploy replaced it.
  cancelled,

  /// A restart attempt started.
  restarted;

  static DeployCause fromJson(String name) {
    switch (name) {
      case 'started':
        return DeployCause.started;
      case 'buildSucceeded':
        return DeployCause.buildSucceeded;
      case 'succeeded':
        return DeployCause.succeeded;
      case 'failed':
        return DeployCause.failed;
      case 'cancelled':
        return DeployCause.cancelled;
      case 'restarted':
        return DeployCause.restarted;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "DeployCause"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
