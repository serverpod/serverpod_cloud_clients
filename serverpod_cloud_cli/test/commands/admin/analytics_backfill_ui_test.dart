import 'dart:async';

import 'package:serverpod_cloud_cli/command_runner/commands/admin/analytics/analytics_backfill_ui.dart';
import 'package:test/test.dart';

import '../../../test_utils/render_command_ui.dart';

void main() {
  group('Given an AnalyticsBackfillTextUi', () {
    group('when rendered with the results of two calls', () {
      late String stdout;

      setUp(() async {
        final io = await renderCommandUi(
          const AnalyticsBackfillTextUi(),
          data: Stream<Map<String, Object?>>.fromIterable([
            {
              'call': 1,
              'owners': 120,
              'deploy': 300,
              'dropped': 0,
              'done': 0,
              'busy': 0,
              'waitSeconds': 0,
            },
            {
              'call': 2,
              'subscription': 7,
              'dropped': 1,
              'done': 1,
              'busy': 0,
              'waitSeconds': 0,
            },
          ]),
        );
        stdout = io.stdout;
      });

      test('then stdout has a column for each source and the status', () {
        expect(
          stdout,
          allOf([
            contains('Owners'),
            contains('Project lifecycle'),
            contains('Subscription'),
            contains('Deploy'),
            contains('Dropped'),
            contains('Done'),
            contains('Busy'),
            contains('Wait (s)'),
          ]),
        );
      });

      test('then stdout has a row for each call', () {
        expect(
          stdout.split('\n'),
          containsAllInOrder([
            allOf(startsWith('1'), contains('120'), contains('300')),
            allOf(startsWith('2'), contains('7')),
          ]),
        );
      });

      test('then stdout ends with the number of calls', () {
        expect(stdout, contains('-- 2 calls --'));
      });
    });
  });
}
