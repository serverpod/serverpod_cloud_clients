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

/// The usage spend cap of a subscription and its amounts, all in US cents.
/// The cap is the most the subscription is billed for one billing period,
/// plan fee included.
abstract class UsageSpendCap
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UsageSpendCap._({
    this.capCents,
    required this.currentUsageSpendCents,
    required this.lowestCapCents,
  });

  factory UsageSpendCap({
    int? capCents,
    required int currentUsageSpendCents,
    required int lowestCapCents,
  }) = _UsageSpendCapImpl;

  factory UsageSpendCap.fromJson(Map<String, dynamic> jsonSerialization) {
    return UsageSpendCap(
      capCents: jsonSerialization['capCents'] as int?,
      currentUsageSpendCents:
          jsonSerialization['currentUsageSpendCents'] as int,
      lowestCapCents: jsonSerialization['lowestCapCents'] as int,
    );
  }

  /// The cap. Null when none has been set.
  int? capCents;

  /// The usage of the current billing period so far at list price, before
  /// discounts and included usage, rounded up. Read from the billing system
  /// with the cap.
  int currentUsageSpendCents;

  /// The lowest cap that can be set: the plan fee, or one cent above what the
  /// usage of the current billing period already adds to the bill, plan fee
  /// included, when that is higher.
  int lowestCapCents;

  /// Returns a shallow copy of this [UsageSpendCap]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UsageSpendCap copyWith({
    int? capCents,
    int? currentUsageSpendCents,
    int? lowestCapCents,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UsageSpendCap',
      if (capCents != null) 'capCents': capCents,
      'currentUsageSpendCents': currentUsageSpendCents,
      'lowestCapCents': lowestCapCents,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UsageSpendCap',
      if (capCents != null) 'capCents': capCents,
      'currentUsageSpendCents': currentUsageSpendCents,
      'lowestCapCents': lowestCapCents,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UsageSpendCapImpl extends UsageSpendCap {
  _UsageSpendCapImpl({
    int? capCents,
    required int currentUsageSpendCents,
    required int lowestCapCents,
  }) : super._(
         capCents: capCents,
         currentUsageSpendCents: currentUsageSpendCents,
         lowestCapCents: lowestCapCents,
       );

  /// Returns a shallow copy of this [UsageSpendCap]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UsageSpendCap copyWith({
    Object? capCents = _Undefined,
    int? currentUsageSpendCents,
    int? lowestCapCents,
  }) {
    return UsageSpendCap(
      capCents: capCents is int? ? capCents : this.capCents,
      currentUsageSpendCents:
          currentUsageSpendCents ?? this.currentUsageSpendCents,
      lowestCapCents: lowestCapCents ?? this.lowestCapCents,
    );
  }
}
