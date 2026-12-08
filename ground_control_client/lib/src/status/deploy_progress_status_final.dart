import '../protocol/protocol.dart' show DeployProgressStatus;

/// Whether a deploy stage or attempt has reached a status it will not leave.
extension FinalDeployProgressStatus on DeployProgressStatus {
  /// True once the stage or attempt will not change anymore.
  bool get isFinal => switch (this) {
    DeployProgressStatus.cancelled ||
    DeployProgressStatus.failure ||
    DeployProgressStatus.success => true,
    DeployProgressStatus.unknown ||
    DeployProgressStatus.awaiting ||
    DeployProgressStatus.running => false,
  };
}
