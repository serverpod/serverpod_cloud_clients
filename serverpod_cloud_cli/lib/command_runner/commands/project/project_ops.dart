import 'package:collection/collection.dart';
import 'package:ground_control_client/ground_control_client.dart';
import 'package:serverpod_cloud_cli/command_logger/command_logger.dart';
import 'package:serverpod_cloud_cli/shared/exceptions/exit_exceptions.dart';
import 'package:serverpod_cloud_cli/util/dart_version_util.dart';
import 'package:serverpod_cloud_cli/util/project_files_writer.dart';

class CreatedPlan {
  final UuidValue subscriptionId;
  final String planDisplayName;

  const CreatedPlan({
    required this.subscriptionId,
    required this.planDisplayName,
  });
}

enum PlanProfile {
  starter('starter', 'starter', 'starter-project'),
  growth('growth', 'growth', 'growth-project');

  const PlanProfile(this.name, this.planProductName, this.projectProductName);

  final String name;
  final String planProductName;
  final String projectProductName;
}

abstract class ProjectCommands {
  static const defaultPlan = 'starter';

  static const _legacyPlanNames = [
    'early-access',
    'closed-beta',
    'internal-test-runs',
    'internal-payment-testing',
  ];

  /// Subcommand to check if the user is subscribed to a given plan,
  /// and if not whether the plan can be procured.
  ///
  /// Throws [ProcurementDeniedException] if there is no subscription and the
  /// plan cannot be procured.
  static Future<void> checkPlanAvailability(
    Client cloudApiClient, {
    required CommandLogger logger,
    required PlanProfile? plan,
  }) async {
    final planNames = await cloudApiClient.plans.listProcuredPlanNames();

    if (plan == null &&
        planNames.any((name) => _legacyPlanNames.contains(name))) {
      return;
    }

    final planProductName = plan?.name ?? defaultPlan;

    await cloudApiClient.plans.checkPlanAvailability(
      planProductName: planProductName,
    );
  }

  /// Resolves or procures the subscription the new project will be created under.
  static Future<CreatedPlan> createPlan(
    Client cloudApiClient, {
    required PlanProfile? plan,
  }) async {
    if (plan == null) {
      late final List<SubscriptionInfo> subscriptions;
      try {
        subscriptions = await cloudApiClient.plans.listSubscriptions();
      } on Exception catch (e, s) {
        throw FailureException.nested(e, s, 'Request to list plans failed');
      }
      if (subscriptions.isNotEmpty) {
        final legacySubscription = subscriptions
            .where(
              (s) =>
                  _legacyPlanNames.contains(s.planProductId.split(':').first),
            )
            .firstOrNull;
        if (legacySubscription != null) {
          return CreatedPlan(
            subscriptionId: legacySubscription.subscriptionId,
            planDisplayName: legacySubscription.planDisplayName,
          );
        }
      }
    }

    final planProductName = plan?.name ?? defaultPlan;
    try {
      final subscriptionId = await cloudApiClient.plans.procurePlan(
        planProductName: planProductName,
      );
      return CreatedPlan(
        subscriptionId: subscriptionId,
        planDisplayName: planProductName,
      );
    } on Exception catch (e, s) {
      throw FailureException.nested(e, s, 'Request to procure a plan failed');
    }
  }

  /// Registers a new tenant project under [subscriptionId].
  static Future<Map<String, Object?>> createProject(
    Client cloudApiClient, {
    required String projectId,
    required UuidValue subscriptionId,
    required PlanProfile? plan,
  }) async {
    try {
      await cloudApiClient.projects.createProject(
        cloudProjectId: projectId,
        projectProductName: plan?.projectProductName,
        underSubscriptionId: subscriptionId,
        source: ProjectCreationSource.cli,
      );
    } on Exception catch (e, s) {
      throw FailureException.nested(
        e,
        s,
        'Request to create a new project failed',
      );
    }

    return {'projectId': projectId};
  }

  /// Requests database creation for an existing project.
  static Future<Map<String, Object?>> createDatabase(
    Client cloudApiClient, {
    required String projectId,
  }) async {
    try {
      await cloudApiClient.database.enableDatabase(cloudCapsuleId: projectId);
    } on Exception catch (e, s) {
      throw FailureException.nested(
        e,
        s,
        'Request to create a database for the new project failed',
      );
    }

    return {'projectId': projectId};
  }

  static Future<Map<String, Object?>> deleteProject(
    final Client cloudApiClient, {
    required final String projectId,
  }) async {
    try {
      await cloudApiClient.projects.deleteProject(cloudProjectId: projectId);
    } on Exception catch (e, s) {
      throw FailureException.nested(
        e,
        s,
        'Request to delete the project failed',
      );
    }

    return {'projectId': projectId};
  }

  static Future<List<ProjectInfo>> listProjectsOperation(
    Client cloudApiClient, {
    bool showArchived = false,
  }) async {
    late List<ProjectInfo> projects;
    try {
      projects = await cloudApiClient.projects.listProjectsInfo(
        includeArchived: showArchived,
        includeLatestDeployAttemptTime: true,
      );
    } on Exception catch (e, s) {
      throw FailureException.nested(e, s, 'Request to list projects failed');
    }

    return projects.sortedBy((p) => p.project.createdAt).toList();
  }

