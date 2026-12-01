import 'package:serverpod_cloud_cli/command_runner/commands/admin/billing/billing_admin_ui.dart';
import 'package:test/test.dart';

import '../../../test_utils/render_command_ui.dart';

void main() {
  group('Given a RecordPaymentFailedTextUi', () {
    group('when rendered after recording a payment failure', () {
      late String stdout;
      late String stderr;

      setUp(() async {
        final io = await renderCommandUi(
          const RecordPaymentFailedTextUi(),
          data: const {'invoiceId': 'inv_1', 'outcome': 'recorded'},
        );
        stdout = io.stdout;
        stderr = io.stderr;
      });

      test('then stdout contains the recorded message', () {
        expect(stdout, contains('Invoice "inv_1" payment failure recorded.'));
      });

      test('then stderr is empty', () {
        expect(stderr, isEmpty);
      });
    });
  });

  group('Given a SetInvoicingThresholdsTextUi', () {
    group('when rendered with the outcome of two subscriptions', () {
      late String stdout;
      late String stderr;

      setUp(() async {
        final io = await renderCommandUi(
          const SetInvoicingThresholdsTextUi(),
          data: const <Map<String, Object?>>[
            {
              'subscriptionId': 'sub_1',
              'outcome': 'set',
              'invoicingThreshold': '50.00',
              'reason': '',
            },
            {
              'subscriptionId': 'sub_2',
              'outcome': 'skipped',
              'invoicingThreshold': '',
              'reason': 'Subscription has ended',
            },
          ],
        );
        stdout = io.stdout;
        stderr = io.stderr;
      });

      test('then stdout contains the column headings', () {
        expect(
          stdout,
          stringContainsInOrder([
            'Subscription',
            'Outcome',
            'Threshold',
            'Reason',
          ]),
        );
      });

      test('then stdout contains the subscription that was set with its '
          'threshold', () {
        expect(stdout, stringContainsInOrder(['sub_1', 'set', '50.00']));
      });

      test('then stdout contains the skipped subscription with its reason', () {
        expect(
          stdout,
          stringContainsInOrder(['sub_2', 'skipped', 'Subscription has ended']),
        );
      });

      test('then stderr is empty', () {
        expect(stderr, isEmpty);
      });
    });

    group('when rendered with no subscriptions', () {
      late String stdout;

      setUp(() async {
        final io = await renderCommandUi(
          const SetInvoicingThresholdsTextUi(),
          data: const <Map<String, Object?>>[],
        );
        stdout = io.stdout;
      });

      test('then stdout contains the empty message', () {
        expect(stdout, contains('No active subscriptions.'));
      });
    });
  });
}
