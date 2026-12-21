import 'package:ground_control_client/ground_control_client.dart';

class PendingConfigChangesBuilder {
  List<String> _variables;
  List<String> _secrets;
  List<String> _managedSecrets;

  PendingConfigChangesBuilder()
    : _variables = [],
      _secrets = [],
      _managedSecrets = [];

  PendingConfigChangesBuilder withVariables(List<String> variables) {
    _variables = variables;
    return this;
  }

  PendingConfigChangesBuilder withSecrets(List<String> secrets) {
    _secrets = secrets;
    return this;
  }

  PendingConfigChangesBuilder withManagedSecrets(List<String> managedSecrets) {
    _managedSecrets = managedSecrets;
    return this;
  }

  PendingConfigChanges build() {
    return PendingConfigChanges(
      variables: _variables,
      secrets: _secrets,
      managedSecrets: _managedSecrets,
    );
  }
}