  /// Collects the profile of a project: when it was created, where it runs,
  /// its plan, and its compute and database capacity.
  ///
  /// The `plan`, `compute` and `database` entries are null when the project
  /// has no such resource.
  static Future<Map<String, Object?>> showProjectOperation(
    Client cloudApiClient, {
    required String projectId,
  }) async {
    final projectInfo = await _readProjectInfo(
      cloudApiClient,
      projectId: projectId,
    );
    final resources = await Future.wait<Object?>([
      readSubscription(cloudApiClient, projectId: projectId),
      _readCompute(cloudApiClient, projectId: projectId),
      _readDatabase(cloudApiClient, projectId: projectId),
    ]);
    final subscription = resources[0] as SubscriptionInfo?;
    final compute = resources[1] as ComputeInfo?;
    final database = resources[2] as DatabaseInfo?;

    final project = projectInfo.project;
    final capsule = project.capsules?.firstWhereOrNull(
      (c) => c.cloudCapsuleId == projectId,
    );

    return {
      'projectId': project.cloudProjectId,
      'status': project.status,
      'suspendedAt': project.suspendedAt,
      'suspensionReason': project.suspensionReason,
      'createdAt': project.createdAt,
      'region': capsule?.region,
      'latestDeployAttemptAt': projectInfo.latestDeployAttemptTime?.timestamp,
      'plan': subscription == null
          ? null
          : {
              'type': subscription.planType,
              'displayName': subscription.planDisplayName,
              'startedAt': subscription.startDate,
              'trialEndsAt': subscription.trialEndDate,
              'cancelled': subscription.cancelled,
              'endsAt': subscription.endDate,
            },
      'compute': compute == null
          ? null
          : {
              'size': compute.size,
              'memoryMb': compute.memoryMb,
              'minInstances': compute.minInstances,
              'maxInstances': compute.maxInstances,
            },
      'database': database == null
          ? null
          : {
              'size': database.size,
              'memoryMb': database.memoryMb,
              'minCu': database.minCu,
              'maxCu': database.maxCu,
              'storageLimitGb': database.storageLimitGB,
              'computeHoursLimit': database.computeHoursLimit,
            },
    };
  }

  static Future<ProjectInfo> _readProjectInfo(
    Client cloudApiClient, {
    required String projectId,
  }) async {
    try {
      return await cloudApiClient.projects.fetchProjectInfo(
        cloudProjectId: projectId,
        includeLatestDeployAttemptTime: true,
      );
    } on NotFoundException {
      throw FailureException(error: 'Project "$projectId" was not found.');
    } on Exception catch (e, s) {
      throw FailureException.nested(
        e,
        s,
        'Request to fetch the project failed',
      );
    }
  }

  /// Reads the subscription the project is billed under,
  /// or null if the project has no subscription.
  static Future<SubscriptionInfo?> readSubscription(
    Client cloudApiClient, {
    required String projectId,
  }) async {
    try {
      return await cloudApiClient.plans.getSubscriptionInfoOfProject(
        cloudProjectId: projectId,
      );
    } on NotFoundException {
      return null;
    } on Exception catch (e, s) {
      throw FailureException.nested(
        e,
        s,
        "Request to fetch the project's plan failed",
      );
    }
  }

  /// The plan type of [projectId], or null if it could not be determined.
  ///
  /// The plan only refines a hint, so a failed lookup is not an error.
  static Future<PlanType?> readPlanType(
    Client cloudApiClient, {
    required String projectId,
  }) async {
    try {
      final subscription = await readSubscription(
        cloudApiClient,
        projectId: projectId,
      );
      return subscription?.planType;
    } on Exception {
      return null;
    }
  }

  static Future<ComputeInfo?> _readCompute(
    Client cloudApiClient, {
    required String projectId,
  }) async {
    try {
      return await cloudApiClient.compute.readCompute(
        cloudCapsuleId: projectId,
      );
    } on NotFoundException {
      return null;
    } on Exception catch (e, s) {
      throw FailureException.nested(
        e,
        s,
        "Request to fetch the project's compute configuration failed",
      );
    }
  }

  static Future<DatabaseInfo?> _readDatabase(
    Client cloudApiClient, {
    required String projectId,
  }) async {
    try {
      return await cloudApiClient.database.readDatabase(
        cloudCapsuleId: projectId,
      );
    } on NotFoundException {
      return null;
    } on Exception catch (e, s) {
      throw FailureException.nested(
        e,
        s,
        "Request to fetch the project's database configuration failed",
      );
    }
  }

  static Future<Map<String, Object?>> linkProject(
    Client cloudApiClient, {
    required String projectId,
    required String projectDirectory,
    required String configFilePath,
    String? dartVersionOverride,
    List<String> preDeployScripts = const [],
  }) async {
    final safeDartSdk = ProjectDartVersionHint.normalizeBareMajorMinorOverride(
      dartVersionOverride,
    );
    if (safeDartSdk != null) {
      ensureValidVersionConstraint(
        safeDartSdk,
        sourceDescription: '(from --dart-version flag)',
      );
    }

    ProjectFilesWriter.writeFiles(
      projectId: projectId,
      preDeployScripts: preDeployScripts,
      configFilePath: configFilePath,
      projectDirectory: projectDirectory,
      dartSdk: safeDartSdk,
    );
    return {'projectId': projectId};
  }
}
