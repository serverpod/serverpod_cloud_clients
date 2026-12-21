import 'package:ground_control_client/ground_control_client.dart';
import 'package:ground_control_client/ground_control_client_test_tools.dart';
import 'package:ground_control_client_mock/ground_control_client_mock.dart';
import 'package:mocktail/mocktail.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    show AuthSuccess, AuthStrategy;

void stubCloudClient(
  final ClientMock client, {
  required final String projectId,
}) {
  registerFallbackValue(DateTime.utc(2024));
  registerFallbackValue(Duration.zero);
  registerFallbackValue(Uuid().v4obj());
  registerFallbackValue(DomainNameTarget.api);
  registerFallbackValue(UserAccountStatus.registered);
  registerFallbackValue(BuildSecretType.ssh);
  registerFallbackValue(BackupFrequency.weekly);
  registerFallbackValue(<String, String>{});
  registerFallbackValue(<String>[]);
  registerFallbackValue(<ProjectRole>[]);
  registerFallbackValue(ProjectRole.admin);
  registerFallbackValue(ProjectProfileUpdate());
  registerFallbackValue(BucketVisibility.private);
  registerFallbackValue(AppPlatform.ios);

  when(() => client.close()).thenAnswer((final _) async {});
  when(
    () => client.billing.ownerIsInGoodStanding(),
  ).thenAnswer((_) async => true);

  _stubUsers(client);
  _stubAuth(client);
  _stubProjects(client, projectId: projectId);
  _stubVariablesAndSecrets(client);
  _stubDomains(client, projectId: projectId);
  _stubLogs(client, projectId: projectId);
  _stubStatusAndDeployments(client, projectId: projectId);
  _stubDatabase(client);
  _stubStorage(client);
  _stubAppBuilds(client);
  _stubAdmin(client, projectId: projectId);
}

void _stubUsers(final ClientMock client) {
  when(() => client.users.readUser()).thenAnswer(
    (_) async => UserBuilder()
        .withEmail('user@example.com')
        .withName('Ada Lovelace')
        .build(),
  );
  when(
    () => client.users.listUsersInProject(
      cloudProjectId: any(named: 'cloudProjectId'),
    ),
  ).thenAnswer(
    (_) async => [
      UserBuilder().withEmail('owner@example.com').withName('Owner').build(),
      UserBuilder().withEmail('dev@example.com').withName('Developer').build(),
    ],
  );
}

void _stubAuth(final ClientMock client) {
  final createdAt = DateTime.utc(2026, 2, 11, 16, 50, 06);
  when(() => client.authWithAuth.listAuthSessions()).thenAnswer(
    (_) async => [
      AuthTokenInfoBuilder()
          .withTokenId('tid-1')
          .withCreatedAt(createdAt)
          .withLastUsedAt(DateTime.utc(2026, 2, 12, 16, 50, 06))
          .withExpireAfterUnusedFor(const Duration(days: 30))
          .build(),
      AuthTokenInfoBuilder()
          .withTokenId('tid-2')
          .withCliLoginSession()
          .withCreatedAt(createdAt)
          .withExpiresAt(DateTime.utc(2026, 3, 11, 16, 50, 06))
          .build(),
    ],
  );
  when(
    () => client.authWithAuth.createCliToken(
      expiresAt: any(named: 'expiresAt'),
      expiresAfter: any(named: 'expiresAfter'),
    ),
  ).thenAnswer(
    (_) async => AuthSuccess(
      token: 'created-api-token-123',
      authStrategy: AuthStrategy.session.name,
      authUserId: Uuid().v4obj(),
      scopeNames: {},
    ),
  );
  when(() => client.authWithAuth.logoutDevice()).thenAnswer((_) async => true);
  when(
    () => client.authWithAuth.logoutDevice(
      authTokenId: any(named: 'authTokenId'),
    ),
  ).thenAnswer((_) async => false);
  when(() => client.authWithAuth.logoutAll()).thenAnswer((_) async {});
}

