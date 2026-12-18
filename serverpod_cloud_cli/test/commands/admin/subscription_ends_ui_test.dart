import 'dart:async';

import 'package:serverpod_cloud_cli/command_runner/commands/admin/subscription_ends/subscription_ends_ui.dart';
import 'package:test/test.dart';

import '../../../test_utils/render_command_ui.dart';

void main() {
  test(
    'Given a SubscriptionEndsTextUi when rendered with the result of a call '
    'then stdout has the headings, the row, and the number of calls',
    () async {
      final io = await renderCommandUi(
        const SubscriptionEndsTextUi(),
        data: Stream<Map<String, Object?>>.fromIterable([
          {
            'call': 1,
            'recorded': 80,
            'published': 21,
            'failed': 2,
            'remaining': 0,
          },
        ]),
      );

      expect(
        io.stdout.split('\n'),
        containsAllInOrder([
          allOf([
            contains('Call'),
            contains('Recorded'),
            contains('Published'),
            contains('Failed'),
            contains('Remaining'),
          ]),
          allOf(startsWith('1'), contains('80'), contains('21')),
          contains('-- 1 calls --'),
        ]),
      );
    },
  );
}
