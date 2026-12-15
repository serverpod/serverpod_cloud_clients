import 'dart:async';

import 'package:http/http.dart' as http;

import 'test_command_logger.dart';

abstract final class CallbackHelper {
  /// Simulates the browser hitting the authentication callback URL that the CLI
  /// logged, optionally providing an authentication [token] and the
  /// [projectId] selected in the console.
  static Future<void> completeAuthCallback({
    required TestCommandLogger logger,
    required Completer<void> completer,
    String? token,
    String? projectId,
    Duration timeout = const Duration(seconds: 25),
  }) {
    return CallbackHelper.completeCallback(
      logger: logger,
      completer: completer,
      callbackUrlParameter: 'callback',
      responseParameters: {'token': ?token, 'projectId': ?projectId},
      timeout: timeout,
    );
  }

  /// Simulates the console redirecting back to the CLI callback URL after a
  /// project has been created, optionally providing the created [projectId].
  static Future<void> completeProjectCreateCallback({
    required TestCommandLogger logger,
    required Completer<void> completer,
    String? projectId,
    Duration timeout = const Duration(seconds: 25),
  }) {
    return CallbackHelper.completeCallback(
      logger: logger,
      completer: completer,
      callbackUrlParameter: 'return-url',
      responseParameters: {'projectId': ?projectId},
      timeout: timeout,
    );
  }

  /// Waits for an info log message that embeds a CLI callback URL in its
  /// `<callbackUrlParameter>=<url>` query parameter, then sends an HTTP GET to
  /// that URL with the [responseParameters] appended to simulate the
  /// browser/console redirecting back to the local CLI server.
  static Future<void> completeCallback({
    required TestCommandLogger logger,
    required Completer<void> completer,
    required String callbackUrlParameter,
    required Map<String, String> responseParameters,
    Duration timeout = const Duration(seconds: 25),
  }) async {
    final marker = '$callbackUrlParameter=';
    try {
      final deadline = DateTime.now().add(timeout);

      while (DateTime.now().isBefore(deadline)) {
        await logger.waitForLog();
        final callbackInfo = logger.infoCalls
            .where((call) => call.message.contains(marker))
            .firstOrNull;
        if (callbackInfo != null) {
          final loggedMessage = callbackInfo.message;
          final splitMessage = loggedMessage.split(marker);
          if (splitMessage.length != 2) {
            throw StateError('Expected callback URL in log message.');
          }

          final encodedUrl = splitMessage[1].split('&').first;
          final callbackUrl = Uri.parse(Uri.decodeQueryComponent(encodedUrl));
          final urlToCall = responseParameters.isEmpty
              ? callbackUrl
              : callbackUrl.replace(queryParameters: responseParameters);
          final response = await http.get(urlToCall);
          if (response.statusCode != 200) {
            throw StateError(
              'Expected callback response to have status code 200.',
            );
          }
          completer.complete();
          return;
        }
      }
      throw TimeoutException(
        'Timeout waiting for callback info log message',
        timeout,
      );
    } catch (e, st) {
      if (!completer.isCompleted) {
        completer.completeError(e, st);
      }
    }
  }
}