void _stubProjects(final ClientMock client, {required final String projectId}) {
  final projects = [
    ProjectInfoBuilder()
        .withProject(
          ProjectBuilder()
              .withCloudProjectId(projectId)
              .withCreatedAt(DateTime.utc(2024, 12, 31, 10, 20, 30))
              .withCapsules([
                CapsuleBuilder()
                    .withCloudCapsuleId(projectId)
                    .withRegion(ServerpodRegion.europe)
                    .build(),
              ]),
        )
        .withLatestDeployAttemptTime(DateTime.utc(2024, 12, 31, 10, 20, 30))
        .build(),
    ProjectInfoBuilder()
        .withProject(
          ProjectBuilder()
              .withCloudProjectId('other-project')
              .withCreatedAt(DateTime.utc(2024, 12, 31, 12, 20, 30))
              .withArchivedAt(DateTime.utc(2025, 1, 1, 14, 20, 30)),
        )
        .withLatestDeployAttemptTime(DateTime.utc(2024, 12, 31, 12, 20, 30))
        .build(),
  ];

  when(
    () => client.projects.listProjectsInfo(
      includeArchived: false,
      includeLatestDeployAttemptTime: any(
        named: 'includeLatestDeployAttemptTime',
      ),
    ),
  ).thenAnswer(
    (_) async => projects.where((p) => p.project.archivedAt == null).toList(),
  );
  when(
    () => client.projects.listProjectsInfo(
      includeArchived: true,
      includeLatestDeployAttemptTime: any(
        named: 'includeLatestDeployAttemptTime',
      ),
    ),
  ).thenAnswer((_) async => projects);
  when(
    () => client.projects.fetchProjectInfo(
      cloudProjectId: any(named: 'cloudProjectId'),
      includeLatestDeployAttemptTime: any(
        named: 'includeLatestDeployAttemptTime',
      ),
    ),
  ).thenAnswer((_) async => projects.first);
  when(
    () => client.plans.getSubscriptionInfoOfProject(
      cloudProjectId: any(named: 'cloudProjectId'),
    ),
  ).thenAnswer(
    (_) async => SubscriptionInfoBuilder()
        .withPlanType(PlanType.growth)
        .withPlanDisplayName('Growth')
        .withStartDate(DateTime.utc(2024, 12, 31, 10, 20, 30))
        .withTrialEndDate(DateTime.utc(2025, 1, 14, 10, 20, 30))
        .build(),
  );
  when(
    () => client.compute.readCompute(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => ComputeInfoBuilder()
        .withSize(ComputeSizeOption.medium)
        .withMemoryMb(1024)
        .withMinInstances(1)
        .withMaxInstances(3)
        .build(),
  );
  when(
    () => client.database.readDatabase(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => DatabaseInfoBuilder()
        .withSize(DatabaseSizeOption.small)
        .withMemoryMb(2048)
        .withMinCu(0.5)
        .withMaxCu(2)
        .withStorageLimitGB(10)
        .withComputeHoursLimit(300)
        .build(),
  );
  when(
    () => client.projects.createProject(
      cloudProjectId: any(named: 'cloudProjectId'),
      projectProductName: any(named: 'projectProductName'),
      underSubscriptionId: any(named: 'underSubscriptionId'),
      source: any(named: 'source'),
    ),
  ).thenAnswer(
    (final invocation) async => ProjectBuilder()
        .withCloudProjectId(
          invocation.namedArguments[#cloudProjectId] as String,
        )
        .build(),
  );
  when(
    () => client.projects.deleteProject(
      cloudProjectId: any(named: 'cloudProjectId'),
    ),
  ).thenAnswer(
    (_) async => ProjectBuilder().withCloudProjectId(projectId).build(),
  );
  when(() => client.plans.listSubscriptions()).thenAnswer((_) async => []);
  when(
    () => client.plans.procurePlan(
      planProductName: any(named: 'planProductName'),
    ),
  ).thenAnswer((_) async => Uuid().v4obj());
  when(
    () => client.projects.inviteUser(
      cloudProjectId: any(named: 'cloudProjectId'),
      email: any(named: 'email'),
      assignRoles: any(named: 'assignRoles'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.projects.revokeUser(
      cloudProjectId: any(named: 'cloudProjectId'),
      email: any(named: 'email'),
      unassignRoles: any(named: 'unassignRoles'),
      unassignAllRoles: any(named: 'unassignAllRoles'),
    ),
  ).thenAnswer((_) async => [ProjectRole.admin.name]);
}

void _stubVariablesAndSecrets(final ClientMock client) {
  when(() => client.environmentVariables.list(any())).thenAnswer(
    (_) async => [
      EnvironmentVariable(
        name: 'LOG_LEVEL',
        value: 'info',
        cloudCapsuleId: 'test-capsule',
      ),
      EnvironmentVariable(
        name: 'REGION',
        value: 'eu-north-1',
        cloudCapsuleId: 'test-capsule',
      ),
    ],
  );
  when(
    () => client.environmentVariables.create(any(), any(), any()),
  ).thenAnswer(
    (final invocation) async => EnvironmentVariable(
      name: invocation.positionalArguments[0] as String,
      value: invocation.positionalArguments[1] as String,
      cloudCapsuleId: 'test-capsule',
    ),
  );
  when(
    () => client.environmentVariables.update(
      name: any(named: 'name'),
      value: any(named: 'value'),
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (final invocation) async => EnvironmentVariable(
      name: invocation.namedArguments[#name] as String,
      value: invocation.namedArguments[#value] as String,
      cloudCapsuleId: 'test-capsule',
    ),
  );
  when(
    () => client.environmentVariables.delete(
      name: any(named: 'name'),
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (final invocation) async => EnvironmentVariable(
      name: invocation.namedArguments[#name] as String,
      value: 'placeholder',
      cloudCapsuleId: 'test-capsule',
    ),
  );

  when(() => client.secrets.list(any())).thenAnswer(
    (_) async => [
      'SERVERPOD_PASSWORD_database',
      'SERVERPOD_PASSWORD_customPassword',
      'API_TOKEN',
    ],
  );
  when(() => client.secrets.listManaged(any())).thenAnswer(
    (_) async => [
      'SERVERPOD_PASSWORD_database',
      'SERVERPOD_PASSWORD_emailSecretHashPepper',
    ],
  );
  when(
    () => client.secrets.listBuild(any()),
  ).thenAnswer((_) async => ['SECRET_1', 'SECRET_2']);
  when(
    () => client.secrets.upsert(
      secrets: any(named: 'secrets'),
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.secrets.create(
      secrets: any(named: 'secrets'),
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.secrets.delete(
      key: any(named: 'key'),
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.secrets.upsertBuildSecret(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      secretKey: any(named: 'secretKey'),
      secretValue: any(named: 'secretValue'),
      buildSecretType: any(named: 'buildSecretType'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.secrets.deleteBuild(
      key: any(named: 'key'),
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer((_) async {});
}

void _stubDomains(final ClientMock client, {required final String projectId}) {
  when(
    () => client.customDomainName.list(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => CustomDomainNameList(
      customDomainNames: [
        CustomDomainName(
          cloudCapsuleId: projectId,
          name: 'api.example.com',
          status: DomainNameStatus.configured,
          target: DomainNameTarget.api,
          dnsRecordVerificationValue: '$projectId.api.serverpod.space',
          dnsRecordType: DnsRecordType.cname,
        ),
      ],
      defaultDomainsByTarget: {
        DomainNameTarget.api: '$projectId.api.serverpod.space',
        DomainNameTarget.insights: '$projectId.insights.serverpod.space',
        DomainNameTarget.web: '$projectId.serverpod.space',
      },
    ),
  );
  when(
    () => client.customDomainName.add(
      domainName: any(named: 'domainName'),
      target: any(named: 'target'),
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => CustomDomainNameWithDefaultDomains(
      customDomainName: CustomDomainName(
        name: 'example.com',
        status: DomainNameStatus.needsSetup,
        target: DomainNameTarget.api,
        cloudCapsuleId: projectId,
        dnsRecordVerificationValue: '$projectId.api.serverpod.space',
        dnsRecordType: DnsRecordType.cname,
      ),
      defaultDomainsByTarget: {
        DomainNameTarget.api: '$projectId.api.serverpod.space',
        DomainNameTarget.insights: '$projectId.insights.serverpod.space',
        DomainNameTarget.web: '$projectId.serverpod.space',
      },
    ),
  );
  when(
    () => client.customDomainName.remove(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      domainName: any(named: 'domainName'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.customDomainName.refreshRecord(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      domainName: any(named: 'domainName'),
    ),
  ).thenAnswer((_) async => DomainNameStatus.configured);
}

void _stubLogs(final ClientMock client, {required final String projectId}) {
  final timestamp = DateTime.utc(2024, 1, 1);
  final records = [
    LogRecordBuilder()
        .withCloudIds(projectId)
        .withRecordId('1')
        .withTimestamp(timestamp)
        .withContent('Server started')
        .withSeverity(null)
        .build(),
    LogRecordBuilder()
        .withCloudIds(projectId)
        .withRecordId('2')
        .withTimestamp(timestamp)
        .withContent('Ready to accept connections')
        .withSeverity(null)
        .build(),
    LogRecordBuilder()
        .withCloudIds(projectId)
        .withRecordId('3')
        .withTimestamp(timestamp)
        .withContent(
          '{"sessionLogId":42,"serverId":"server-instance-1",'
          '"time":"2024-01-01T00:00:00Z","logLevel":"error",'
          '"message":"Failed to connect to database","order":0,'
          '"error":"SocketException"}',
        )
        .withSeverity('ERROR')
        .build(),
  ];

  when(
    () => client.logs.fetchRecentRecords(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) => Stream.fromIterable(records));
  when(
    () => client.logs.fetchRecords(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      beforeTime: any(named: 'beforeTime'),
      afterTime: any(named: 'afterTime'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) => Stream.fromIterable(records));
  when(
    () => client.logs.fetchBuildLog(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      attemptId: any(named: 'attemptId'),
      raw: any(named: 'raw'),
    ),
  ).thenAnswer((_) => Stream.fromIterable(records));
  when(
    () => client.logs.tailRecords(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) => Stream.fromIterable(records));
}

void _stubStatusAndDeployments(
  final ClientMock client, {
  required final String projectId,
}) {
  final attemptId = Uuid().v4obj();
  final attempt = DeployAttemptBuilder()
      .withSuccessfulDeployment()
      .withCloudCapsuleId(projectId)
      .withAttemptId(attemptId)
      .withStartedAt(DateTime.utc(2024, 12, 31, 10, 20, 30))
      .withEndedAt(DateTime.utc(2024, 12, 31, 10, 20, 40))
      .build();
  final stages = [
    ...?attempt.stages,
    DeployAttemptStageBuilder()
        .withCloudCapsuleId(projectId)
        .withAttemptId(attemptId)
        .withStageType(DeployStageType.service)
        .withStageStatus(DeployProgressStatus.success)
        .withStartedAt(DateTime.utc(2024, 12, 31, 10, 20, 30))
        .withEndedAt(DateTime.utc(2024, 12, 31, 10, 20, 40))
        .build(),
  ];

  when(
    () => client.status.getCapsuleRuntimeStatus(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => CapsuleRuntimeStatus(
      status: CapsuleStatus(
        cloudCapsuleId: projectId,
        status: CapsuleState.ready,
        deployment: CapsuleDeploymentStatus(
          name: 'app',
          state: CapsuleState.ready,
          desiredReplicas: 2,
          readyReplicas: 2,
        ),
      ),
      serving: DeployAttemptSummary(
        attemptId: attemptId,
        commitHash: '8f3c2a1',
        commitMessage: 'Fix session timeout',
        branch: 'main',
        deployedBy: UserBuilder().withName('Alice').build(),
        startedAt: DateTime.utc(2024, 12, 31, 8, 20, 30),
        endedAt: DateTime.utc(2024, 12, 31, 8, 20, 40),
      ),
    ),
  );
  when(
    () => client.status.getDeployAttempts(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) async => [attempt]);
  when(
    () => client.status.getDeployAttemptId(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      attemptNumber: any(named: 'attemptNumber'),
    ),
  ).thenAnswer((_) async => attemptId);
  when(
    () => client.status.getDeployAttemptStatus(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      attemptId: any(named: 'attemptId'),
    ),
  ).thenAnswer((_) async => stages);
  when(
    () => client.capsules.redeployCapsule(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => UuidValue.raw('00000000-0000-4000-8000-000000000000'),
  );
}

void _stubDatabase(final ClientMock client) {
  when(
    () => client.database.getConnectionDetails(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => DatabaseConnection(
      host: 'localhost',
      port: 5432,
      name: 'default',
      user: 'wernher',
      requiresSsl: false,
    ),
  );
  when(
    () => client.database.listSnapshots(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => [
      DatabaseSnapshot(
        id: 'snap-1',
        name: 'nightly',
        createdAt: DateTime.utc(2026, 1, 15, 10, 30),
        manual: false,
        fullSizeBytes: 5 * 1024 * 1024,
      ),
      DatabaseSnapshot(
        id: 'snap-2',
        name: 'manual-1',
        createdAt: DateTime.utc(2026, 1, 15, 10, 30),
        manual: true,
        fullSizeBytes: 5 * 1024 * 1024,
      ),
    ],
  );
  when(
    () => client.database.getBackupSchedule(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => BackupSchedule(
      frequency: BackupFrequency.weekly,
      day: 2,
      hour: 4,
      retention: const Duration(days: 30),
    ),
  );
  when(
    () => client.database.createSuperUser(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      username: any(named: 'username'),
    ),
  ).thenAnswer((_) async => 'generated-db-password');
  when(
    () => client.database.resetDatabasePassword(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      username: any(named: 'username'),
    ),
  ).thenAnswer((_) async => 'reset-db-password');
  when(
    () => client.database.listDatabaseUsers(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => [
      DatabaseUserBuilder().withUsername('wernher').build(),
      DatabaseUserBuilder()
          .withUsername('valentina')
          .withCreatedAt(DateTime.utc(2026, 1, 15, 10, 30))
          .withPasswordReset()
          .build(),
    ],
  );
  when(
    () => client.database.deleteDatabaseUser(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      username: any(named: 'username'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.database.wipeDatabase(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.database.createSnapshot(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      name: any(named: 'name'),
      expiresAt: any(named: 'expiresAt'),
    ),
  ).thenAnswer(
    (_) async => DatabaseSnapshot(
      id: 'snap-3',
      name: 'manual-2',
      createdAt: DateTime.utc(2026, 1, 16, 9, 0),
      manual: true,
      fullSizeBytes: 5 * 1024 * 1024,
    ),
  );
  when(
    () => client.database.deleteSnapshot(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      snapshotId: any(named: 'snapshotId'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.database.setBackupSchedule(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      frequency: any(named: 'frequency'),
      day: any(named: 'day'),
      hour: any(named: 'hour'),
      retention: any(named: 'retention'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.database.enableDatabase(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.database.restoreFromSnapshot(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      snapshotId: any(named: 'snapshotId'),
    ),
  ).thenAnswer((_) async {});
}

void _stubAppBuilds(final ClientMock client) {
  final runningUploadId = Uuid().v4obj();
  final succeededUploadId = Uuid().v4obj();
  final runningAt = DateTime.now().subtract(const Duration(minutes: 2));
  final succeededAt = DateTime.now().subtract(const Duration(hours: 2));
  final builds = [
    AppBuildSummaryBuilder()
        .withUploadId(runningUploadId)
        .withPlatform(AppPlatform.ios)
        .withStatus(AppBuildStatus.running)
        .withVersionName('1.4.3')
        .withBuildNumber(null)
        .withCreatedAt(runningAt)
        .build(),
    AppBuildSummaryBuilder()
        .withUploadId(runningUploadId)
        .withPlatform(AppPlatform.android)
        .withStatus(AppBuildStatus.queued)
        .withVersionName('1.4.3')
        .withBuildNumber(null)
        .withCreatedAt(runningAt)
        .build(),
    AppBuildSummaryBuilder()
        .withUploadId(succeededUploadId)
        .withPlatform(AppPlatform.ios)
        .withVersionName('1.4.2')
        .withBuildNumber('37')
        .withCreatedAt(succeededAt)
        .build(),
    AppBuildSummaryBuilder()
        .withUploadId(succeededUploadId)
        .withPlatform(AppPlatform.android)
        .withVersionName('1.4.2')
        .withBuildNumber('37')
        .withCreatedAt(succeededAt)
        .build(),
  ];
  when(
    () => client.appBuilds.listBuilds(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      platform: any(named: 'platform'),
      limit: any(named: 'limit'),
      afterBuildId: any(named: 'afterBuildId'),
    ),
  ).thenAnswer((final invocation) async {
    final platform = invocation.namedArguments[#platform] as AppPlatform?;
    return [
      for (final build in builds)
        if (platform == null || build.platform == platform) build,
    ];
  });

  when(
    () => client.appPublishing.getSetup(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => AppPublishingSetupBuilder()
        .withAndroidStore(
          GooglePlayAccess(serviceAccountEmail: 'publisher@acme.dev'),
        )
        .build(),
  );
  when(
    () => client.appPublishing.setAndroidPackageName(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      packageName: any(named: 'packageName'),
    ),
  ).thenAnswer((_) async => AppPublishingSetupBuilder().build());
  when(
    () => client.appPublishing.setIosBundleId(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      bundleId: any(named: 'bundleId'),
    ),
  ).thenAnswer((_) async => AppPublishingSetupBuilder().build());
  when(
    () => client.appBuilds.getLatestBuilds(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
    ),
  ).thenAnswer(
    (_) async => [
      AppBuildSummaryBuilder()
          .withUploadId(succeededUploadId)
          .withPlatform(AppPlatform.ios)
          .withVersionName('1.4.2')
          .withBuildNumber('37')
          .withCreatedAt(succeededAt.subtract(const Duration(minutes: 15)))
          .withStartedAt(succeededAt.subtract(const Duration(minutes: 14)))
          .withEndedAt(succeededAt)
          .build(),
      AppBuildSummaryBuilder()
          .withUploadId(runningUploadId)
          .withPlatform(AppPlatform.android)
          .withStatus(AppBuildStatus.failed)
          .withVersionName('1.4.3')
          .withBuildNumber(null)
          .withMessage('Gradle task assembleRelease failed.')
          .withFailureReason(AppBuildFailureReason.compileFailed)
          .withCreatedAt(runningAt)
          .withStartedAt(runningAt)
          .withEndedAt(runningAt)
          .build(),
    ],
  );

  final ios = AppBuildSummaryBuilder()
      .withPlatform(AppPlatform.ios)
      .withStatus(AppBuildStatus.succeeded)
      .build();

  when(
    () => client.appBuilds.getUploadBuilds(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      uploadId: any(named: 'uploadId'),
    ),
  ).thenAnswer((_) async => [ios]);
  when(
    () => client.appBuilds.tailBuild(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      buildId: any(named: 'buildId'),
    ),
  ).thenAnswer(
    (_) => Stream.value(
      AppBuildDetailBuilder().withBuild(ios).withSteps([
        AppBuildStepInfoBuilder()
            .withIndex(0)
            .withName('Build iOS app')
            .build(),
        AppBuildStepInfoBuilder().withIndex(1).withName('Publishing').build(),
      ]).build(),
    ),
  );
  when(
    () => client.appBuilds.getStepLog(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      buildId: any(named: 'buildId'),
      stepIndex: any(named: 'stepIndex'),
    ),
  ).thenAnswer((invocation) async {
    final stepIndex = invocation.namedArguments[#stepIndex] as int;
    return stepIndex == 0
        ? 'Running pod install\nBuilding Runner.app for release\n'
        : 'Uploading Runner.ipa to TestFlight\n';
  });
}

void _stubStorage(final ClientMock client) {
  when(
    () =>
        client.bucket.listBuckets(cloudCapsuleId: any(named: 'cloudCapsuleId')),
  ).thenAnswer(
    (_) async => [
      BucketResourceBuilder()
          .withStorageId('private')
          .withVisibility(BucketVisibility.private)
          .build(),
      BucketResourceBuilder()
          .withStorageId('public')
          .withVisibility(BucketVisibility.public)
          .build(),
    ],
  );
  when(
    () => client.bucket.createBucket(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      storageId: any(named: 'storageId'),
      visibility: any(named: 'visibility'),
    ),
  ).thenAnswer((final invocation) async {
    return BucketResourceBuilder()
        .withStorageId(invocation.namedArguments[#storageId] as String)
        .withVisibility(
          invocation.namedArguments[#visibility] as BucketVisibility,
        )
        .build();
  });
  when(
    () => client.bucket.deleteBucket(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      storageId: any(named: 'storageId'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.bucketObjects.listFiles(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      storageId: any(named: 'storageId'),
      prefix: any(named: 'prefix'),
      pageToken: any(named: 'pageToken'),
    ),
  ).thenAnswer(
    (_) async => BucketFileListing(
      files: [
        BucketFileBuilder()
            .withName('docs/report.pdf')
            .withSizeBytes(1500000)
            .build(),
        BucketFileBuilder()
            .withName('avatars/u1.png')
            .withSizeBytes(34000)
            .build(),
      ],
    ),
  );
  when(
    () => client.bucketObjects.createUploadDescription(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      storageId: any(named: 'storageId'),
      path: any(named: 'path'),
    ),
  ).thenAnswer((_) async => UploadDescriptionBuilder().build());
  when(
    () => client.bucketObjects.getDownloadUrl(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      storageId: any(named: 'storageId'),
      path: any(named: 'path'),
    ),
  ).thenAnswer((_) async => 'https://signed.example/report.pdf');
  when(
    () => client.bucketObjects.deleteFile(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      storageId: any(named: 'storageId'),
      path: any(named: 'path'),
    ),
  ).thenAnswer((_) async {});
}

void _stubAdmin(final ClientMock client, {required final String projectId}) {
  when(
    () => client.adminUsers.listUsers(
      cloudProjectId: any(named: 'cloudProjectId'),
      ofAccountStatus: any(named: 'ofAccountStatus'),
      includeArchived: any(named: 'includeArchived'),
    ),
  ).thenAnswer(
    (_) async => [
      UserBuilder()
          .withEmail('test@example.com')
          .withCreatedAt(DateTime.utc(2025, 7, 2, 11))
          .withAccountStatus(UserAccountStatus.registered)
          .build(),
      UserBuilder()
          .withEmail('invited@example.com')
          .withCreatedAt(DateTime.utc(2025, 7, 2, 12))
          .withAccountStatus(UserAccountStatus.invited)
          .build(),
    ],
  );
  when(
    () => client.adminProcurement.listProcuredProducts(
      userEmail: any(named: 'userEmail'),
    ),
  ).thenAnswer((_) async => [('starter', 'PlanProduct')]);
  when(
    () => client.adminProjects.listAdminProjectsInfo(
      includeArchived: any(named: 'includeArchived'),
      includeLatestDeployAttemptTime: any(
        named: 'includeLatestDeployAttemptTime',
      ),
      includePaymentsStatus: any(named: 'includePaymentsStatus'),
      filter: any(named: 'filter'),
    ),
  ).thenAnswer(
    (_) => Stream.fromIterable([
      AdminProjectInfoBuilder()
          .withProject(
            ProjectBuilder()
                .withCreatedAt(DateTime.utc(2025, 7, 2, 11))
                .withCloudProjectId(projectId)
                .withUserOwner(
                  UserBuilder().withEmail('test@example.com').build(),
                ),
          )
          .withSubscriptionId('orb_sub_book')
          .withFirstInvoicePaidAt(DateTime.utc(2026, 2, 15))
          .withFirstPaidInvoiceId('inv-first')
          .withGracePeriodInvoiceId('inv-grace')
          .withGracePeriodSuspendAt(DateTime.utc(2026, 3, 25))
          .withGracePeriodConcludedAt(DateTime.utc(2026, 3, 25))
          .build(),
    ]),
  );
  when(
    () => client.adminUsers.inviteUser(email: any(named: 'email')),
  ).thenAnswer((_) async {});
  when(
    () => client.adminUsers.attachUser(
      cloudProjectId: any(named: 'cloudProjectId'),
      email: any(named: 'email'),
      assignRoles: any(named: 'assignRoles'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.adminUsers.detachUser(
      cloudProjectId: any(named: 'cloudProjectId'),
      email: any(named: 'email'),
      unassignRoles: any(named: 'unassignRoles'),
      unassignAllRoles: any(named: 'unassignAllRoles'),
    ),
  ).thenAnswer((_) async => ['admin']);
  when(
    () => client.adminUsers.getUser(
      email: any(named: 'email'),
      includeArchived: any(named: 'includeArchived'),
    ),
  ).thenAnswer(
    (_) async => UserBuilder()
        .withEmail('test@example.com')
        .withCreatedAt(DateTime.utc(2025, 7, 2, 11))
        .withAccountStatus(UserAccountStatus.registered)
        .build(),
  );
  when(
    () => client.adminUsers.getUserStatus(
      email: any(named: 'email'),
      ownerId: any(named: 'ownerId'),
      includeArchived: any(named: 'includeArchived'),
    ),
  ).thenAnswer((_) async => AdminUserStatusBuilder().build());
  when(
    () => client.adminProjects.getProjectStatus(
      cloudProjectId: any(named: 'cloudProjectId'),
    ),
  ).thenAnswer(
    (_) async => AdminProjectInfoBuilder()
        .withInvoicingThreshold('50.00')
        .withFirstInvoicePaidAt(DateTime.utc(2026, 2, 15))
        .withFirstPaidInvoiceId('inv-first')
        .withGracePeriodInvoiceId('inv-grace')
        .withGracePeriodSuspendAt(DateTime.utc(2026, 3, 25))
        .withGracePeriodConcludedAt(DateTime.utc(2026, 3, 25))
        .build(),
  );
  when(
    () => client.adminProjects.deleteProject(
      cloudProjectId: any(named: 'cloudProjectId'),
    ),
  ).thenAnswer(
    (_) async => ProjectBuilder().withCloudProjectId(projectId).build(),
  );
  when(
    () => client.adminProjects.suspendProject(
      cloudProjectId: any(named: 'cloudProjectId'),
    ),
  ).thenAnswer(
    (_) async => ProjectBuilder()
        .withCloudProjectId(projectId)
        .withSuspended(ProjectSuspensionReason.manual)
        .build(),
  );
  when(
    () => client.adminProjects.reactivateProject(
      cloudProjectId: any(named: 'cloudProjectId'),
    ),
  ).thenAnswer(
    (_) async => ProjectBuilder().withCloudProjectId(projectId).build(),
  );
  when(
    () => client.adminProjects.changeProjectOwner(
      cloudProjectId: any(named: 'cloudProjectId'),
      newOwnerId: any(named: 'newOwnerId'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.adminProjects.updateProjectProfile(
      cloudProjectId: any(named: 'cloudProjectId'),
      profile: any(named: 'profile'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.adminGrants.setCapsuleGrant(
      cloudCapsuleId: any(named: 'cloudCapsuleId'),
      grant: any(named: 'grant'),
      amount: any(named: 'amount'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.adminProjects.reprocureExistingProject(
      cloudProjectId: any(named: 'cloudProjectId'),
      profile: any(named: 'profile'),
    ),
  ).thenAnswer(
    (_) async => UuidValue.fromString('11111111-1111-4111-8111-111111111111'),
  );
  when(
    () => client.adminProcurement.procurePlan(
      userEmail: any(named: 'userEmail'),
      planProductName: any(named: 'planProductName'),
      planProductVersion: any(named: 'planProductVersion'),
      trialPeriodOverride: any(named: 'trialPeriodOverride'),
      overrideChecks: any(named: 'overrideChecks'),
    ),
  ).thenAnswer((_) async => Uuid().v4obj());
  when(
    () => client.adminProcurement.cancelPlan(
      userEmail: any(named: 'userEmail'),
      subscriptionId: any(named: 'subscriptionId'),
      cloudProjectId: any(named: 'cloudProjectId'),
      terminateImmediately: any(named: 'terminateImmediately'),
    ),
  ).thenAnswer((_) async {});
  when(
    () => client.adminUpdatePlan.listOrbPlans(),
  ).thenAnswer((_) async => ['starter', 'growth']);
  when(
    () => client.adminUpdatePlan.updateOrbPlan(
      externalPlanId: any(named: 'externalPlanId'),
    ),
  ).thenAnswer((_) async => {'appliedVersion': '2025-03-01-v2'});
  when(
    () =>
        client.adminBilling.reissueInvoice(invoiceId: any(named: 'invoiceId')),
  ).thenAnswer((_) async => {'invoiceId': 'inv_1', 'outcome': 'issued'});
  when(
    () => client.adminBilling.recordPaymentFailed(
      invoiceId: any(named: 'invoiceId'),
    ),
  ).thenAnswer((_) async => {'invoiceId': 'inv_1', 'outcome': 'recorded'});
  when(
    () => client.adminBilling.setMissingUsageSpendCaps(
      offset: any(named: 'offset'),
      limit: any(named: 'limit'),
      dryRun: any(named: 'dryRun'),
    ),
  ).thenAnswer(
    (_) async => [
      {'subscriptionId': 'sub_1', 'outcome': 'dryRun', 'reason': ''},
      {
        'subscriptionId': 'sub_2',
        'outcome': 'skipped',
        'reason': 'Subscription has a usage spend cap',
      },
    ],
  );
  when(
    () => client.adminVouchers.createVoucher(
      code: any(named: 'code'),
      name: any(named: 'name'),
      creditAmountCents: any(named: 'creditAmountCents'),
      paysForItemIds: any(named: 'paysForItemIds'),
      redeemableFrom: any(named: 'redeemableFrom'),
      redeemableUntil: any(named: 'redeemableUntil'),
      creditLifetimeDays: any(named: 'creditLifetimeDays'),
      creditExpiresBy: any(named: 'creditExpiresBy'),
      maxRedemptions: any(named: 'maxRedemptions'),
      maxRedemptionsPerOwner: any(named: 'maxRedemptionsPerOwner'),
      labels: any(named: 'labels'),
    ),
  ).thenAnswer(
    (_) async => AdminVoucherBuilder()
        .withPaysForItemIds(['starterFee', 'growthFee'])
        .withCreditLifetimeDays(95)
        .build(),
  );
  when(
    () => client.adminVouchers.listVouchers(
      includeArchived: any(named: 'includeArchived'),
    ),
  ).thenAnswer(
    (final invocation) async => [
      AdminVoucherBuilder()
          .withPaysForItemIds(['starterFee', 'growthFee'])
          .withCreditLifetimeDays(95)
          .withRedeemableUntil(DateTime.utc(2026, 12, 31, 23, 59))
          .withMaxRedemptions(100)
          .withRedemptionCount(3)
          .build(),
      if (invocation.namedArguments[#includeArchived] == true)
        AdminVoucherBuilder()
            .withCode('OLD')
            .withName('Old offer')
            .withCreditAmountCents(2500)
            .withArchived()
            .build(),
    ],
  );
  when(
    () => client.adminVouchers.archiveVoucher(code: any(named: 'code')),
  ).thenAnswer(
    (_) async => AdminVoucherBuilder()
        .withCode('OLD')
        .withName('Old offer')
        .withCreditAmountCents(2500)
        .withArchived()
        .build(),
  );
  when(() => client.adminProjects.redeployCapsule(any())).thenAnswer(
    (_) async => UuidValue.raw('00000000-0000-4000-8000-000000000000'),
  );
  when(() => client.adminTest.pushNotification(any())).thenAnswer((_) async {});
  final backfillCalls = [
    {
      'owners': 1250,
      'project-lifecycle': 40,
      'dropped': 0,
      'done': 0,
      'busy': 0,
      'waitSeconds': 0,
    },
    {
      'owner': 12,
      'subscription': 85,
      'deploy': 14210,
      'dropped': 1,
      'done': 1,
      'busy': 0,
      'waitSeconds': 0,
    },
  ];
  var backfillCall = 0;
  when(() => client.adminMigration.backfillAnalyticsEvents()).thenAnswer(
    (_) async => backfillCalls[backfillCall++ % backfillCalls.length],
  );
  final recordEndsCalls = [
    {
      'recorded': 80,
      'published': 0,
      'failed': 0,
      'remaining': 35,
      'lastAllocationId': 812,
    },
    {
      'recorded': 35,
      'published': 21,
      'failed': 0,
      'remaining': 0,
      'lastAllocationId': 904,
    },
  ];
  var recordEndsCall = 0;
  when(
    () => client.adminMigration.recordSubscriptionEnds(
      afterAllocationId: any(named: 'afterAllocationId'),
    ),
  ).thenAnswer(
    (_) async => recordEndsCalls[recordEndsCall++ % recordEndsCalls.length],
  );
}
