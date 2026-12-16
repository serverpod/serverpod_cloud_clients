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
import '../../../shared/exceptions/models/usage_spend_cap_denied_reason.dart'
    as _iaa4q2b4;

/// Thrown by the usage spend cap methods when the cap is not allowed.
abstract class UsageSpendCapDeniedException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  UsageSpendCapDeniedException._({
    required this.message,
    required this.reason,
    this.lowestCapCents,
  });

  factory UsageSpendCapDeniedException({
    required String message,
    required _iaa4q2b4.UsageSpendCapDeniedReason reason,
    int? lowestCapCents,
  }) = _UsageSpendCapDeniedExceptionImpl;

  factory UsageSpendCapDeniedException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return UsageSpendCapDeniedException(
      message: jsonSerialization['message'] as String,
      reason: _iaa4q2b4.UsageSpendCapDeniedReason.fromJson(
        (jsonSerialization['reason'] as String),
      ),
      lowestCapCents: jsonSerialization['lowestCapCents'] as int?,
    );
  }

  /// A description for logs, not for display.
  String message;

  /// Why the cap is not allowed.
  _iaa4q2b4.UsageSpendCapDeniedReason reason;

  /// The lowest cap that can be set, in US cents. Null when the plan has no
  /// usage spend cap.
  int? lowestCapCents;

  /// Returns a shallow copy of this [UsageSpendCapDeniedException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UsageSpendCapDeniedException copyWith({
    String? message,
    _iaa4q2b4.UsageSpendCapDeniedReason? reason,
    int? lowestCapCents,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UsageSpendCapDeniedException',
      'message': message,
      'reason': reason.toJson(),
      if (lowestCapCents != null) 'lowestCapCents': lowestCapCents,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UsageSpendCapDeniedException',
      'message': message,
      'reason': reason.toJson(),
      if (lowestCapCents != null) 'lowestCapCents': lowestCapCents,
    };
  }

  @override
  String toString() {
    return 'UsageSpendCapDeniedException(message: $message, reason: $reason, lowestCapCents: $lowestCapCents)';
  }
}

class _Undefined {}

class _UsageSpendCapDeniedExceptionImpl extends UsageSpendCapDeniedException {
  _UsageSpendCapDeniedExceptionImpl({
    required String message,
    required _iaa4q2b4.UsageSpendCapDeniedReason reason,
    int? lowestCapCents,
  }) : super._(
         message: message,
         reason: reason,
         lowestCapCents: lowestCapCents,
       );

  /// Returns a shallow copy of this [UsageSpendCapDeniedException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UsageSpendCapDeniedException copyWith({
    String? message,
    _iaa4q2b4.UsageSpendCapDeniedReason? reason,
    Object? lowestCapCents = _Undefined,
  }) {
    return UsageSpendCapDeniedException(
      message: message ?? this.message,
      reason: reason ?? this.reason,
      lowestCapCents: lowestCapCents is int?
          ? lowestCapCents
          : this.lowestCapCents,
    );
  }
}
