import 'package:ground_control_client/ground_control_client.dart';

class UsageSpendCapBuilder {
  int? _capCents = 500;
  int _currentUsageSpendCents = 120;
  int _lowestCapCents = 500;

  UsageSpendCapBuilder withCapCents(int? capCents) {
    _capCents = capCents;
    return this;
  }

  UsageSpendCapBuilder withCurrentUsageSpendCents(int currentUsageSpendCents) {
    _currentUsageSpendCents = currentUsageSpendCents;
    return this;
  }

  UsageSpendCapBuilder withLowestCapCents(int lowestCapCents) {
    _lowestCapCents = lowestCapCents;
    return this;
  }

  /// A subscription that has no usage spend cap.
  UsageSpendCapBuilder withNoCap() {
    _capCents = null;
    return this;
  }

  /// A subscription whose usage is close to its cap.
  UsageSpendCapBuilder withUsageNearCap() {
    _capCents = 500;
    _currentUsageSpendCents = 431;
    _lowestCapCents = 500;
    return this;
  }

  /// A subscription whose usage passed its cap, so that the lowest cap is one
  /// cent above the usage.
  UsageSpendCapBuilder withCapReached() {
    _capCents = 500;
    _currentUsageSpendCents = 502;
    _lowestCapCents = 503;
    return this;
  }

  UsageSpendCap build() {
    return UsageSpendCap(
      capCents: _capCents,
      currentUsageSpendCents: _currentUsageSpendCents,
      lowestCapCents: _lowestCapCents,
    );
  }
}
