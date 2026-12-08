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

/// Thrown when the billing system is still busy with another change to the
/// owner's billing account, such as a subscription change, after Ground
/// Control retried the call for some time. The same call can succeed when it
/// is made again later.
abstract class BillingAccountBusyException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  BillingAccountBusyException._({String? message})
    : message =
          message ??
          'Your billing account is busy processing another change. Try again in a minute.';

  factory BillingAccountBusyException({String? message}) =
      _BillingAccountBusyExceptionImpl;

  factory BillingAccountBusyException.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return BillingAccountBusyException(
      message: jsonSerialization['message'] as String?,
    );
  }

  String message;

  /// Returns a shallow copy of this [BillingAccountBusyException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  BillingAccountBusyException copyWith({String? message});
  @override
  Map<String, dynamic> toJson() {
    return {'__className__': 'BillingAccountBusyException', 'message': message};
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {'__className__': 'BillingAccountBusyException', 'message': message};
  }

  @override
  String toString() {
    return 'BillingAccountBusyException(message: $message)';
  }
}

class _BillingAccountBusyExceptionImpl extends BillingAccountBusyException {
  _BillingAccountBusyExceptionImpl({String? message})
    : super._(message: message);

  /// Returns a shallow copy of this [BillingAccountBusyException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  BillingAccountBusyException copyWith({String? message}) {
    return BillingAccountBusyException(message: message ?? this.message);
  }
}
