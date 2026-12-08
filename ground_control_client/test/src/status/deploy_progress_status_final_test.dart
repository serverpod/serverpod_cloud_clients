import 'package:ground_control_client/ground_control_client.dart';
import 'package:test/test.dart';

void main() {
  group('Given a deploy progress status', () {
    test('when it is unknown '
        'then it is not final', () {
      expect(DeployProgressStatus.unknown.isFinal, isFalse);
    });

    test('when it is awaiting '
        'then it is not final', () {
      expect(DeployProgressStatus.awaiting.isFinal, isFalse);
    });

    test('when it is running '
        'then it is not final', () {
      expect(DeployProgressStatus.running.isFinal, isFalse);
    });

    test('when it is success '
        'then it is final', () {
      expect(DeployProgressStatus.success.isFinal, isTrue);
    });

    test('when it is failure '
        'then it is final', () {
      expect(DeployProgressStatus.failure.isFinal, isTrue);
    });

    test('when it is cancelled '
        'then it is final', () {
      expect(DeployProgressStatus.cancelled.isFinal, isTrue);
    });
  });
}
