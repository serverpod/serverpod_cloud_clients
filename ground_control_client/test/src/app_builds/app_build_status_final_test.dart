import 'package:ground_control_client/ground_control_client.dart';
import 'package:test/test.dart';

void main() {
  group('Given an app build', () {
    test('when its status is queued '
        'then it is not final', () {
      expect(AppBuildStatus.queued.isFinal, isFalse);
    });

    test('when its status is waiting '
        'then it is not final', () {
      expect(AppBuildStatus.waiting.isFinal, isFalse);
    });

    test('when its status is running '
        'then it is not final', () {
      expect(AppBuildStatus.running.isFinal, isFalse);
    });

    test('when its status is succeeded '
        'then it is final', () {
      expect(AppBuildStatus.succeeded.isFinal, isTrue);
    });

    test('when its status is builtNotUploaded '
        'then it is final', () {
      expect(AppBuildStatus.builtNotUploaded.isFinal, isTrue);
    });

    test('when its status is failed '
        'then it is final', () {
      expect(AppBuildStatus.failed.isFinal, isTrue);
    });

    test('when its status is cancelled '
        'then it is final', () {
      expect(AppBuildStatus.cancelled.isFinal, isTrue);
    });
  });

  group('Given an app build step', () {
    test('when its status is pending '
        'then it is not final', () {
      expect(AppBuildStepStatus.pending.isFinal, isFalse);
    });

    test('when its status is running '
        'then it is not final', () {
      expect(AppBuildStepStatus.running.isFinal, isFalse);
    });

    test('when its status is succeeded '
        'then it is final', () {
      expect(AppBuildStepStatus.succeeded.isFinal, isTrue);
    });

    test('when its status is failed '
        'then it is final', () {
      expect(AppBuildStepStatus.failed.isFinal, isTrue);
    });

    test('when its status is cancelled '
        'then it is final', () {
      expect(AppBuildStepStatus.cancelled.isFinal, isTrue);
    });

    test('when its status is skipped '
        'then it is final', () {
      expect(AppBuildStepStatus.skipped.isFinal, isTrue);
    });
  });
}
