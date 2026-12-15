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
import 'package:ground_control_client/src/protocol/protocol.dart' as _iod2a87h;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// The names of the configuration entries of a capsule that differ from the
/// running deployment. Added, changed and removed entries are included.
abstract class PendingConfigChanges
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PendingConfigChanges._({
    required this.variables,
    required this.secrets,
    required this.managedSecrets,
  });

  factory PendingConfigChanges({
    required List<String> variables,
    required List<String> secrets,
    required List<String> managedSecrets,
  }) = _PendingConfigChangesImpl;

  factory PendingConfigChanges.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PendingConfigChanges(
      variables: _iod2a87h.Protocol().deserialize<List<String>>(
        jsonSerialization['variables'],
      ),
      secrets: _iod2a87h.Protocol().deserialize<List<String>>(
        jsonSerialization['secrets'],
      ),
      managedSecrets: _iod2a87h.Protocol().deserialize<List<String>>(
        jsonSerialization['managedSecrets'],
      ),
    );
  }

  /// The names of the changed environment variables.
  List<String> variables;

  /// The names of the changed custom secrets, passwords included.
  List<String> secrets;

  /// The names of the changed managed secrets.
  List<String> managedSecrets;

  /// Returns a shallow copy of this [PendingConfigChanges]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PendingConfigChanges copyWith({
    List<String>? variables,
    List<String>? secrets,
    List<String>? managedSecrets,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PendingConfigChanges',
      'variables': variables.toJson(),
      'secrets': secrets.toJson(),
      'managedSecrets': managedSecrets.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PendingConfigChanges',
      'variables': variables.toJson(),
      'secrets': secrets.toJson(),
      'managedSecrets': managedSecrets.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PendingConfigChangesImpl extends PendingConfigChanges {
  _PendingConfigChangesImpl({
    required List<String> variables,
    required List<String> secrets,
    required List<String> managedSecrets,
  }) : super._(
         variables: variables,
         secrets: secrets,
         managedSecrets: managedSecrets,
       );

  /// Returns a shallow copy of this [PendingConfigChanges]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PendingConfigChanges copyWith({
    List<String>? variables,
    List<String>? secrets,
    List<String>? managedSecrets,
  }) {
    return PendingConfigChanges(
      variables: variables ?? this.variables.map((e0) => e0).toList(),
      secrets: secrets ?? this.secrets.map((e0) => e0).toList(),
      managedSecrets:
          managedSecrets ?? this.managedSecrets.map((e0) => e0).toList(),
    );
  }
}
