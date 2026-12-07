import '../protocol/protocol.dart' show AppBuildStatus, AppBuildStepStatus;

/// Whether an app build has reached a status it will not leave.
extension FinalAppBuildStatus on AppBuildStatus {
  /// True once the build will not change anymore.
  bool get isFinal => switch (this) {
    AppBuildStatus.succeeded ||
    AppBuildStatus.builtNotUploaded ||
    AppBuildStatus.failed ||
    AppBuildStatus.cancelled => true,
    AppBuildStatus.queued ||
    AppBuildStatus.waiting ||
    AppBuildStatus.running => false,
  };
}

/// Whether an app build step has reached a status it will not leave.
extension FinalAppBuildStepStatus on AppBuildStepStatus {
  /// True once the step will not change anymore.
  bool get isFinal => switch (this) {
    AppBuildStepStatus.succeeded ||
    AppBuildStepStatus.failed ||
    AppBuildStepStatus.cancelled ||
    AppBuildStepStatus.skipped => true,
    AppBuildStepStatus.pending || AppBuildStepStatus.running => false,
  };
}
