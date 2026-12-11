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

/// What happened to a login session or personal access token, as published
/// on the `auth` topic.
enum AuthCause implements _isc.SerializableModel {
  /// A login session was created.
  signedIn,

  /// A login session was ended by its user.
  signedOut,

  /// A personal access token was created.
  tokenCreated,

  /// A personal access token was revoked by its user.
  tokenRevoked;

  static AuthCause fromJson(String name) {
    switch (name) {
      case 'signedIn':
        return AuthCause.signedIn;
      case 'signedOut':
        return AuthCause.signedOut;
      case 'tokenCreated':
        return AuthCause.tokenCreated;
      case 'tokenRevoked':
        return AuthCause.tokenRevoked;
      default:
        throw ArgumentError('Value "$name" cannot be converted to "AuthCause"');
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
