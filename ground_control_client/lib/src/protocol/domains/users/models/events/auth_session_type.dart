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

/// The client a login session is for.
enum AuthSessionType implements _isc.SerializableModel {
  /// The console, signed in through an identity provider.
  console,

  /// The CLI, signed in through a CLI login session or a personal access
  /// token.
  cli;

  static AuthSessionType fromJson(String name) {
    switch (name) {
      case 'console':
        return AuthSessionType.console;
      case 'cli':
        return AuthSessionType.cli;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "AuthSessionType"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
