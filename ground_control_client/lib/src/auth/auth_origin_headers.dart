import '../protocol/protocol.dart' show AuthReferrer, AuthSource;

/// The request headers in which a client states where a sign-up or sign-in
/// started. Ground Control records them on the user it signs up and on the
/// sign-in.
abstract final class AuthOriginHeaders {
  /// The [AuthSource] name of the client the sign-up or sign-in started from.
  static const String source = 'serverpod-cloud-auth-source';

  /// The [AuthReferrer] name of the app or site that sent the user.
  static const String referrer = 'serverpod-cloud-auth-referrer';
}
