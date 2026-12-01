import 'dart:async';
import 'dart:convert';

import 'package:ground_control_client/ground_control_client.dart';
import 'package:ground_control_client_mock/ground_control_client_mock.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:yaml_codec/yaml_codec.dart';

import 'package:serverpod_cloud_cli/command_runner/cloud_cli_command_runner.dart';
import 'package:serverpod_cloud_cli/command_runner/commands/admin/billing/admin_billing_command.dart';
import 'package:serverpod_cloud_cli/command_runner/helpers/cloud_cli_service_provider.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';

import '../../../test_utils/command_logger_matchers.dart';
import '../../../test_utils/test_command_logger.dart';

void main() {
  final logger = TestCommandLogger();
  final client = ClientMock(
    authKeyProvider: InMemoryKeyManager.authenticated(),
  );
  final cli = CloudCliCommandRunner.create(
    logger: logger,
    serviceProvider: CloudCliServiceProvider(
      apiClientFactory: (globalCfg) => client,
    ),
    adminUserMode: true,
  );

  tearDown(() async {
    logger.clear();
  });

  test(
    'Given admin billing reissue command when instantiated then requires login',
    () {
      expect(AdminReissueInvoiceCommand(logger: logger).requireLogin, isTrue);
    },
  );

  group('Given authenticated', () {
    group('when the invoice is issued', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.reissueInvoice(
            invoiceId: any(named: 'invoiceId'),
          ),
        ).thenAnswer((_) async => {'invoiceId': 'inv_1', 'outcome': 'issued'});

        commandResult = cli.run([
          'admin',
          'billing',
          'reissue',
          '--invoice-id',
          'inv_1',
        ]);
      });

      test('then command completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then command logs success', () async {
        await commandResult.catchError((_) {});

        expect(
          logger.successCalls,
          contains(
            equalsSuccessCall(
              message: 'Invoice "inv_1" issued.',
              newParagraph: true,
            ),
          ),
        );
      });
    });

    group('when the invoice issue fails', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.reissueInvoice(
            invoiceId: any(named: 'invoiceId'),
          ),
        ).thenAnswer(
          (_) async => {'invoiceId': 'inv_1', 'outcome': 'issueFailed'},
        );

        commandResult = cli.run([
          'admin',
          'billing',
          'reissue',
          '--invoice-id',
          'inv_1',
        ]);
      });

      test('then command logs that the failure was recorded', () async {
        await expectLater(commandResult, completes);

        expect(
          logger.infoCalls,
          contains(
            equalsInfoCall(
              message:
                  'Invoice "inv_1" could not be issued. Ground Control recorded the failure.',
              newParagraph: true,
            ),
          ),
        );
      });
    });

    group('when executing with --format json', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.reissueInvoice(
            invoiceId: any(named: 'invoiceId'),
          ),
        ).thenAnswer((_) async => {'invoiceId': 'inv_1', 'outcome': 'issued'});

        commandResult = cli.run([
          'admin',
          'billing',
          'reissue',
          '--invoice-id',
          'inv_1',
          '--format',
          'json',
        ]);
      });

      test('then emits the outcome as JSON', () async {
        await commandResult;

        expect(logger.lineCalls, isEmpty);
        expect(jsonDecode(logger.rawCalls.single.content), {
          'invoiceId': 'inv_1',
          'outcome': 'issued',
        });
      });
    });

    group('when executing with --format yaml', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.reissueInvoice(
            invoiceId: any(named: 'invoiceId'),
          ),
        ).thenAnswer(
          (_) async => {'invoiceId': 'inv_1', 'outcome': 'issueFailed'},
        );

        commandResult = cli.run([
          'admin',
          'billing',
          'reissue',
          '--invoice-id',
          'inv_1',
          '--format',
          'yaml',
        ]);
      });

      test('then emits the outcome as YAML', () async {
        await commandResult;

        expect(logger.lineCalls, isEmpty);
        expect(yamlDecode(logger.rawCalls.single.content), {
          'invoiceId': 'inv_1',
          'outcome': 'issueFailed',
        });
      });
    });

    group('when Orb rejects the invoice for another reason', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.reissueInvoice(
            invoiceId: any(named: 'invoiceId'),
          ),
        ).thenThrow(InvalidValueException(message: 'invoice is not eligible'));

        commandResult = cli.run([
          'admin',
          'billing',
          'reissue',
          '--invoice-id',
          'inv_1',
        ]);
      });

      test('then command prints the reason', () async {
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));

        expect(
          logger.errorCalls,
          contains(equalsErrorCall(message: 'invoice is not eligible')),
        );
      });
    });

    group('when the invoice is not found', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.reissueInvoice(
            invoiceId: any(named: 'invoiceId'),
          ),
        ).thenThrow(NotFoundException(message: 'Invoice not found'));

        commandResult = cli.run([
          'admin',
          'billing',
          'reissue',
          '--invoice-id',
          'missing',
        ]);
      });

      test('then command fails with the server message', () async {
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));

        expect(
          logger.errorCalls,
          contains(equalsErrorCall(message: 'Invoice not found')),
        );
      });
    });
  });

  test(
    'Given admin billing record-payment-failed command when instantiated then requires login',
    () {
      expect(
        AdminRecordPaymentFailedCommand(logger: logger).requireLogin,
        isTrue,
      );
    },
  );

  group('Given authenticated', () {
    group('when the payment failure is recorded', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.recordPaymentFailed(invoiceId: 'inv_1'),
        ).thenAnswer(
          (_) async => {'invoiceId': 'inv_1', 'outcome': 'recorded'},
        );

        commandResult = cli.run([
          'admin',
          'billing',
          'record-payment-failed',
          '--invoice-id',
          'inv_1',
        ]);
      });

      test('then command completes successfully', () async {
        await expectLater(commandResult, completes);
      });

      test('then command logs success', () async {
        await commandResult.catchError((_) {});

        expect(
          logger.successCalls,
          contains(
            equalsSuccessCall(
              message: 'Invoice "inv_1" payment failure recorded.',
              newParagraph: true,
            ),
          ),
        );
      });
    });

    group('when executing with --format json', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.recordPaymentFailed(invoiceId: 'inv_1'),
        ).thenAnswer(
          (_) async => {'invoiceId': 'inv_1', 'outcome': 'recorded'},
        );

        commandResult = cli.run([
          'admin',
          'billing',
          'record-payment-failed',
          '--invoice-id',
          'inv_1',
          '--format',
          'json',
        ]);
      });

      test('then emits the outcome as JSON', () async {
        await commandResult;

        expect(logger.lineCalls, isEmpty);
        expect(jsonDecode(logger.rawCalls.single.content), {
          'invoiceId': 'inv_1',
          'outcome': 'recorded',
        });
      });
    });

    group('when executing with --format yaml', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.recordPaymentFailed(invoiceId: 'inv_1'),
        ).thenAnswer(
          (_) async => {'invoiceId': 'inv_1', 'outcome': 'recorded'},
        );

        commandResult = cli.run([
          'admin',
          'billing',
          'record-payment-failed',
          '--invoice-id',
          'inv_1',
          '--format',
          'yaml',
        ]);
      });

      test('then emits the outcome as YAML', () async {
        await commandResult;

        expect(logger.lineCalls, isEmpty);
        expect(yamlDecode(logger.rawCalls.single.content), {
          'invoiceId': 'inv_1',
          'outcome': 'recorded',
        });
      });
    });

    group('when the invoice cannot be recorded', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.recordPaymentFailed(invoiceId: 'inv_1'),
        ).thenThrow(InvalidValueException(message: 'Invoice is not unpaid'));

        commandResult = cli.run([
          'admin',
          'billing',
          'record-payment-failed',
          '--invoice-id',
          'inv_1',
        ]);
      });

      test('then command prints the reason', () async {
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));

        expect(
          logger.errorCalls,
          contains(equalsErrorCall(message: 'Invoice is not unpaid')),
        );
      });
    });

    group('when the invoice is not found', () {
      late Future commandResult;
      setUp(() async {
        when(
          () => client.adminBilling.recordPaymentFailed(invoiceId: 'missing'),
        ).thenThrow(NotFoundException(message: 'Invoice not found'));

        commandResult = cli.run([
          'admin',
          'billing',
          'record-payment-failed',
          '--invoice-id',
          'missing',
        ]);
      });

      test('then command fails with the server message', () async {
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));

        expect(
          logger.errorCalls,
          contains(equalsErrorCall(message: 'Invoice not found')),
        );
      });
    });
  });

  test('Given admin billing set-invoicing-thresholds command '
      'when instantiated then requires login', () {
    expect(
      AdminSetInvoicingThresholdsCommand(logger: logger).requireLogin,
      isTrue,
    );
  });

  group('Given authenticated and two subscriptions', () {
    setUp(() {
      clearInteractions(client.adminBilling);
      when(
        () => client.adminBilling.setMissingInvoicingThresholds(
          offset: 0,
          limit: 5,
          dryRun: any(named: 'dryRun'),
        ),
      ).thenAnswer(
        (_) async => [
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
    });

    group('when setting the invoicing thresholds and confirming', () {
      late Future commandResult;
      setUp(() async {
        logger.answerNextConfirmWith(true);
        commandResult = cli.run([
          'admin',
          'billing',
          'set-invoicing-thresholds',
        ]);
      });

      test('then the outcome of each subscription is listed', () async {
        await commandResult;

        expect(
          logger.lineCalls.map((call) => call.line),
          containsAllInOrder([
            stringContainsInOrder([
              'Subscription',
              'Outcome',
              'Threshold',
              'Reason',
            ]),
            stringContainsInOrder(['sub_1', 'set', '50.00']),
            stringContainsInOrder([
              'sub_2',
              'skipped',
              'Subscription has ended',
            ]),
          ]),
        );
      });

      test('then Ground Control is asked to set the thresholds', () async {
        await commandResult;

        verify(
          () => client.adminBilling.setMissingInvoicingThresholds(
            offset: 0,
            limit: 5,
            dryRun: false,
          ),
        ).called(1);
      });
    });

    group('when setting the invoicing thresholds and declining', () {
      late Future commandResult;
      setUp(() async {
        logger.answerNextConfirmWith(false);
        commandResult = cli.run([
          'admin',
          'billing',
          'set-invoicing-thresholds',
        ]);
      });

      test('then the command is aborted', () async {
        await expectLater(commandResult, throwsA(isA<UserAbortException>()));
      });

      test('then Ground Control is not asked', () async {
        await expectLater(commandResult, throwsA(isA<UserAbortException>()));

        verifyNever(
          () => client.adminBilling.setMissingInvoicingThresholds(
            offset: any(named: 'offset'),
            limit: any(named: 'limit'),
            dryRun: any(named: 'dryRun'),
          ),
        );
      });
    });

    group('when executing with --dry-run', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'admin',
          'billing',
          'set-invoicing-thresholds',
          '--dry-run',
        ]);
      });

      test('then no confirmation is asked', () async {
        await commandResult;

        expect(logger.confirmCalls, isEmpty);
      });

      test('then Ground Control is asked for a dry run', () async {
        await commandResult;

        verify(
          () => client.adminBilling.setMissingInvoicingThresholds(
            offset: 0,
            limit: 5,
            dryRun: true,
          ),
        ).called(1);
      });
    });

    group('when executing with --dry-run and --format json', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'admin',
          'billing',
          'set-invoicing-thresholds',
          '--dry-run',
          '--format',
          'json',
        ]);
      });

      test('then emits the outcomes as JSON', () async {
        await commandResult;

        expect(logger.lineCalls, isEmpty);
        expect(jsonDecode(logger.rawCalls.single.content), [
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
        ]);
      });
    });

    group('when executing with --dry-run and --format yaml', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'admin',
          'billing',
          'set-invoicing-thresholds',
          '--dry-run',
          '--format',
          'yaml',
        ]);
      });

      test('then emits the outcomes as YAML', () async {
        await commandResult;

        expect(logger.lineCalls, isEmpty);
        expect(yamlDecode(logger.rawCalls.single.content), [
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
        ]);
      });
    });
  });

  group('Given authenticated and more subscriptions than one page', () {
    setUp(() {
      when(
        () => client.adminBilling.setMissingInvoicingThresholds(
          offset: 0,
          limit: 5,
          dryRun: true,
        ),
      ).thenAnswer(
        (_) async => [
          for (var i = 0; i < 5; i++)
            {'subscriptionId': 'sub_$i', 'outcome': 'dryRun', 'reason': ''},
        ],
      );
      when(
        () => client.adminBilling.setMissingInvoicingThresholds(
          offset: 5,
          limit: 5,
          dryRun: true,
        ),
      ).thenAnswer(
        (_) async => [
          {'subscriptionId': 'sub_5', 'outcome': 'dryRun', 'reason': ''},
        ],
      );
    });

    group('when executing with --dry-run and --format json', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'admin',
          'billing',
          'set-invoicing-thresholds',
          '--dry-run',
          '--format',
          'json',
        ]);
      });

      test('then the subscriptions of both pages are emitted', () async {
        await commandResult;

        final rows = jsonDecode(logger.rawCalls.single.content) as List;
        expect(rows, hasLength(6));
      });
    });
  });

  group('Given authenticated and a second page that fails', () {
    setUp(() {
      when(
        () => client.adminBilling.setMissingInvoicingThresholds(
          offset: 0,
          limit: 5,
          dryRun: true,
        ),
      ).thenAnswer(
        (_) async => [
          for (var i = 0; i < 5; i++)
            {'subscriptionId': 'sub_$i', 'outcome': 'dryRun', 'reason': ''},
        ],
      );
      when(
        () => client.adminBilling.setMissingInvoicingThresholds(
          offset: 5,
          limit: 5,
          dryRun: true,
        ),
      ).thenThrow(Exception('boom'));
    });

    group('when executing with --dry-run', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'admin',
          'billing',
          'set-invoicing-thresholds',
          '--dry-run',
        ]);
      });

      test(
        'then the error tells how many subscriptions were handled',
        () async {
          await expectLater(commandResult, throwsA(isA<ErrorExitException>()));

          expect(
            logger.errorCalls.map((call) => call.message),
            contains(
              contains(
                'Failed to set invoicing thresholds after 5 subscriptions',
              ),
            ),
          );
        },
      );
    });
  });

  group('Given authenticated and no subscriptions', () {
    setUp(() {
      when(
        () => client.adminBilling.setMissingInvoicingThresholds(
          offset: 0,
          limit: 5,
          dryRun: true,
        ),
      ).thenAnswer((_) async => []);
    });

    group('when executing with --dry-run', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'admin',
          'billing',
          'set-invoicing-thresholds',
          '--dry-run',
        ]);
      });

      test('then the empty message is printed', () async {
        await commandResult;

        expect(
          logger.infoCalls.map((call) => call.message),
          contains('No active subscriptions.'),
        );
      });
    });

    group('when executing with --dry-run and --format json', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'admin',
          'billing',
          'set-invoicing-thresholds',
          '--dry-run',
          '--format',
          'json',
        ]);
      });

      test('then emits an empty JSON list', () async {
        await commandResult;

        expect(logger.infoCalls, isEmpty);
        expect(jsonDecode(logger.rawCalls.single.content), isEmpty);
      });
    });
  });

  group('Given authenticated and a Ground Control request that fails', () {
    setUp(() {
      when(
        () => client.adminBilling.setMissingInvoicingThresholds(
          offset: 0,
          limit: 5,
          dryRun: true,
        ),
      ).thenThrow(Exception('boom'));
    });

    group('when executing with --dry-run', () {
      late Future commandResult;
      setUp(() async {
        commandResult = cli.run([
          'admin',
          'billing',
          'set-invoicing-thresholds',
          '--dry-run',
        ]);
      });

      test('then the command fails', () async {
        await expectLater(commandResult, throwsA(isA<ErrorExitException>()));
      });
    });
  });
}
