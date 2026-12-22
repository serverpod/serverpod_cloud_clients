/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:ground_control_client/src/protocol/domains/app_builds/models/app_platform.dart'
    as _id4pe5bk;
import 'package:ground_control_client/src/protocol/domains/app_builds/models/upcoming_app_platform.dart'
    as _i4oajha3;
import 'package:ground_control_client/src/protocol/domains/billing/models/payment_method.dart'
    as _itisjjd4;
import 'package:ground_control_client/src/protocol/domains/buckets/models/bucket_resource.dart'
    as _itj7xmug;
import 'package:ground_control_client/src/protocol/domains/databases/models/database_snapshot.dart'
    as _ia6js50c;
import 'package:ground_control_client/src/protocol/domains/databases/models/database_user.dart'
    as _iztc790o;
import 'package:ground_control_client/src/protocol/domains/environment_variables/models/variable.dart'
    as _i82frs35;
import 'package:ground_control_client/src/protocol/domains/metrics/models/pod_resource_series.dart'
    as _ie2iiqds;
import 'package:ground_control_client/src/protocol/domains/products/models/plan_info.dart'
    as _ibsngdn1;
import 'package:ground_control_client/src/protocol/domains/products/models/subscription_info.dart'
    as _i2pv1k63;
import 'package:ground_control_client/src/protocol/domains/projects/models/project.dart'
    as _iavjecni;
import 'package:ground_control_client/src/protocol/domains/projects/models/project_role.dart'
    as _io9j0but;
import 'package:ground_control_client/src/protocol/domains/projects/models/role.dart'
    as _iavafiww;
import 'package:ground_control_client/src/protocol/domains/status/models/deploy_attempt.dart'
    as _i51mvi6s;
import 'package:ground_control_client/src/protocol/domains/status/models/deploy_attempt_stage.dart'
    as _iy77socp;
import 'package:ground_control_client/src/protocol/domains/store_connections/models/store_connection.dart'
    as _ibvsp6v6;
import 'package:ground_control_client/src/protocol/domains/users/models/user.dart'
    as _ibu0ogga;
import 'package:ground_control_client/src/protocol/features/admin/models/admin_voucher.dart'
    as _i0pr0suh;
import 'package:ground_control_client/src/protocol/features/app_builds/models/app_build_artifact.dart'
    as _i7xp31jp;
import 'package:ground_control_client/src/protocol/features/app_builds/models/app_build_summary.dart'
    as _iy6jkon8;
import 'package:ground_control_client/src/protocol/features/auth/models/accepted_terms_dto.dart'
    as _irrma5ts;
import 'package:ground_control_client/src/protocol/features/auth/models/auth_token_info.dart'
    as _i9cx54ed;
import 'package:ground_control_client/src/protocol/features/auth/models/required_terms.dart'
    as _iu79vy7r;
import 'package:ground_control_client/src/protocol/features/projects/models/project_info/project_info.dart'
    as _ixukenxa;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'domains/app_builds/models/app_build_failure_reason.dart' as _icfmd76l;
import 'domains/app_builds/models/app_build_stage.dart' as _inzpzayi;
import 'domains/app_builds/models/app_build_status.dart' as _i8s6tf8y;
import 'domains/app_builds/models/app_build_step_status.dart' as _iy5t3gwf;
import 'domains/app_builds/models/app_platform.dart' as _ij8v08n4;
import 'domains/app_builds/models/upcoming_app_platform.dart' as _icxgs6ao;
import 'domains/billing/models/billing_customer_type.dart' as _i4m2a6uw;
import 'domains/billing/models/billing_info.dart' as _i7vhubyw;
import 'domains/billing/models/billing_mapping_type.dart' as _i0j2fm74;
import 'domains/billing/models/events/invoice_cause.dart' as _izs8n7t0;
import 'domains/billing/models/events/owner_cause.dart' as _iry9161d;
import 'domains/billing/models/events/subscription_cause.dart' as _iode8lcu;
import 'domains/billing/models/events/voucher_cause.dart' as _ik7ph1qq;
import 'domains/billing/models/owner.dart' as _i7df4v4i;
import 'domains/billing/models/payment_method.dart' as _ikeafg5a;
import 'domains/billing/models/payment_method_card.dart' as _i4cauyzh;
import 'domains/billing/models/payment_setup_intent.dart' as _iq0xsybs;
import 'domains/billing/models/usage_spend_cap.dart' as _ifggdq24;
import 'domains/billing/models/vat_validation_status.dart' as _ikswfkzs;
import 'domains/billing/models/voucher_status.dart' as _i676zbak;
import 'domains/buckets/models/bucket_access_revocation_reason.dart'
    as _i2gsen8i;
import 'domains/buckets/models/bucket_file.dart' as _i8dv9s28;
import 'domains/buckets/models/bucket_file_listing.dart' as _ixt62bhu;
import 'domains/buckets/models/bucket_provider.dart' as _i8eu07u2;
import 'domains/buckets/models/bucket_resource.dart' as _ikzjts3s;
import 'domains/buckets/models/bucket_service_account.dart' as _it8lkrr1;
import 'domains/buckets/models/bucket_service_account_status.dart' as _i3vivpe2;
import 'domains/buckets/models/bucket_status.dart' as _isqha6b2;
import 'domains/buckets/models/bucket_visibility.dart' as _in5j38rp;
import 'domains/capsules/exceptions/no_prior_deployment_exception.dart'
    as _ixm27pxa;
import 'domains/capsules/models/capsule.dart' as _ibqxrsez;
import 'domains/capsules/models/capsule_resource_config.dart' as _ilh5zv14;
import 'domains/capsules/models/compute_info.dart' as _i2jsgnwd;
import 'domains/capsules/models/compute_size_option.dart' as _isncq5hp;
import 'domains/capsules/models/pending_config_changes.dart' as _itt1bys3;
import 'domains/custom_domains/models/custom_domain_name.dart' as _iheq245y;
import 'domains/custom_domains/models/dns_record_type.dart' as _ib41h1pi;
import 'domains/custom_domains/models/domain_name_status.dart' as _ire28wq9;
import 'domains/custom_domains/models/domain_name_target.dart' as _i8py5gak;
import 'domains/databases/exceptions/database_snapshot_limit_exception.dart'
    as _io3hi6yc;
import 'domains/databases/models/backup_frequency.dart' as _ifv8l1c3;
import 'domains/databases/models/backup_schedule.dart' as _iy6lcw8y;
import 'domains/databases/models/database_connection.dart' as _ipqxgh3i;
import 'domains/databases/models/database_info.dart' as _islskkwv;
import 'domains/databases/models/database_provider.dart' as _iptvro4o;
import 'domains/databases/models/database_quota.dart' as _inz8j88p;
import 'domains/databases/models/database_resource.dart' as _i49mcfnh;
import 'domains/databases/models/database_scaling.dart' as _i6xy85up;
import 'domains/databases/models/database_size.dart' as _ifxd5ia6;
import 'domains/databases/models/database_snapshot.dart' as _i1q8jyc7;
import 'domains/databases/models/database_user.dart' as _iiqkhpys;
import 'domains/environment_variables/models/variable.dart' as _i7s8kwes;
import 'domains/events/models/internal_event_metadata.dart' as _iluqokqv;
import 'domains/logs/models/log_record.dart' as _iwt7hqgw;
import 'domains/metrics/models/capsule_network_series.dart' as _izgm68si;
import 'domains/metrics/models/database_metrics.dart' as _ifq3txzx;
import 'domains/metrics/models/database_metrics_status.dart' as _ihqubfzc;
import 'domains/metrics/models/metric_sample.dart' as _ixjvnalq;
import 'domains/metrics/models/metrics_range.dart' as _igwmelc6;
import 'domains/metrics/models/pod_resource_series.dart' as _ia30stxm;
import 'domains/metrics/models/response_class_series.dart' as _i9u2had9;
import 'domains/products/models/compute_catalog_info.dart' as _i6f96f3s;
import 'domains/products/models/compute_product_info.dart' as _ixsx3y2g;
import 'domains/products/models/compute_scaling_info.dart' as _ijiweskq;
import 'domains/products/models/concurrent_subscription_update_exception.dart'
    as _ik99pp4r;
import 'domains/products/models/database_catalog_info.dart' as _i1kxda18;
import 'domains/products/models/database_product_info.dart' as _ie5edybc;
import 'domains/products/models/database_scaling_info.dart' as _i7kd6f8h;
import 'domains/products/models/plan_info.dart' as _ioxhthdl;
import 'domains/products/models/plan_type.dart' as _iagjhgs9;
import 'domains/products/models/product_billing_status.dart' as _ica2axta;
import 'domains/products/models/product_type.dart' as _is6epy3v;
import 'domains/products/models/project_product_info.dart' as _iwmabm4s;
import 'domains/products/models/subscription_info.dart' as _iera5yzg;
import 'domains/projects/models/project.dart' as _immj5l46;
import 'domains/projects/models/project_creation_source.dart' as _ic44wz71;
import 'domains/projects/models/project_lifecycle_cause.dart' as _iw7cdie6;
import 'domains/projects/models/project_lifecycle_status.dart' as _isxdwq0u;
import 'domains/projects/models/project_list_filter.dart' as _ii3ojtfm;
import 'domains/projects/models/project_role.dart' as _i58d5zzr;
import 'domains/projects/models/project_suspension_reason.dart' as _iyeoiytn;
import 'domains/projects/models/role.dart' as _iw41fb37;
import 'domains/projects/models/user_role_membership.dart' as _icd2sct1;
import 'domains/secrets/models/build_secret_type.dart' as _ikwy8e1b;
import 'domains/secrets/models/secret_resource.dart' as _i3g0ekuz;
import 'domains/secrets/models/secret_type.dart' as _immhj4v3;
import 'domains/secrets/models/stored_secret_version.dart' as _i7kzg109;
import 'domains/status/models/capsule_deployment_status.dart' as _im62j85v;
import 'domains/status/models/capsule_revision.dart' as _i3wrl47t;
import 'domains/status/models/capsule_state.dart' as _in4d44nu;
import 'domains/status/models/capsule_status.dart' as _icnre768;
import 'domains/status/models/deploy_attempt.dart' as _iov43xof;
import 'domains/status/models/deploy_attempt_kind.dart' as _iya32tlj;
import 'domains/status/models/deploy_attempt_stage.dart' as _iwfg38ma;
import 'domains/status/models/deploy_progress_status.dart' as _i7neienr;
import 'domains/status/models/deploy_stage_type.dart' as _imfv08in;
import 'domains/status/models/events/deploy_cause.dart' as _i5bwr1bn;
import 'domains/store_connections/models/store_connection.dart' as _inynab3f;
import 'domains/store_connections/models/store_credential.dart' as _ipat6207;
import 'domains/store_connections/models/store_credential_info.dart'
    as _i1a97vwb;
import 'domains/store_connections/models/store_type.dart' as _i8gm9lx9;
import 'domains/users/models/accepted_terms.dart' as _if5r4f3f;
import 'domains/users/models/auth_referrer.dart' as _iw0d3v4e;
import 'domains/users/models/auth_source.dart' as _i10ygl5a;
import 'domains/users/models/events/account_cause.dart' as _id23u3ft;
import 'domains/users/models/events/auth_cause.dart' as _i5oxzvt4;
import 'domains/users/models/events/auth_revocation_scope.dart' as _izu6vt31;
import 'domains/users/models/events/auth_session_type.dart' as _ixgtavg7;
import 'domains/users/models/terms.dart' as _ipgl7nku;
import 'domains/users/models/user.dart' as _iz26r0wp;
import 'domains/users/models/user_account_status.dart' as _iu2mqg52;
import 'domains/users/models/user_label.dart' as _iptirt7i;
import 'domains/users/models/user_label_mapping.dart' as _im281b2u;
import 'features/admin/models/admin_project_info.dart' as _io29g54w;
import 'features/admin/models/admin_user_owner_status.dart' as _ijuf7cd8;
import 'features/admin/models/admin_user_project_membership.dart' as _inhawksa;
import 'features/admin/models/admin_user_status.dart' as _iebexyj8;
import 'features/admin/models/admin_voucher.dart' as _iwizwi49;
import 'features/admin/models/payments_invoice_status.dart' as _iu1ze8tv;
import 'features/admin/models/payments_status.dart' as _iw02lteh;
import 'features/app_builds/exceptions/android_signing_already_set_exception.dart'
    as _iv09xi1m;
import 'features/app_builds/exceptions/app_build_allowance_exceeded_exception.dart'
    as _ikq3sgbj;
import 'features/app_builds/exceptions/app_platform_not_set_up_exception.dart'
    as _izin2q4a;
import 'features/app_builds/exceptions/app_publishing_disabled_exception.dart'
    as _ijed0rq9;
import 'features/app_builds/models/android_publishing_setup.dart' as _i0oah05k;
import 'features/app_builds/models/android_signing.dart' as _iife4rxz;
import 'features/app_builds/models/app_build_artifact.dart' as _i652pele;
import 'features/app_builds/models/app_build_artifact_kind.dart' as _i1ny4oxc;
import 'features/app_builds/models/app_build_detail.dart' as _iyqovlj1;
import 'features/app_builds/models/app_build_ref.dart' as _i8bymbss;
import 'features/app_builds/models/app_build_step_info.dart' as _izrhxmsy;
import 'features/app_builds/models/app_build_step_log.dart' as _ihsn401r;
import 'features/app_builds/models/app_build_summary.dart' as _iyi5usgc;
import 'features/app_builds/models/app_build_usage.dart' as _i404f45k;
import 'features/app_builds/models/app_builds_upload.dart' as _ig1623xk;
import 'features/app_builds/models/app_identifier_change.dart' as _iont5uuo;
import 'features/app_builds/models/app_publishing_setup.dart' as _i2sj9x5l;
import 'features/app_builds/models/app_store_access.dart' as _iyc8rxjv;
import 'features/app_builds/models/generated_android_keystore.dart'
    as _ijctux07;
import 'features/app_builds/models/google_play_access.dart' as _ikj2epgu;
import 'features/app_builds/models/ios_bundle_id_registration.dart'
    as _i10kzmhu;
import 'features/app_builds/models/ios_bundle_id_registration_status.dart'
    as _inh3r59f;
import 'features/app_builds/models/ios_publishing_setup.dart' as _ixfxvxdd;
import 'features/app_builds/models/ios_signing.dart' as _ix6c9g8d;
import 'features/auth/exceptions/email_method_blocked_exception.dart'
    as _ihqdfodo;
import 'features/auth/exceptions/user_account_registration_denied_exception.dart'
    as _ilk02hh2;
import 'features/auth/models/accepted_terms_dto.dart' as _i8z78m78;
import 'features/auth/models/auth_token_info.dart' as _ic6o6jk9;
import 'features/auth/models/required_terms.dart' as _il367b51;
import 'features/billing/exceptions/usage_spend_cap_denied_exception.dart'
    as _i8767p8s;
import 'features/billing/exceptions/voucher_redemption_denied_exception.dart'
    as _ibykmik2;
import 'features/billing/exceptions/voucher_redemption_denied_reason.dart'
    as _ixkkqqw3;
import 'features/billing/models/redeemed_voucher.dart' as _icy9c8g7;
import 'features/buckets/exceptions/bucket_access_revoked_exception.dart'
    as _igte1e9r;
import 'features/buckets/exceptions/bucket_rate_limit_exceeded_exception.dart'
    as _izuy2njw;
import 'features/buckets/exceptions/bucket_storage_identity_unavailable_exception.dart'
    as _ih9vxrpp;
import 'features/custom_domains/exceptions/dns_verification_failed_exception.dart'
    as _in5svsiw;
import 'features/custom_domains/models/custom_domain_name_list.dart'
    as _iw8cnhxy;
import 'features/custom_domains/models/view_models/custom_domain_name_with_default_domains.dart'
    as _ivf1sqm0;
import 'features/deploy/exceptions/upload_too_large_exception.dart'
    as _ihvk6o6z;
import 'features/insights/models/insights_connection_detail.dart' as _irxldgjy;
import 'features/platform/models/dart_sdk_version.dart' as _ixr2s32y;
import 'features/platform/models/dart_sdk_version_policy.dart' as _iv0kay60;
import 'features/projects/models/project_config.dart' as _ib7pq1fg;
import 'features/projects/models/project_info/project_info.dart' as _i0cd290p;
import 'features/projects/models/project_info/timestamp.dart' as _iaa2toio;
import 'features/projects/models/project_profile_update.dart' as _id87teh5;
import 'features/status/exceptions/capsule_status_unavailable_exception.dart'
    as _iglg9o3u;
import 'features/status/models/capsule_runtime_status.dart' as _ivmk5dq6;
import 'features/status/models/deploy_attempt_summary.dart' as _iewvz7zd;
import 'shared/exceptions/models/billing_account_busy_exception.dart'
    as _ilp6qxt4;
import 'shared/exceptions/models/billing_info_incomplete_exception.dart'
    as _iftewfwx;
import 'shared/exceptions/models/dart_sdk_unsupported_constraint_exception.dart'
    as _iv8o207k;
import 'shared/exceptions/models/duplicate_entry_exception.dart' as _inn0ooo2;
import 'shared/exceptions/models/invalid_value_exception.dart' as _i8kl75v5;
import 'shared/exceptions/models/no_customer_billing_type_exception.dart'
    as _ijqib2z2;
import 'shared/exceptions/models/no_subscription_exception.dart' as _i8k8a030;
import 'shared/exceptions/models/not_found_exception.dart' as _iffy9d8d;
import 'shared/exceptions/models/plan_change_denied_exception.dart'
    as _iawp7ytp;
import 'shared/exceptions/models/plan_change_denied_reason.dart' as _iwnitgrm;
import 'shared/exceptions/models/procurement_cancellation_exception.dart'
    as _ijkhxmuq;
import 'shared/exceptions/models/procurement_denied_exception.dart'
    as _iw0gwwvc;
import 'shared/exceptions/models/procurement_denied_reason.dart' as _iibx2ckv;
import 'shared/exceptions/models/project_suspended_exception.dart' as _iz0vc58a;
import 'shared/exceptions/models/unauthenticated_exception.dart' as _i8itwzl1;
import 'shared/exceptions/models/unauthorized_exception.dart' as _is3nd795;
import 'shared/exceptions/models/usage_spend_cap_denied_reason.dart'
    as _i0pso5ji;
import 'shared/models/http_response_class.dart' as _is21hzeq;
import 'shared/models/serverpod_region.dart' as _i3qziuyp;
import 'shared/pubsub/registry/pubsub_entry.dart' as _i1i04ivn;
export 'domains/app_builds/models/app_build_failure_reason.dart';
export 'domains/app_builds/models/app_build_stage.dart';
export 'domains/app_builds/models/app_build_status.dart';
export 'domains/app_builds/models/app_build_step_status.dart';
export 'domains/app_builds/models/app_platform.dart';
export 'domains/app_builds/models/upcoming_app_platform.dart';
export 'domains/billing/models/billing_customer_type.dart';
export 'domains/billing/models/billing_info.dart';
export 'domains/billing/models/billing_mapping_type.dart';
export 'domains/billing/models/events/invoice_cause.dart';
export 'domains/billing/models/events/owner_cause.dart';
export 'domains/billing/models/events/subscription_cause.dart';
export 'domains/billing/models/events/voucher_cause.dart';
export 'domains/billing/models/owner.dart';
export 'domains/billing/models/payment_method.dart';
export 'domains/billing/models/payment_method_card.dart';
export 'domains/billing/models/payment_setup_intent.dart';
export 'domains/billing/models/usage_spend_cap.dart';
export 'domains/billing/models/vat_validation_status.dart';
export 'domains/billing/models/voucher_status.dart';
export 'domains/buckets/models/bucket_access_revocation_reason.dart';
export 'domains/buckets/models/bucket_file.dart';
export 'domains/buckets/models/bucket_file_listing.dart';
export 'domains/buckets/models/bucket_provider.dart';
export 'domains/buckets/models/bucket_resource.dart';
export 'domains/buckets/models/bucket_service_account.dart';
export 'domains/buckets/models/bucket_service_account_status.dart';
export 'domains/buckets/models/bucket_status.dart';
export 'domains/buckets/models/bucket_visibility.dart';
export 'domains/capsules/exceptions/no_prior_deployment_exception.dart';
export 'domains/capsules/models/capsule.dart';
export 'domains/capsules/models/capsule_resource_config.dart';
export 'domains/capsules/models/compute_info.dart';
export 'domains/capsules/models/compute_size_option.dart';
export 'domains/capsules/models/pending_config_changes.dart';
export 'domains/custom_domains/models/custom_domain_name.dart';
export 'domains/custom_domains/models/dns_record_type.dart';
export 'domains/custom_domains/models/domain_name_status.dart';
export 'domains/custom_domains/models/domain_name_target.dart';
export 'domains/databases/exceptions/database_snapshot_limit_exception.dart';
export 'domains/databases/models/backup_frequency.dart';
export 'domains/databases/models/backup_schedule.dart';
export 'domains/databases/models/database_connection.dart';
export 'domains/databases/models/database_info.dart';
export 'domains/databases/models/database_provider.dart';
export 'domains/databases/models/database_quota.dart';
export 'domains/databases/models/database_resource.dart';
export 'domains/databases/models/database_scaling.dart';
export 'domains/databases/models/database_size.dart';
export 'domains/databases/models/database_snapshot.dart';
export 'domains/databases/models/database_user.dart';
export 'domains/environment_variables/models/variable.dart';
export 'domains/events/models/internal_event_metadata.dart';
export 'domains/logs/models/log_record.dart';
export 'domains/metrics/models/capsule_network_series.dart';
export 'domains/metrics/models/database_metrics.dart';
export 'domains/metrics/models/database_metrics_status.dart';
export 'domains/metrics/models/metric_sample.dart';
export 'domains/metrics/models/metrics_range.dart';
export 'domains/metrics/models/pod_resource_series.dart';
export 'domains/metrics/models/response_class_series.dart';
export 'domains/products/models/compute_catalog_info.dart';
export 'domains/products/models/compute_product_info.dart';
export 'domains/products/models/compute_scaling_info.dart';
export 'domains/products/models/concurrent_subscription_update_exception.dart';
export 'domains/products/models/database_catalog_info.dart';
export 'domains/products/models/database_product_info.dart';
export 'domains/products/models/database_scaling_info.dart';
export 'domains/products/models/plan_info.dart';
export 'domains/products/models/plan_type.dart';
export 'domains/products/models/product_billing_status.dart';
export 'domains/products/models/product_type.dart';
export 'domains/products/models/project_product_info.dart';
export 'domains/products/models/subscription_info.dart';
export 'domains/projects/models/project.dart';
export 'domains/projects/models/project_creation_source.dart';
export 'domains/projects/models/project_lifecycle_cause.dart';
export 'domains/projects/models/project_lifecycle_status.dart';
export 'domains/projects/models/project_list_filter.dart';
export 'domains/projects/models/project_role.dart';
export 'domains/projects/models/project_suspension_reason.dart';
export 'domains/projects/models/role.dart';
export 'domains/projects/models/user_role_membership.dart';
export 'domains/secrets/models/build_secret_type.dart';
export 'domains/secrets/models/secret_resource.dart';
export 'domains/secrets/models/secret_type.dart';
export 'domains/secrets/models/stored_secret_version.dart';
export 'domains/status/models/capsule_deployment_status.dart';
export 'domains/status/models/capsule_revision.dart';
export 'domains/status/models/capsule_state.dart';
export 'domains/status/models/capsule_status.dart';
export 'domains/status/models/deploy_attempt.dart';
export 'domains/status/models/deploy_attempt_kind.dart';
export 'domains/status/models/deploy_attempt_stage.dart';
export 'domains/status/models/deploy_progress_status.dart';
export 'domains/status/models/deploy_stage_type.dart';
export 'domains/status/models/events/deploy_cause.dart';
export 'domains/store_connections/models/store_connection.dart';
export 'domains/store_connections/models/store_credential.dart';
export 'domains/store_connections/models/store_credential_info.dart';
export 'domains/store_connections/models/store_type.dart';
export 'domains/users/models/accepted_terms.dart';
export 'domains/users/models/auth_referrer.dart';
export 'domains/users/models/auth_source.dart';
export 'domains/users/models/events/account_cause.dart';
export 'domains/users/models/events/auth_cause.dart';
export 'domains/users/models/events/auth_revocation_scope.dart';
export 'domains/users/models/events/auth_session_type.dart';
export 'domains/users/models/terms.dart';
export 'domains/users/models/user.dart';
export 'domains/users/models/user_account_status.dart';
export 'domains/users/models/user_label.dart';
export 'domains/users/models/user_label_mapping.dart';
export 'features/admin/models/admin_project_info.dart';
export 'features/admin/models/admin_user_owner_status.dart';
export 'features/admin/models/admin_user_project_membership.dart';
export 'features/admin/models/admin_user_status.dart';
export 'features/admin/models/admin_voucher.dart';
export 'features/admin/models/payments_invoice_status.dart';
export 'features/admin/models/payments_status.dart';
export 'features/app_builds/exceptions/android_signing_already_set_exception.dart';
export 'features/app_builds/exceptions/app_build_allowance_exceeded_exception.dart';
export 'features/app_builds/exceptions/app_platform_not_set_up_exception.dart';
export 'features/app_builds/exceptions/app_publishing_disabled_exception.dart';
export 'features/app_builds/models/android_publishing_setup.dart';
export 'features/app_builds/models/android_signing.dart';
export 'features/app_builds/models/app_build_artifact.dart';
export 'features/app_builds/models/app_build_artifact_kind.dart';
export 'features/app_builds/models/app_build_detail.dart';
export 'features/app_builds/models/app_build_ref.dart';
export 'features/app_builds/models/app_build_step_info.dart';
export 'features/app_builds/models/app_build_step_log.dart';
export 'features/app_builds/models/app_build_summary.dart';
export 'features/app_builds/models/app_build_usage.dart';
export 'features/app_builds/models/app_builds_upload.dart';
export 'features/app_builds/models/app_identifier_change.dart';
export 'features/app_builds/models/app_publishing_setup.dart';
export 'features/app_builds/models/app_store_access.dart';
export 'features/app_builds/models/generated_android_keystore.dart';
export 'features/app_builds/models/google_play_access.dart';
export 'features/app_builds/models/ios_bundle_id_registration.dart';
export 'features/app_builds/models/ios_bundle_id_registration_status.dart';
export 'features/app_builds/models/ios_publishing_setup.dart';
export 'features/app_builds/models/ios_signing.dart';
export 'features/auth/exceptions/email_method_blocked_exception.dart';
export 'features/auth/exceptions/user_account_registration_denied_exception.dart';
export 'features/auth/models/accepted_terms_dto.dart';
export 'features/auth/models/auth_token_info.dart';
export 'features/auth/models/required_terms.dart';
export 'features/billing/exceptions/usage_spend_cap_denied_exception.dart';
export 'features/billing/exceptions/voucher_redemption_denied_exception.dart';
export 'features/billing/exceptions/voucher_redemption_denied_reason.dart';
export 'features/billing/models/redeemed_voucher.dart';
export 'features/buckets/exceptions/bucket_access_revoked_exception.dart';
export 'features/buckets/exceptions/bucket_rate_limit_exceeded_exception.dart';
export 'features/buckets/exceptions/bucket_storage_identity_unavailable_exception.dart';
export 'features/custom_domains/exceptions/dns_verification_failed_exception.dart';
export 'features/custom_domains/models/custom_domain_name_list.dart';
export 'features/custom_domains/models/view_models/custom_domain_name_with_default_domains.dart';
export 'features/deploy/exceptions/upload_too_large_exception.dart';
export 'features/insights/models/insights_connection_detail.dart';
export 'features/platform/models/dart_sdk_version.dart';
export 'features/platform/models/dart_sdk_version_policy.dart';
export 'features/projects/models/project_config.dart';
export 'features/projects/models/project_info/project_info.dart';
export 'features/projects/models/project_info/timestamp.dart';
export 'features/projects/models/project_profile_update.dart';
export 'features/status/exceptions/capsule_status_unavailable_exception.dart';
export 'features/status/models/capsule_runtime_status.dart';
export 'features/status/models/deploy_attempt_summary.dart';
export 'shared/exceptions/models/billing_account_busy_exception.dart';
export 'shared/exceptions/models/billing_info_incomplete_exception.dart';
export 'shared/exceptions/models/dart_sdk_unsupported_constraint_exception.dart';
export 'shared/exceptions/models/duplicate_entry_exception.dart';
export 'shared/exceptions/models/invalid_value_exception.dart';
export 'shared/exceptions/models/no_customer_billing_type_exception.dart';
export 'shared/exceptions/models/no_subscription_exception.dart';
export 'shared/exceptions/models/not_found_exception.dart';
export 'shared/exceptions/models/plan_change_denied_exception.dart';
export 'shared/exceptions/models/plan_change_denied_reason.dart';
export 'shared/exceptions/models/procurement_cancellation_exception.dart';
export 'shared/exceptions/models/procurement_denied_exception.dart';
export 'shared/exceptions/models/procurement_denied_reason.dart';
export 'shared/exceptions/models/project_suspended_exception.dart';
export 'shared/exceptions/models/unauthenticated_exception.dart';
export 'shared/exceptions/models/unauthorized_exception.dart';
export 'shared/exceptions/models/usage_spend_cap_denied_reason.dart';
export 'shared/models/http_response_class.dart';
export 'shared/models/serverpod_region.dart';
export 'shared/pubsub/registry/pubsub_entry.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_icfmd76l.AppBuildFailureReason>,
          _isc.getType<_inzpzayi.AppBuildStage>,
          _isc.getType<_i8s6tf8y.AppBuildStatus>,
          _isc.getType<_iy5t3gwf.AppBuildStepStatus>,
          _isc.getType<_ij8v08n4.AppPlatform>,
          _isc.getType<_icxgs6ao.UpcomingAppPlatform>,
          _isc.getType<_i4m2a6uw.BillingCustomerType>,
          _isc.getType<_i7vhubyw.BillingInfo>,
          _isc.getType<_i0j2fm74.BillingMappingType>,
          _isc.getType<_izs8n7t0.InvoiceCause>,
          _isc.getType<_iry9161d.OwnerCause>,
          _isc.getType<_iode8lcu.SubscriptionCause>,
          _isc.getType<_ik7ph1qq.VoucherCause>,
          _isc.getType<_i7df4v4i.Owner>,
          _isc.getType<_ikeafg5a.PaymentMethod>,
          _isc.getType<_i4cauyzh.PaymentMethodCard>,
          _isc.getType<_iq0xsybs.PaymentSetupIntent>,
          _isc.getType<_ifggdq24.UsageSpendCap>,
          _isc.getType<_ikswfkzs.VatValidationStatus>,
          _isc.getType<_i676zbak.VoucherStatus>,
          _isc.getType<_i2gsen8i.BucketAccessRevocationReason>,
          _isc.getType<_i8dv9s28.BucketFile>,
          _isc.getType<_ixt62bhu.BucketFileListing>,
          _isc.getType<_i8eu07u2.BucketProvider>,
          _isc.getType<_ikzjts3s.BucketResource>,
          _isc.getType<_it8lkrr1.BucketServiceAccount>,
          _isc.getType<_i3vivpe2.BucketServiceAccountStatus>,
          _isc.getType<_isqha6b2.BucketStatus>,
          _isc.getType<_in5j38rp.BucketVisibility>,
          _isc.getType<_ixm27pxa.NoPriorDeploymentException>,
          _isc.getType<_ibqxrsez.Capsule>,
          _isc.getType<_ilh5zv14.CapsuleResource>,
          _isc.getType<_i2jsgnwd.ComputeInfo>,
          _isc.getType<_isncq5hp.ComputeSizeOption>,
          _isc.getType<_itt1bys3.PendingConfigChanges>,
          _isc.getType<_iheq245y.CustomDomainName>,
          _isc.getType<_ib41h1pi.DnsRecordType>,
          _isc.getType<_ire28wq9.DomainNameStatus>,
          _isc.getType<_i8py5gak.DomainNameTarget>,
          _isc.getType<_io3hi6yc.DatabaseSnapshotLimitException>,
          _isc.getType<_ifv8l1c3.BackupFrequency>,
          _isc.getType<_iy6lcw8y.BackupSchedule>,
          _isc.getType<_ipqxgh3i.DatabaseConnection>,
          _isc.getType<_islskkwv.DatabaseInfo>,
          _isc.getType<_iptvro4o.DatabaseProvider>,
          _isc.getType<_inz8j88p.DatabaseQuota>,
          _isc.getType<_i49mcfnh.DatabaseResource>,
          _isc.getType<_i6xy85up.DatabaseScaling>,
          _isc.getType<_ifxd5ia6.DatabaseSizeOption>,
          _isc.getType<_i1q8jyc7.DatabaseSnapshot>,
          _isc.getType<_iiqkhpys.DatabaseUser>,
          _isc.getType<_i7s8kwes.EnvironmentVariable>,
          _isc.getType<_iluqokqv.InternalEventMetadata>,
          _isc.getType<_iwt7hqgw.LogRecord>,
          _isc.getType<_izgm68si.CapsuleNetworkSeries>,
          _isc.getType<_ifq3txzx.DatabaseMetrics>,
          _isc.getType<_ihqubfzc.DatabaseMetricsStatus>,
          _isc.getType<_ixjvnalq.MetricSample>,
          _isc.getType<_igwmelc6.MetricsRange>,
          _isc.getType<_ia30stxm.PodResourceSeries>,
          _isc.getType<_i9u2had9.ResponseClassSeries>,
          _isc.getType<_i6f96f3s.ComputeCatalogInfo>,
          _isc.getType<_ixsx3y2g.ComputeProductInfo>,
          _isc.getType<_ijiweskq.ComputeScalingInfo>,
          _isc.getType<_ik99pp4r.ConcurrentSubscriptionUpdateException>,
          _isc.getType<_i1kxda18.DatabaseCatalogInfo>,
          _isc.getType<_ie5edybc.DatabaseProductInfo>,
          _isc.getType<_i7kd6f8h.DatabaseScalingInfo>,
          _isc.getType<_ioxhthdl.PlanInfo>,
          _isc.getType<_iagjhgs9.PlanType>,
          _isc.getType<_ica2axta.ProductBillingStatus>,
          _isc.getType<_is6epy3v.ProductType>,
          _isc.getType<_iwmabm4s.ProjectProductInfo>,
          _isc.getType<_iera5yzg.SubscriptionInfo>,
          _isc.getType<_immj5l46.Project>,
          _isc.getType<_ic44wz71.ProjectCreationSource>,
          _isc.getType<_iw7cdie6.ProjectLifecycleCause>,
          _isc.getType<_isxdwq0u.ProjectLifecycleStatus>,
          _isc.getType<_ii3ojtfm.ProjectListFilter>,
          _isc.getType<_i58d5zzr.ProjectRole>,
          _isc.getType<_iyeoiytn.ProjectSuspensionReason>,
          _isc.getType<_iw41fb37.Role>,
          _isc.getType<_icd2sct1.UserRoleMembership>,
          _isc.getType<_ikwy8e1b.BuildSecretType>,
          _isc.getType<_i3g0ekuz.SecretResource>,
          _isc.getType<_immhj4v3.SecretType>,
          _isc.getType<_i7kzg109.StoredSecretVersion>,
          _isc.getType<_im62j85v.CapsuleDeploymentStatus>,
          _isc.getType<_i3wrl47t.CapsuleRevision>,
          _isc.getType<_in4d44nu.CapsuleState>,
          _isc.getType<_icnre768.CapsuleStatus>,
          _isc.getType<_iov43xof.DeployAttempt>,
          _isc.getType<_iya32tlj.DeployAttemptKind>,
          _isc.getType<_iwfg38ma.DeployAttemptStage>,
          _isc.getType<_i7neienr.DeployProgressStatus>,
          _isc.getType<_imfv08in.DeployStageType>,
          _isc.getType<_i5bwr1bn.DeployCause>,
          _isc.getType<_ipat6207.AppStoreConnectCredential>,
          _isc.getType<_i1a97vwb.AppStoreConnectCredentialInfo>,
          _isc.getType<_ipat6207.GooglePlayCredential>,
          _isc.getType<_i1a97vwb.GooglePlayCredentialInfo>,
          _isc.getType<_inynab3f.StoreConnection>,
          _isc.getType<_i8gm9lx9.StoreType>,
          _isc.getType<_if5r4f3f.AcceptedTerms>,
          _isc.getType<_iw0d3v4e.AuthReferrer>,
          _isc.getType<_i10ygl5a.AuthSource>,
          _isc.getType<_id23u3ft.AccountCause>,
          _isc.getType<_i5oxzvt4.AuthCause>,
          _isc.getType<_izu6vt31.AuthRevocationScope>,
          _isc.getType<_ixgtavg7.AuthSessionType>,
          _isc.getType<_ipgl7nku.Terms>,
          _isc.getType<_iz26r0wp.User>,
          _isc.getType<_iu2mqg52.UserAccountStatus>,
          _isc.getType<_iptirt7i.UserLabel>,
          _isc.getType<_im281b2u.UserLabelMapping>,
          _isc.getType<_io29g54w.AdminProjectInfo>,
          _isc.getType<_ijuf7cd8.AdminUserOwnerStatus>,
          _isc.getType<_inhawksa.AdminUserProjectMembership>,
          _isc.getType<_iebexyj8.AdminUserStatus>,
          _isc.getType<_iwizwi49.AdminVoucher>,
          _isc.getType<_iu1ze8tv.PaymentsInvoiceStatus>,
          _isc.getType<_iw02lteh.PaymentsStatus>,
          _isc.getType<_iv09xi1m.AndroidSigningAlreadySetException>,
          _isc.getType<_ikq3sgbj.AppBuildAllowanceExceededException>,
          _isc.getType<_izin2q4a.AppPlatformNotSetUpException>,
          _isc.getType<_ijed0rq9.AppPublishingDisabledException>,
          _isc.getType<_i0oah05k.AndroidPublishingSetup>,
          _isc.getType<_iife4rxz.AndroidSigning>,
          _isc.getType<_i652pele.AppBuildArtifact>,
          _isc.getType<_i1ny4oxc.AppBuildArtifactKind>,
          _isc.getType<_iyqovlj1.AppBuildDetail>,
          _isc.getType<_i8bymbss.AppBuildRef>,
          _isc.getType<_izrhxmsy.AppBuildStepInfo>,
          _isc.getType<_ihsn401r.AppBuildStepLog>,
          _isc.getType<_iyi5usgc.AppBuildSummary>,
          _isc.getType<_i404f45k.AppBuildUsage>,
          _isc.getType<_ig1623xk.AppBuildsUpload>,
          _isc.getType<_iont5uuo.AppIdentifierChange>,
          _isc.getType<_i2sj9x5l.AppPublishingSetup>,
          _isc.getType<_iyc8rxjv.AppStoreAccess>,
          _isc.getType<_ijctux07.GeneratedAndroidKeystore>,
          _isc.getType<_ikj2epgu.GooglePlayAccess>,
          _isc.getType<_i10kzmhu.IosBundleIdRegistration>,
          _isc.getType<_inh3r59f.IosBundleIdRegistrationStatus>,
          _isc.getType<_ixfxvxdd.IosPublishingSetup>,
          _isc.getType<_ix6c9g8d.IosSigning>,
          _isc.getType<_ihqdfodo.EmailMethodBlockedException>,
          _isc.getType<_ilk02hh2.UserAccountRegistrationDeniedException>,
          _isc.getType<_i8z78m78.AcceptedTermsDTO>,
          _isc.getType<_ic6o6jk9.AuthTokenInfo>,
          _isc.getType<_il367b51.RequiredTerms>,
          _isc.getType<_i8767p8s.UsageSpendCapDeniedException>,
          _isc.getType<_ibykmik2.VoucherRedemptionDeniedException>,
          _isc.getType<_ixkkqqw3.VoucherRedemptionDeniedReason>,
          _isc.getType<_icy9c8g7.RedeemedVoucher>,
          _isc.getType<_igte1e9r.BucketAccessRevokedException>,
          _isc.getType<_izuy2njw.BucketRateLimitExceededException>,
          _isc.getType<_ih9vxrpp.BucketStorageIdentityUnavailableException>,
          _isc.getType<_in5svsiw.DNSVerificationFailedException>,
          _isc.getType<_iw8cnhxy.CustomDomainNameList>,
          _isc.getType<_ivf1sqm0.CustomDomainNameWithDefaultDomains>,
          _isc.getType<_ihvk6o6z.UploadTooLargeException>,
          _isc.getType<_irxldgjy.InsightsConnectionDetail>,
          _isc.getType<_ixr2s32y.DartSdkVersion>,
          _isc.getType<_iv0kay60.DartSdkVersionPolicy>,
          _isc.getType<_ib7pq1fg.ProjectConfig>,
          _isc.getType<_i0cd290p.ProjectInfo>,
          _isc.getType<_iaa2toio.Timestamp>,
          _isc.getType<_id87teh5.ProjectProfileUpdate>,
          _isc.getType<_iglg9o3u.CapsuleStatusUnavailableException>,
          _isc.getType<_ivmk5dq6.CapsuleRuntimeStatus>,
          _isc.getType<_iewvz7zd.DeployAttemptSummary>,
          _isc.getType<_ilp6qxt4.BillingAccountBusyException>,
          _isc.getType<_iftewfwx.BillingInfoIncompleteException>,
          _isc.getType<_iv8o207k.DartSdkUnsupportedConstraintException>,
          _isc.getType<_inn0ooo2.DuplicateEntryException>,
          _isc.getType<_i8kl75v5.InvalidValueException>,
          _isc.getType<_ijqib2z2.NoCustomerBillingTypeException>,
          _isc.getType<_i8k8a030.NoSubscriptionException>,
          _isc.getType<_iffy9d8d.NotFoundException>,
          _isc.getType<_iawp7ytp.PlanChangeDeniedException>,
          _isc.getType<_iwnitgrm.PlanChangeDeniedReason>,
          _isc.getType<_ijkhxmuq.ProcurementCancellationException>,
          _isc.getType<_iw0gwwvc.ProcurementDeniedException>,
          _isc.getType<_iibx2ckv.ProcurementDeniedReason>,
          _isc.getType<_iz0vc58a.ProjectSuspendedException>,
          _isc.getType<_i8itwzl1.UnauthenticatedException>,
          _isc.getType<_is3nd795.UnauthorizedException>,
          _isc.getType<_i0pso5ji.UsageSpendCapDeniedReason>,
          _isc.getType<_is21hzeq.HttpResponseClass>,
          _isc.getType<_i3qziuyp.ServerpodRegion>,
          _isc.getType<_i1i04ivn.PubsubEntry>,
          _isc.getType<_icfmd76l.AppBuildFailureReason?>,
          _isc.getType<_inzpzayi.AppBuildStage?>,
          _isc.getType<_i8s6tf8y.AppBuildStatus?>,
          _isc.getType<_iy5t3gwf.AppBuildStepStatus?>,
          _isc.getType<_ij8v08n4.AppPlatform?>,
          _isc.getType<_icxgs6ao.UpcomingAppPlatform?>,
          _isc.getType<_i4m2a6uw.BillingCustomerType?>,
          _isc.getType<_i7vhubyw.BillingInfo?>,
          _isc.getType<_i0j2fm74.BillingMappingType?>,
          _isc.getType<_izs8n7t0.InvoiceCause?>,
          _isc.getType<_iry9161d.OwnerCause?>,
          _isc.getType<_iode8lcu.SubscriptionCause?>,
          _isc.getType<_ik7ph1qq.VoucherCause?>,
          _isc.getType<_i7df4v4i.Owner?>,
          _isc.getType<_ikeafg5a.PaymentMethod?>,
          _isc.getType<_i4cauyzh.PaymentMethodCard?>,
          _isc.getType<_iq0xsybs.PaymentSetupIntent?>,
          _isc.getType<_ifggdq24.UsageSpendCap?>,
          _isc.getType<_ikswfkzs.VatValidationStatus?>,
          _isc.getType<_i676zbak.VoucherStatus?>,
          _isc.getType<_i2gsen8i.BucketAccessRevocationReason?>,
          _isc.getType<_i8dv9s28.BucketFile?>,
          _isc.getType<_ixt62bhu.BucketFileListing?>,
          _isc.getType<_i8eu07u2.BucketProvider?>,
          _isc.getType<_ikzjts3s.BucketResource?>,
          _isc.getType<_it8lkrr1.BucketServiceAccount?>,
          _isc.getType<_i3vivpe2.BucketServiceAccountStatus?>,
          _isc.getType<_isqha6b2.BucketStatus?>,
          _isc.getType<_in5j38rp.BucketVisibility?>,
          _isc.getType<_ixm27pxa.NoPriorDeploymentException?>,
          _isc.getType<_ibqxrsez.Capsule?>,
          _isc.getType<_ilh5zv14.CapsuleResource?>,
          _isc.getType<_i2jsgnwd.ComputeInfo?>,
          _isc.getType<_isncq5hp.ComputeSizeOption?>,
          _isc.getType<_itt1bys3.PendingConfigChanges?>,
          _isc.getType<_iheq245y.CustomDomainName?>,
          _isc.getType<_ib41h1pi.DnsRecordType?>,
          _isc.getType<_ire28wq9.DomainNameStatus?>,
          _isc.getType<_i8py5gak.DomainNameTarget?>,
          _isc.getType<_io3hi6yc.DatabaseSnapshotLimitException?>,
          _isc.getType<_ifv8l1c3.BackupFrequency?>,
          _isc.getType<_iy6lcw8y.BackupSchedule?>,
          _isc.getType<_ipqxgh3i.DatabaseConnection?>,
          _isc.getType<_islskkwv.DatabaseInfo?>,
          _isc.getType<_iptvro4o.DatabaseProvider?>,
          _isc.getType<_inz8j88p.DatabaseQuota?>,
          _isc.getType<_i49mcfnh.DatabaseResource?>,
          _isc.getType<_i6xy85up.DatabaseScaling?>,
          _isc.getType<_ifxd5ia6.DatabaseSizeOption?>,
          _isc.getType<_i1q8jyc7.DatabaseSnapshot?>,
          _isc.getType<_iiqkhpys.DatabaseUser?>,
          _isc.getType<_i7s8kwes.EnvironmentVariable?>,
          _isc.getType<_iluqokqv.InternalEventMetadata?>,
          _isc.getType<_iwt7hqgw.LogRecord?>,
          _isc.getType<_izgm68si.CapsuleNetworkSeries?>,
          _isc.getType<_ifq3txzx.DatabaseMetrics?>,
          _isc.getType<_ihqubfzc.DatabaseMetricsStatus?>,
          _isc.getType<_ixjvnalq.MetricSample?>,
          _isc.getType<_igwmelc6.MetricsRange?>,
          _isc.getType<_ia30stxm.PodResourceSeries?>,
          _isc.getType<_i9u2had9.ResponseClassSeries?>,
          _isc.getType<_i6f96f3s.ComputeCatalogInfo?>,
          _isc.getType<_ixsx3y2g.ComputeProductInfo?>,
          _isc.getType<_ijiweskq.ComputeScalingInfo?>,
          _isc.getType<_ik99pp4r.ConcurrentSubscriptionUpdateException?>,
          _isc.getType<_i1kxda18.DatabaseCatalogInfo?>,
          _isc.getType<_ie5edybc.DatabaseProductInfo?>,
          _isc.getType<_i7kd6f8h.DatabaseScalingInfo?>,
          _isc.getType<_ioxhthdl.PlanInfo?>,
          _isc.getType<_iagjhgs9.PlanType?>,
          _isc.getType<_ica2axta.ProductBillingStatus?>,
          _isc.getType<_is6epy3v.ProductType?>,
          _isc.getType<_iwmabm4s.ProjectProductInfo?>,
          _isc.getType<_iera5yzg.SubscriptionInfo?>,
          _isc.getType<_immj5l46.Project?>,
          _isc.getType<_ic44wz71.ProjectCreationSource?>,
          _isc.getType<_iw7cdie6.ProjectLifecycleCause?>,
          _isc.getType<_isxdwq0u.ProjectLifecycleStatus?>,
          _isc.getType<_ii3ojtfm.ProjectListFilter?>,
          _isc.getType<_i58d5zzr.ProjectRole?>,
          _isc.getType<_iyeoiytn.ProjectSuspensionReason?>,
          _isc.getType<_iw41fb37.Role?>,
          _isc.getType<_icd2sct1.UserRoleMembership?>,
          _isc.getType<_ikwy8e1b.BuildSecretType?>,
          _isc.getType<_i3g0ekuz.SecretResource?>,
          _isc.getType<_immhj4v3.SecretType?>,
          _isc.getType<_i7kzg109.StoredSecretVersion?>,
          _isc.getType<_im62j85v.CapsuleDeploymentStatus?>,
          _isc.getType<_i3wrl47t.CapsuleRevision?>,
          _isc.getType<_in4d44nu.CapsuleState?>,
          _isc.getType<_icnre768.CapsuleStatus?>,
          _isc.getType<_iov43xof.DeployAttempt?>,
          _isc.getType<_iya32tlj.DeployAttemptKind?>,
          _isc.getType<_iwfg38ma.DeployAttemptStage?>,
          _isc.getType<_i7neienr.DeployProgressStatus?>,
          _isc.getType<_imfv08in.DeployStageType?>,
          _isc.getType<_i5bwr1bn.DeployCause?>,
          _isc.getType<_ipat6207.AppStoreConnectCredential?>,
          _isc.getType<_i1a97vwb.AppStoreConnectCredentialInfo?>,
          _isc.getType<_ipat6207.GooglePlayCredential?>,
          _isc.getType<_i1a97vwb.GooglePlayCredentialInfo?>,
          _isc.getType<_inynab3f.StoreConnection?>,
          _isc.getType<_i8gm9lx9.StoreType?>,
          _isc.getType<_if5r4f3f.AcceptedTerms?>,
          _isc.getType<_iw0d3v4e.AuthReferrer?>,
          _isc.getType<_i10ygl5a.AuthSource?>,
          _isc.getType<_id23u3ft.AccountCause?>,
          _isc.getType<_i5oxzvt4.AuthCause?>,
          _isc.getType<_izu6vt31.AuthRevocationScope?>,
          _isc.getType<_ixgtavg7.AuthSessionType?>,
          _isc.getType<_ipgl7nku.Terms?>,
          _isc.getType<_iz26r0wp.User?>,
          _isc.getType<_iu2mqg52.UserAccountStatus?>,
          _isc.getType<_iptirt7i.UserLabel?>,
          _isc.getType<_im281b2u.UserLabelMapping?>,
          _isc.getType<_io29g54w.AdminProjectInfo?>,
          _isc.getType<_ijuf7cd8.AdminUserOwnerStatus?>,
          _isc.getType<_inhawksa.AdminUserProjectMembership?>,
          _isc.getType<_iebexyj8.AdminUserStatus?>,
          _isc.getType<_iwizwi49.AdminVoucher?>,
          _isc.getType<_iu1ze8tv.PaymentsInvoiceStatus?>,
          _isc.getType<_iw02lteh.PaymentsStatus?>,
          _isc.getType<_iv09xi1m.AndroidSigningAlreadySetException?>,
          _isc.getType<_ikq3sgbj.AppBuildAllowanceExceededException?>,
          _isc.getType<_izin2q4a.AppPlatformNotSetUpException?>,
          _isc.getType<_ijed0rq9.AppPublishingDisabledException?>,
          _isc.getType<_i0oah05k.AndroidPublishingSetup?>,
          _isc.getType<_iife4rxz.AndroidSigning?>,
          _isc.getType<_i652pele.AppBuildArtifact?>,
          _isc.getType<_i1ny4oxc.AppBuildArtifactKind?>,
          _isc.getType<_iyqovlj1.AppBuildDetail?>,
          _isc.getType<_i8bymbss.AppBuildRef?>,
          _isc.getType<_izrhxmsy.AppBuildStepInfo?>,
          _isc.getType<_ihsn401r.AppBuildStepLog?>,
          _isc.getType<_iyi5usgc.AppBuildSummary?>,
          _isc.getType<_i404f45k.AppBuildUsage?>,
          _isc.getType<_ig1623xk.AppBuildsUpload?>,
          _isc.getType<_iont5uuo.AppIdentifierChange?>,
          _isc.getType<_i2sj9x5l.AppPublishingSetup?>,
          _isc.getType<_iyc8rxjv.AppStoreAccess?>,
          _isc.getType<_ijctux07.GeneratedAndroidKeystore?>,
          _isc.getType<_ikj2epgu.GooglePlayAccess?>,
          _isc.getType<_i10kzmhu.IosBundleIdRegistration?>,
          _isc.getType<_inh3r59f.IosBundleIdRegistrationStatus?>,
          _isc.getType<_ixfxvxdd.IosPublishingSetup?>,
          _isc.getType<_ix6c9g8d.IosSigning?>,
          _isc.getType<_ihqdfodo.EmailMethodBlockedException?>,
          _isc.getType<_ilk02hh2.UserAccountRegistrationDeniedException?>,
          _isc.getType<_i8z78m78.AcceptedTermsDTO?>,
          _isc.getType<_ic6o6jk9.AuthTokenInfo?>,
          _isc.getType<_il367b51.RequiredTerms?>,
          _isc.getType<_i8767p8s.UsageSpendCapDeniedException?>,
          _isc.getType<_ibykmik2.VoucherRedemptionDeniedException?>,
          _isc.getType<_ixkkqqw3.VoucherRedemptionDeniedReason?>,
          _isc.getType<_icy9c8g7.RedeemedVoucher?>,
          _isc.getType<_igte1e9r.BucketAccessRevokedException?>,
          _isc.getType<_izuy2njw.BucketRateLimitExceededException?>,
          _isc.getType<_ih9vxrpp.BucketStorageIdentityUnavailableException?>,
          _isc.getType<_in5svsiw.DNSVerificationFailedException?>,
          _isc.getType<_iw8cnhxy.CustomDomainNameList?>,
          _isc.getType<_ivf1sqm0.CustomDomainNameWithDefaultDomains?>,
          _isc.getType<_ihvk6o6z.UploadTooLargeException?>,
          _isc.getType<_irxldgjy.InsightsConnectionDetail?>,
          _isc.getType<_ixr2s32y.DartSdkVersion?>,
          _isc.getType<_iv0kay60.DartSdkVersionPolicy?>,
          _isc.getType<_ib7pq1fg.ProjectConfig?>,
          _isc.getType<_i0cd290p.ProjectInfo?>,
          _isc.getType<_iaa2toio.Timestamp?>,
          _isc.getType<_id87teh5.ProjectProfileUpdate?>,
          _isc.getType<_iglg9o3u.CapsuleStatusUnavailableException?>,
          _isc.getType<_ivmk5dq6.CapsuleRuntimeStatus?>,
          _isc.getType<_iewvz7zd.DeployAttemptSummary?>,
          _isc.getType<_ilp6qxt4.BillingAccountBusyException?>,
          _isc.getType<_iftewfwx.BillingInfoIncompleteException?>,
          _isc.getType<_iv8o207k.DartSdkUnsupportedConstraintException?>,
          _isc.getType<_inn0ooo2.DuplicateEntryException?>,
          _isc.getType<_i8kl75v5.InvalidValueException?>,
          _isc.getType<_ijqib2z2.NoCustomerBillingTypeException?>,
          _isc.getType<_i8k8a030.NoSubscriptionException?>,
          _isc.getType<_iffy9d8d.NotFoundException?>,
          _isc.getType<_iawp7ytp.PlanChangeDeniedException?>,
          _isc.getType<_iwnitgrm.PlanChangeDeniedReason?>,
          _isc.getType<_ijkhxmuq.ProcurementCancellationException?>,
          _isc.getType<_iw0gwwvc.ProcurementDeniedException?>,
          _isc.getType<_iibx2ckv.ProcurementDeniedReason?>,
          _isc.getType<_iz0vc58a.ProjectSuspendedException?>,
          _isc.getType<_i8itwzl1.UnauthenticatedException?>,
          _isc.getType<_is3nd795.UnauthorizedException?>,
          _isc.getType<_i0pso5ji.UsageSpendCapDeniedReason?>,
          _isc.getType<_is21hzeq.HttpResponseClass?>,
          _isc.getType<_i3qziuyp.ServerpodRegion?>,
          _isc.getType<_i1i04ivn.PubsubEntry?>,
          _isc.getType<List<String>>,
          _isc.getType<List<_immj5l46.Project>>,
          _isc.getType<List<_immj5l46.Project>?>,
          _isc.getType<List<_i8dv9s28.BucketFile>>,
          _isc.getType<List<_ixjvnalq.MetricSample>>,
          _isc.getType<List<_i9u2had9.ResponseClassSeries>>,
          _isc.getType<List<_ixsx3y2g.ComputeProductInfo>>,
          _isc.getType<List<_ie5edybc.DatabaseProductInfo>>,
          _isc.getType<List<double>>,
          _isc.getType<List<_iwmabm4s.ProjectProductInfo>>,
          _isc.getType<List<_iwmabm4s.ProjectProductInfo>?>,
          _isc.getType<List<_iw41fb37.Role>>,
          _isc.getType<List<_iw41fb37.Role>?>,
          _isc.getType<List<_ibqxrsez.Capsule>>,
          _isc.getType<List<_ibqxrsez.Capsule>?>,
          _isc.getType<List<_icd2sct1.UserRoleMembership>>,
          _isc.getType<List<_icd2sct1.UserRoleMembership>?>,
          _isc.getType<List<_i7kzg109.StoredSecretVersion>>,
          _isc.getType<List<_i7kzg109.StoredSecretVersion>?>,
          _isc.getType<Map<String, String>>,
          _isc.getType<List<_iwfg38ma.DeployAttemptStage>>,
          _isc.getType<List<_iwfg38ma.DeployAttemptStage>?>,
          _isc.getType<List<String>?>,
          _isc.getType<List<_im281b2u.UserLabelMapping>>,
          _isc.getType<List<_im281b2u.UserLabelMapping>?>,
          _isc.getType<List<_iw02lteh.PaymentsStatus>>,
          _isc.getType<List<_i58d5zzr.ProjectRole>>,
          _isc.getType<List<_inhawksa.AdminUserProjectMembership>>,
          _isc.getType<List<_izrhxmsy.AppBuildStepInfo>>,
          _isc.getType<List<_i8bymbss.AppBuildRef>>,
          _isc.getType<List<_iont5uuo.AppIdentifierChange>>,
          _isc.getType<List<_iont5uuo.AppIdentifierChange>?>,
          _isc.getType<List<_iheq245y.CustomDomainName>>,
          _isc.getType<Map<_i8py5gak.DomainNameTarget, String>>,
          _isc.getType<List<_ixr2s32y.DartSdkVersion>>,
          _isc.getType<Map<String, String>>,
          _isc.getType<List<Map<String, String>>>,
          _isc.getType<List<String>>,
          _isc.getType<List<String>?>,
          _isc.getType<Map<String, int>>,
          _isc.getType<List<(String, String)>>,
          _isc.getType<(String, String)>,
          _isc.getType<(String, String)>,
          _isc.getType<List<_iavjecni.Project>>,
          _isc.getType<List<_ixukenxa.ProjectInfo>>,
          _isc.getType<List<_i51mvi6s.DeployAttempt>>,
          _isc.getType<List<_ibu0ogga.User>>,
          _isc.getType<List<_io9j0but.ProjectRole>>,
          _isc.getType<List<_io9j0but.ProjectRole>?>,
          _isc.getType<List<_i0pr0suh.AdminVoucher>>,
          _isc.getType<List<_id4pe5bk.AppPlatform>>,
          _isc.getType<Map<_id4pe5bk.AppPlatform, String>>,
          _isc.getType<Map<_id4pe5bk.AppPlatform, String>?>,
          _isc.getType<Map<String, String>?>,
          _isc.getType<List<_iy6jkon8.AppBuildSummary>>,
          _isc.getType<List<_i7xp31jp.AppBuildArtifact>>,
          _isc.getType<List<_i4oajha3.UpcomingAppPlatform>>,
          _isc.getType<List<_iu79vy7r.RequiredTerms>>,
          _isc.getType<List<_irrma5ts.AcceptedTermsDTO>>,
          _isc.getType<List<_i9cx54ed.AuthTokenInfo>>,
          _isc.getType<List<_irrma5ts.AcceptedTermsDTO>?>,
          _isc.getType<List<_itisjjd4.PaymentMethod>>,
          _isc.getType<List<_itj7xmug.BucketResource>>,
          _isc.getType<List<_iztc790o.DatabaseUser>>,
          _isc.getType<List<_ia6js50c.DatabaseSnapshot>>,
          _isc.getType<List<_i82frs35.EnvironmentVariable>>,
          _isc.getType<List<_ie2iiqds.PodResourceSeries>>,
          _isc.getType<List<_i2pv1k63.SubscriptionInfo>>,
          _isc.getType<List<_ibsngdn1.PlanInfo>>,
          _isc.getType<List<_iavafiww.Role>>,
          _isc.getType<List<_iy77socp.DeployAttemptStage>>,
          _isc.getType<List<_ibvsp6v6.StoreConnection>>,
        ],
        modules: const [_iaic.Protocol.new, _iacc.Protocol.new],
        classNames: const [
          'AppBuildFailureReason',
          'AppBuildStage',
          'AppBuildStatus',
          'AppBuildStepStatus',
          'AppPlatform',
          'UpcomingAppPlatform',
          'BillingCustomerType',
          'BillingInfo',
          'BillingMappingType',
          'InvoiceCause',
          'OwnerCause',
          'SubscriptionCause',
          'VoucherCause',
          'Owner',
          'PaymentMethod',
          'PaymentMethodCard',
          'PaymentSetupIntent',
          'UsageSpendCap',
          'VatValidationStatus',
          'VoucherStatus',
          'BucketAccessRevocationReason',
          'BucketFile',
          'BucketFileListing',
          'BucketProvider',
          'BucketResource',
          'BucketServiceAccount',
          'BucketServiceAccountStatus',
          'BucketStatus',
          'BucketVisibility',
          'NoPriorDeploymentException',
          'Capsule',
          'CapsuleResource',
          'ComputeInfo',
          'ComputeSizeOption',
          'PendingConfigChanges',
          'CustomDomainName',
          'DnsRecordType',
          'DomainNameStatus',
          'DomainNameTarget',
          'DatabaseSnapshotLimitException',
          'BackupFrequency',
          'BackupSchedule',
          'DatabaseConnection',
          'DatabaseInfo',
          'DatabaseProvider',
          'DatabaseQuota',
          'DatabaseResource',
          'DatabaseScaling',
          'DatabaseSizeOption',
          'DatabaseSnapshot',
          'DatabaseUser',
          'EnvironmentVariable',
          'InternalEventMetadata',
          'LogRecord',
          'CapsuleNetworkSeries',
          'DatabaseMetrics',
          'DatabaseMetricsStatus',
          'MetricSample',
          'MetricsRange',
          'PodResourceSeries',
          'ResponseClassSeries',
          'ComputeCatalogInfo',
          'ComputeProductInfo',
          'ComputeScalingInfo',
          'ConcurrentSubscriptionUpdateException',
          'DatabaseCatalogInfo',
          'DatabaseProductInfo',
          'DatabaseScalingInfo',
          'PlanInfo',
          'PlanType',
          'ProductBillingStatus',
          'ProductType',
          'ProjectProductInfo',
          'SubscriptionInfo',
          'Project',
          'ProjectCreationSource',
          'ProjectLifecycleCause',
          'ProjectLifecycleStatus',
          'ProjectListFilter',
          'ProjectRole',
          'ProjectSuspensionReason',
          'Role',
          'UserRoleMembership',
          'BuildSecretType',
          'SecretResource',
          'SecretType',
          'StoredSecretVersion',
          'CapsuleDeploymentStatus',
          'CapsuleRevision',
          'CapsuleState',
          'CapsuleStatus',
          'DeployAttempt',
          'DeployAttemptKind',
          'DeployAttemptStage',
          'DeployProgressStatus',
          'DeployStageType',
          'DeployCause',
          'AppStoreConnectCredential',
          'AppStoreConnectCredentialInfo',
          'GooglePlayCredential',
          'GooglePlayCredentialInfo',
          'StoreConnection',
          'StoreType',
          'AcceptedTerms',
          'AuthReferrer',
          'AuthSource',
          'AccountCause',
          'AuthCause',
          'AuthRevocationScope',
          'AuthSessionType',
          'Terms',
          'User',
          'UserAccountStatus',
          'UserLabel',
          'UserLabelMapping',
          'AdminProjectInfo',
          'AdminUserOwnerStatus',
          'AdminUserProjectMembership',
          'AdminUserStatus',
          'AdminVoucher',
          'PaymentsInvoiceStatus',
          'PaymentsStatus',
          'AndroidSigningAlreadySetException',
          'AppBuildAllowanceExceededException',
          'AppPlatformNotSetUpException',
          'AppPublishingDisabledException',
          'AndroidPublishingSetup',
          'AndroidSigning',
          'AppBuildArtifact',
          'AppBuildArtifactKind',
          'AppBuildDetail',
          'AppBuildRef',
          'AppBuildStepInfo',
          'AppBuildStepLog',
          'AppBuildSummary',
          'AppBuildUsage',
          'AppBuildsUpload',
          'AppIdentifierChange',
          'AppPublishingSetup',
          'AppStoreAccess',
          'GeneratedAndroidKeystore',
          'GooglePlayAccess',
          'IosBundleIdRegistration',
          'IosBundleIdRegistrationStatus',
          'IosPublishingSetup',
          'IosSigning',
          'EmailMethodBlockedException',
          'UserAccountRegistrationDeniedException',
          'AcceptedTermsDTO',
          'AuthTokenInfo',
          'RequiredTerms',
          'UsageSpendCapDeniedException',
          'VoucherRedemptionDeniedException',
          'VoucherRedemptionDeniedReason',
          'RedeemedVoucher',
          'BucketAccessRevokedException',
          'BucketRateLimitExceededException',
          'BucketStorageIdentityUnavailableException',
          'DNSVerificationFailedException',
          'CustomDomainNameList',
          'CustomDomainNameWithDefaultDomains',
          'UploadTooLargeException',
          'InsightsConnectionDetail',
          'DartSdkVersion',
          'DartSdkVersionPolicy',
          'ProjectConfig',
          'ProjectInfo',
          'Timestamp',
          'ProjectProfileUpdate',
          'CapsuleStatusUnavailableException',
          'CapsuleRuntimeStatus',
          'DeployAttemptSummary',
          'BillingAccountBusyException',
          'BillingInfoIncompleteException',
          'DartSdkUnsupportedConstraintException',
          'DuplicateEntryException',
          'InvalidValueException',
          'NoCustomerBillingTypeException',
          'NoSubscriptionException',
          'NotFoundException',
          'PlanChangeDeniedException',
          'PlanChangeDeniedReason',
          'ProcurementCancellationException',
          'ProcurementDeniedException',
          'ProcurementDeniedReason',
          'ProjectSuspendedException',
          'UnauthenticatedException',
          'UnauthorizedException',
          'UsageSpendCapDeniedReason',
          'HttpResponseClass',
          'ServerpodRegion',
          'PubsubEntry',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(dynamic data, [Type? t]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _icfmd76l.AppBuildFailureReason) {
      return _icfmd76l.AppBuildFailureReason.fromJson(data) as T;
    }
    if (t == _inzpzayi.AppBuildStage) {
      return _inzpzayi.AppBuildStage.fromJson(data) as T;
    }
    if (t == _i8s6tf8y.AppBuildStatus) {
      return _i8s6tf8y.AppBuildStatus.fromJson(data) as T;
    }
    if (t == _iy5t3gwf.AppBuildStepStatus) {
      return _iy5t3gwf.AppBuildStepStatus.fromJson(data) as T;
    }
    if (t == _ij8v08n4.AppPlatform) {
      return _ij8v08n4.AppPlatform.fromJson(data) as T;
    }
    if (t == _icxgs6ao.UpcomingAppPlatform) {
      return _icxgs6ao.UpcomingAppPlatform.fromJson(data) as T;
    }
    if (t == _i4m2a6uw.BillingCustomerType) {
      return _i4m2a6uw.BillingCustomerType.fromJson(data) as T;
    }
    if (t == _i7vhubyw.BillingInfo) {
      return _i7vhubyw.BillingInfo.fromJson(data) as T;
    }
    if (t == _i0j2fm74.BillingMappingType) {
      return _i0j2fm74.BillingMappingType.fromJson(data) as T;
    }
    if (t == _izs8n7t0.InvoiceCause) {
      return _izs8n7t0.InvoiceCause.fromJson(data) as T;
    }
    if (t == _iry9161d.OwnerCause) {
      return _iry9161d.OwnerCause.fromJson(data) as T;
    }
    if (t == _iode8lcu.SubscriptionCause) {
      return _iode8lcu.SubscriptionCause.fromJson(data) as T;
    }
    if (t == _ik7ph1qq.VoucherCause) {
      return _ik7ph1qq.VoucherCause.fromJson(data) as T;
    }
    if (t == _i7df4v4i.Owner) {
      return _i7df4v4i.Owner.fromJson(data) as T;
    }
    if (t == _ikeafg5a.PaymentMethod) {
      return _ikeafg5a.PaymentMethod.fromJson(data) as T;
    }
    if (t == _i4cauyzh.PaymentMethodCard) {
      return _i4cauyzh.PaymentMethodCard.fromJson(data) as T;
    }
    if (t == _iq0xsybs.PaymentSetupIntent) {
      return _iq0xsybs.PaymentSetupIntent.fromJson(data) as T;
    }
    if (t == _ifggdq24.UsageSpendCap) {
      return _ifggdq24.UsageSpendCap.fromJson(data) as T;
    }
    if (t == _ikswfkzs.VatValidationStatus) {
      return _ikswfkzs.VatValidationStatus.fromJson(data) as T;
    }
    if (t == _i676zbak.VoucherStatus) {
      return _i676zbak.VoucherStatus.fromJson(data) as T;
    }
    if (t == _i2gsen8i.BucketAccessRevocationReason) {
      return _i2gsen8i.BucketAccessRevocationReason.fromJson(data) as T;
    }
    if (t == _i8dv9s28.BucketFile) {
      return _i8dv9s28.BucketFile.fromJson(data) as T;
    }
    if (t == _ixt62bhu.BucketFileListing) {
      return _ixt62bhu.BucketFileListing.fromJson(data) as T;
    }
    if (t == _i8eu07u2.BucketProvider) {
      return _i8eu07u2.BucketProvider.fromJson(data) as T;
    }
    if (t == _ikzjts3s.BucketResource) {
      return _ikzjts3s.BucketResource.fromJson(data) as T;
    }
    if (t == _it8lkrr1.BucketServiceAccount) {
      return _it8lkrr1.BucketServiceAccount.fromJson(data) as T;
    }
    if (t == _i3vivpe2.BucketServiceAccountStatus) {
      return _i3vivpe2.BucketServiceAccountStatus.fromJson(data) as T;
    }
    if (t == _isqha6b2.BucketStatus) {
      return _isqha6b2.BucketStatus.fromJson(data) as T;
    }
    if (t == _in5j38rp.BucketVisibility) {
      return _in5j38rp.BucketVisibility.fromJson(data) as T;
    }
    if (t == _ixm27pxa.NoPriorDeploymentException) {
      return _ixm27pxa.NoPriorDeploymentException.fromJson(data) as T;
    }
    if (t == _ibqxrsez.Capsule) {
      return _ibqxrsez.Capsule.fromJson(data) as T;
    }
    if (t == _ilh5zv14.CapsuleResource) {
      return _ilh5zv14.CapsuleResource.fromJson(data) as T;
    }
    if (t == _i2jsgnwd.ComputeInfo) {
      return _i2jsgnwd.ComputeInfo.fromJson(data) as T;
    }
    if (t == _isncq5hp.ComputeSizeOption) {
      return _isncq5hp.ComputeSizeOption.fromJson(data) as T;
    }
    if (t == _itt1bys3.PendingConfigChanges) {
      return _itt1bys3.PendingConfigChanges.fromJson(data) as T;
    }
    if (t == _iheq245y.CustomDomainName) {
      return _iheq245y.CustomDomainName.fromJson(data) as T;
    }
    if (t == _ib41h1pi.DnsRecordType) {
      return _ib41h1pi.DnsRecordType.fromJson(data) as T;
    }
    if (t == _ire28wq9.DomainNameStatus) {
      return _ire28wq9.DomainNameStatus.fromJson(data) as T;
    }
    if (t == _i8py5gak.DomainNameTarget) {
      return _i8py5gak.DomainNameTarget.fromJson(data) as T;
    }
    if (t == _io3hi6yc.DatabaseSnapshotLimitException) {
      return _io3hi6yc.DatabaseSnapshotLimitException.fromJson(data) as T;
    }
    if (t == _ifv8l1c3.BackupFrequency) {
      return _ifv8l1c3.BackupFrequency.fromJson(data) as T;
    }
    if (t == _iy6lcw8y.BackupSchedule) {
      return _iy6lcw8y.BackupSchedule.fromJson(data) as T;
    }
    if (t == _ipqxgh3i.DatabaseConnection) {
      return _ipqxgh3i.DatabaseConnection.fromJson(data) as T;
    }
    if (t == _islskkwv.DatabaseInfo) {
      return _islskkwv.DatabaseInfo.fromJson(data) as T;
    }
    if (t == _iptvro4o.DatabaseProvider) {
      return _iptvro4o.DatabaseProvider.fromJson(data) as T;
    }
    if (t == _inz8j88p.DatabaseQuota) {
      return _inz8j88p.DatabaseQuota.fromJson(data) as T;
    }
    if (t == _i49mcfnh.DatabaseResource) {
      return _i49mcfnh.DatabaseResource.fromJson(data) as T;
    }
    if (t == _i6xy85up.DatabaseScaling) {
      return _i6xy85up.DatabaseScaling.fromJson(data) as T;
    }
    if (t == _ifxd5ia6.DatabaseSizeOption) {
      return _ifxd5ia6.DatabaseSizeOption.fromJson(data) as T;
    }
    if (t == _i1q8jyc7.DatabaseSnapshot) {
      return _i1q8jyc7.DatabaseSnapshot.fromJson(data) as T;
    }
    if (t == _iiqkhpys.DatabaseUser) {
      return _iiqkhpys.DatabaseUser.fromJson(data) as T;
    }
    if (t == _i7s8kwes.EnvironmentVariable) {
      return _i7s8kwes.EnvironmentVariable.fromJson(data) as T;
    }
    if (t == _iluqokqv.InternalEventMetadata) {
      return _iluqokqv.InternalEventMetadata.fromJson(data) as T;
    }
    if (t == _iwt7hqgw.LogRecord) {
      return _iwt7hqgw.LogRecord.fromJson(data) as T;
    }
    if (t == _izgm68si.CapsuleNetworkSeries) {
      return _izgm68si.CapsuleNetworkSeries.fromJson(data) as T;
    }
    if (t == _ifq3txzx.DatabaseMetrics) {
      return _ifq3txzx.DatabaseMetrics.fromJson(data) as T;
    }
    if (t == _ihqubfzc.DatabaseMetricsStatus) {
      return _ihqubfzc.DatabaseMetricsStatus.fromJson(data) as T;
    }
    if (t == _ixjvnalq.MetricSample) {
      return _ixjvnalq.MetricSample.fromJson(data) as T;
    }
    if (t == _igwmelc6.MetricsRange) {
      return _igwmelc6.MetricsRange.fromJson(data) as T;
    }
    if (t == _ia30stxm.PodResourceSeries) {
      return _ia30stxm.PodResourceSeries.fromJson(data) as T;
    }
    if (t == _i9u2had9.ResponseClassSeries) {
      return _i9u2had9.ResponseClassSeries.fromJson(data) as T;
    }
    if (t == _i6f96f3s.ComputeCatalogInfo) {
      return _i6f96f3s.ComputeCatalogInfo.fromJson(data) as T;
    }
    if (t == _ixsx3y2g.ComputeProductInfo) {
      return _ixsx3y2g.ComputeProductInfo.fromJson(data) as T;
    }
    if (t == _ijiweskq.ComputeScalingInfo) {
      return _ijiweskq.ComputeScalingInfo.fromJson(data) as T;
    }
    if (t == _ik99pp4r.ConcurrentSubscriptionUpdateException) {
      return _ik99pp4r.ConcurrentSubscriptionUpdateException.fromJson(data)
          as T;
    }
    if (t == _i1kxda18.DatabaseCatalogInfo) {
      return _i1kxda18.DatabaseCatalogInfo.fromJson(data) as T;
    }
    if (t == _ie5edybc.DatabaseProductInfo) {
      return _ie5edybc.DatabaseProductInfo.fromJson(data) as T;
    }
    if (t == _i7kd6f8h.DatabaseScalingInfo) {
      return _i7kd6f8h.DatabaseScalingInfo.fromJson(data) as T;
    }
    if (t == _ioxhthdl.PlanInfo) {
      return _ioxhthdl.PlanInfo.fromJson(data) as T;
    }
    if (t == _iagjhgs9.PlanType) {
      return _iagjhgs9.PlanType.fromJson(data) as T;
    }
    if (t == _ica2axta.ProductBillingStatus) {
      return _ica2axta.ProductBillingStatus.fromJson(data) as T;
    }
    if (t == _is6epy3v.ProductType) {
      return _is6epy3v.ProductType.fromJson(data) as T;
    }
    if (t == _iwmabm4s.ProjectProductInfo) {
      return _iwmabm4s.ProjectProductInfo.fromJson(data) as T;
    }
    if (t == _iera5yzg.SubscriptionInfo) {
      return _iera5yzg.SubscriptionInfo.fromJson(data) as T;
    }
    if (t == _immj5l46.Project) {
      return _immj5l46.Project.fromJson(data) as T;
    }
    if (t == _ic44wz71.ProjectCreationSource) {
      return _ic44wz71.ProjectCreationSource.fromJson(data) as T;
    }
    if (t == _iw7cdie6.ProjectLifecycleCause) {
      return _iw7cdie6.ProjectLifecycleCause.fromJson(data) as T;
    }
    if (t == _isxdwq0u.ProjectLifecycleStatus) {
      return _isxdwq0u.ProjectLifecycleStatus.fromJson(data) as T;
    }
    if (t == _ii3ojtfm.ProjectListFilter) {
      return _ii3ojtfm.ProjectListFilter.fromJson(data) as T;
    }
    if (t == _i58d5zzr.ProjectRole) {
      return _i58d5zzr.ProjectRole.fromJson(data) as T;
    }
    if (t == _iyeoiytn.ProjectSuspensionReason) {
      return _iyeoiytn.ProjectSuspensionReason.fromJson(data) as T;
    }
    if (t == _iw41fb37.Role) {
      return _iw41fb37.Role.fromJson(data) as T;
    }
    if (t == _icd2sct1.UserRoleMembership) {
      return _icd2sct1.UserRoleMembership.fromJson(data) as T;
    }
    if (t == _ikwy8e1b.BuildSecretType) {
      return _ikwy8e1b.BuildSecretType.fromJson(data) as T;
    }
    if (t == _i3g0ekuz.SecretResource) {
      return _i3g0ekuz.SecretResource.fromJson(data) as T;
    }
    if (t == _immhj4v3.SecretType) {
      return _immhj4v3.SecretType.fromJson(data) as T;
    }
    if (t == _i7kzg109.StoredSecretVersion) {
      return _i7kzg109.StoredSecretVersion.fromJson(data) as T;
    }
    if (t == _im62j85v.CapsuleDeploymentStatus) {
      return _im62j85v.CapsuleDeploymentStatus.fromJson(data) as T;
    }
    if (t == _i3wrl47t.CapsuleRevision) {
      return _i3wrl47t.CapsuleRevision.fromJson(data) as T;
    }
    if (t == _in4d44nu.CapsuleState) {
      return _in4d44nu.CapsuleState.fromJson(data) as T;
    }
    if (t == _icnre768.CapsuleStatus) {
      return _icnre768.CapsuleStatus.fromJson(data) as T;
    }
    if (t == _iov43xof.DeployAttempt) {
      return _iov43xof.DeployAttempt.fromJson(data) as T;
    }
    if (t == _iya32tlj.DeployAttemptKind) {
      return _iya32tlj.DeployAttemptKind.fromJson(data) as T;
    }
    if (t == _iwfg38ma.DeployAttemptStage) {
      return _iwfg38ma.DeployAttemptStage.fromJson(data) as T;
    }
    if (t == _i7neienr.DeployProgressStatus) {
      return _i7neienr.DeployProgressStatus.fromJson(data) as T;
    }
    if (t == _imfv08in.DeployStageType) {
      return _imfv08in.DeployStageType.fromJson(data) as T;
    }
    if (t == _i5bwr1bn.DeployCause) {
      return _i5bwr1bn.DeployCause.fromJson(data) as T;
    }
    if (t == _ipat6207.AppStoreConnectCredential) {
      return _ipat6207.AppStoreConnectCredential.fromJson(data) as T;
    }
    if (t == _i1a97vwb.AppStoreConnectCredentialInfo) {
      return _i1a97vwb.AppStoreConnectCredentialInfo.fromJson(data) as T;
    }
    if (t == _ipat6207.GooglePlayCredential) {
      return _ipat6207.GooglePlayCredential.fromJson(data) as T;
    }
    if (t == _i1a97vwb.GooglePlayCredentialInfo) {
      return _i1a97vwb.GooglePlayCredentialInfo.fromJson(data) as T;
    }
    if (t == _inynab3f.StoreConnection) {
      return _inynab3f.StoreConnection.fromJson(data) as T;
    }
    if (t == _i8gm9lx9.StoreType) {
      return _i8gm9lx9.StoreType.fromJson(data) as T;
    }
    if (t == _if5r4f3f.AcceptedTerms) {
      return _if5r4f3f.AcceptedTerms.fromJson(data) as T;
    }
    if (t == _iw0d3v4e.AuthReferrer) {
      return _iw0d3v4e.AuthReferrer.fromJson(data) as T;
    }
    if (t == _i10ygl5a.AuthSource) {
      return _i10ygl5a.AuthSource.fromJson(data) as T;
    }
    if (t == _id23u3ft.AccountCause) {
      return _id23u3ft.AccountCause.fromJson(data) as T;
    }
    if (t == _i5oxzvt4.AuthCause) {
      return _i5oxzvt4.AuthCause.fromJson(data) as T;
    }
    if (t == _izu6vt31.AuthRevocationScope) {
      return _izu6vt31.AuthRevocationScope.fromJson(data) as T;
    }
    if (t == _ixgtavg7.AuthSessionType) {
      return _ixgtavg7.AuthSessionType.fromJson(data) as T;
    }
    if (t == _ipgl7nku.Terms) {
      return _ipgl7nku.Terms.fromJson(data) as T;
    }
    if (t == _iz26r0wp.User) {
      return _iz26r0wp.User.fromJson(data) as T;
    }
    if (t == _iu2mqg52.UserAccountStatus) {
      return _iu2mqg52.UserAccountStatus.fromJson(data) as T;
    }
    if (t == _iptirt7i.UserLabel) {
      return _iptirt7i.UserLabel.fromJson(data) as T;
    }
    if (t == _im281b2u.UserLabelMapping) {
      return _im281b2u.UserLabelMapping.fromJson(data) as T;
    }
    if (t == _io29g54w.AdminProjectInfo) {
      return _io29g54w.AdminProjectInfo.fromJson(data) as T;
    }
    if (t == _ijuf7cd8.AdminUserOwnerStatus) {
      return _ijuf7cd8.AdminUserOwnerStatus.fromJson(data) as T;
    }
    if (t == _inhawksa.AdminUserProjectMembership) {
      return _inhawksa.AdminUserProjectMembership.fromJson(data) as T;
    }
    if (t == _iebexyj8.AdminUserStatus) {
      return _iebexyj8.AdminUserStatus.fromJson(data) as T;
    }
    if (t == _iwizwi49.AdminVoucher) {
      return _iwizwi49.AdminVoucher.fromJson(data) as T;
    }
    if (t == _iu1ze8tv.PaymentsInvoiceStatus) {
      return _iu1ze8tv.PaymentsInvoiceStatus.fromJson(data) as T;
    }
    if (t == _iw02lteh.PaymentsStatus) {
      return _iw02lteh.PaymentsStatus.fromJson(data) as T;
    }
    if (t == _iv09xi1m.AndroidSigningAlreadySetException) {
      return _iv09xi1m.AndroidSigningAlreadySetException.fromJson(data) as T;
    }
    if (t == _ikq3sgbj.AppBuildAllowanceExceededException) {
      return _ikq3sgbj.AppBuildAllowanceExceededException.fromJson(data) as T;
    }
    if (t == _izin2q4a.AppPlatformNotSetUpException) {
      return _izin2q4a.AppPlatformNotSetUpException.fromJson(data) as T;
    }
    if (t == _ijed0rq9.AppPublishingDisabledException) {
      return _ijed0rq9.AppPublishingDisabledException.fromJson(data) as T;
    }
    if (t == _i0oah05k.AndroidPublishingSetup) {
      return _i0oah05k.AndroidPublishingSetup.fromJson(data) as T;
    }
    if (t == _iife4rxz.AndroidSigning) {
      return _iife4rxz.AndroidSigning.fromJson(data) as T;
    }
    if (t == _i652pele.AppBuildArtifact) {
      return _i652pele.AppBuildArtifact.fromJson(data) as T;
    }
    if (t == _i1ny4oxc.AppBuildArtifactKind) {
      return _i1ny4oxc.AppBuildArtifactKind.fromJson(data) as T;
    }
    if (t == _iyqovlj1.AppBuildDetail) {
      return _iyqovlj1.AppBuildDetail.fromJson(data) as T;
    }
    if (t == _i8bymbss.AppBuildRef) {
      return _i8bymbss.AppBuildRef.fromJson(data) as T;
    }
    if (t == _izrhxmsy.AppBuildStepInfo) {
      return _izrhxmsy.AppBuildStepInfo.fromJson(data) as T;
    }
    if (t == _ihsn401r.AppBuildStepLog) {
      return _ihsn401r.AppBuildStepLog.fromJson(data) as T;
    }
    if (t == _iyi5usgc.AppBuildSummary) {
      return _iyi5usgc.AppBuildSummary.fromJson(data) as T;
    }
    if (t == _i404f45k.AppBuildUsage) {
      return _i404f45k.AppBuildUsage.fromJson(data) as T;
    }
    if (t == _ig1623xk.AppBuildsUpload) {
      return _ig1623xk.AppBuildsUpload.fromJson(data) as T;
    }
    if (t == _iont5uuo.AppIdentifierChange) {
      return _iont5uuo.AppIdentifierChange.fromJson(data) as T;
    }
    if (t == _i2sj9x5l.AppPublishingSetup) {
      return _i2sj9x5l.AppPublishingSetup.fromJson(data) as T;
    }
    if (t == _iyc8rxjv.AppStoreAccess) {
      return _iyc8rxjv.AppStoreAccess.fromJson(data) as T;
    }
    if (t == _ijctux07.GeneratedAndroidKeystore) {
      return _ijctux07.GeneratedAndroidKeystore.fromJson(data) as T;
    }
    if (t == _ikj2epgu.GooglePlayAccess) {
      return _ikj2epgu.GooglePlayAccess.fromJson(data) as T;
    }
    if (t == _i10kzmhu.IosBundleIdRegistration) {
      return _i10kzmhu.IosBundleIdRegistration.fromJson(data) as T;
    }
    if (t == _inh3r59f.IosBundleIdRegistrationStatus) {
      return _inh3r59f.IosBundleIdRegistrationStatus.fromJson(data) as T;
    }
    if (t == _ixfxvxdd.IosPublishingSetup) {
      return _ixfxvxdd.IosPublishingSetup.fromJson(data) as T;
    }
    if (t == _ix6c9g8d.IosSigning) {
      return _ix6c9g8d.IosSigning.fromJson(data) as T;
    }
    if (t == _ihqdfodo.EmailMethodBlockedException) {
      return _ihqdfodo.EmailMethodBlockedException.fromJson(data) as T;
    }
    if (t == _ilk02hh2.UserAccountRegistrationDeniedException) {
      return _ilk02hh2.UserAccountRegistrationDeniedException.fromJson(data)
          as T;
    }
    if (t == _i8z78m78.AcceptedTermsDTO) {
      return _i8z78m78.AcceptedTermsDTO.fromJson(data) as T;
    }
    if (t == _ic6o6jk9.AuthTokenInfo) {
      return _ic6o6jk9.AuthTokenInfo.fromJson(data) as T;
    }
    if (t == _il367b51.RequiredTerms) {
      return _il367b51.RequiredTerms.fromJson(data) as T;
    }
    if (t == _i8767p8s.UsageSpendCapDeniedException) {
      return _i8767p8s.UsageSpendCapDeniedException.fromJson(data) as T;
    }
    if (t == _ibykmik2.VoucherRedemptionDeniedException) {
      return _ibykmik2.VoucherRedemptionDeniedException.fromJson(data) as T;
    }
    if (t == _ixkkqqw3.VoucherRedemptionDeniedReason) {
      return _ixkkqqw3.VoucherRedemptionDeniedReason.fromJson(data) as T;
    }
    if (t == _icy9c8g7.RedeemedVoucher) {
      return _icy9c8g7.RedeemedVoucher.fromJson(data) as T;
    }
    if (t == _igte1e9r.BucketAccessRevokedException) {
      return _igte1e9r.BucketAccessRevokedException.fromJson(data) as T;
    }
    if (t == _izuy2njw.BucketRateLimitExceededException) {
      return _izuy2njw.BucketRateLimitExceededException.fromJson(data) as T;
    }
    if (t == _ih9vxrpp.BucketStorageIdentityUnavailableException) {
      return _ih9vxrpp.BucketStorageIdentityUnavailableException.fromJson(data)
          as T;
    }
    if (t == _in5svsiw.DNSVerificationFailedException) {
      return _in5svsiw.DNSVerificationFailedException.fromJson(data) as T;
    }
    if (t == _iw8cnhxy.CustomDomainNameList) {
      return _iw8cnhxy.CustomDomainNameList.fromJson(data) as T;
    }
    if (t == _ivf1sqm0.CustomDomainNameWithDefaultDomains) {
      return _ivf1sqm0.CustomDomainNameWithDefaultDomains.fromJson(data) as T;
    }
    if (t == _ihvk6o6z.UploadTooLargeException) {
      return _ihvk6o6z.UploadTooLargeException.fromJson(data) as T;
    }
    if (t == _irxldgjy.InsightsConnectionDetail) {
      return _irxldgjy.InsightsConnectionDetail.fromJson(data) as T;
    }
    if (t == _ixr2s32y.DartSdkVersion) {
      return _ixr2s32y.DartSdkVersion.fromJson(data) as T;
    }
    if (t == _iv0kay60.DartSdkVersionPolicy) {
      return _iv0kay60.DartSdkVersionPolicy.fromJson(data) as T;
    }
    if (t == _ib7pq1fg.ProjectConfig) {
      return _ib7pq1fg.ProjectConfig.fromJson(data) as T;
    }
    if (t == _i0cd290p.ProjectInfo) {
      return _i0cd290p.ProjectInfo.fromJson(data) as T;
    }
    if (t == _iaa2toio.Timestamp) {
      return _iaa2toio.Timestamp.fromJson(data) as T;
    }
    if (t == _id87teh5.ProjectProfileUpdate) {
      return _id87teh5.ProjectProfileUpdate.fromJson(data) as T;
    }
    if (t == _iglg9o3u.CapsuleStatusUnavailableException) {
      return _iglg9o3u.CapsuleStatusUnavailableException.fromJson(data) as T;
    }
    if (t == _ivmk5dq6.CapsuleRuntimeStatus) {
      return _ivmk5dq6.CapsuleRuntimeStatus.fromJson(data) as T;
    }
    if (t == _iewvz7zd.DeployAttemptSummary) {
      return _iewvz7zd.DeployAttemptSummary.fromJson(data) as T;
    }
    if (t == _ilp6qxt4.BillingAccountBusyException) {
      return _ilp6qxt4.BillingAccountBusyException.fromJson(data) as T;
    }
    if (t == _iftewfwx.BillingInfoIncompleteException) {
      return _iftewfwx.BillingInfoIncompleteException.fromJson(data) as T;
    }
    if (t == _iv8o207k.DartSdkUnsupportedConstraintException) {
      return _iv8o207k.DartSdkUnsupportedConstraintException.fromJson(data)
          as T;
    }
    if (t == _inn0ooo2.DuplicateEntryException) {
      return _inn0ooo2.DuplicateEntryException.fromJson(data) as T;
    }
    if (t == _i8kl75v5.InvalidValueException) {
      return _i8kl75v5.InvalidValueException.fromJson(data) as T;
    }
    if (t == _ijqib2z2.NoCustomerBillingTypeException) {
      return _ijqib2z2.NoCustomerBillingTypeException.fromJson(data) as T;
    }
    if (t == _i8k8a030.NoSubscriptionException) {
      return _i8k8a030.NoSubscriptionException.fromJson(data) as T;
    }
    if (t == _iffy9d8d.NotFoundException) {
      return _iffy9d8d.NotFoundException.fromJson(data) as T;
    }
    if (t == _iawp7ytp.PlanChangeDeniedException) {
      return _iawp7ytp.PlanChangeDeniedException.fromJson(data) as T;
    }
    if (t == _iwnitgrm.PlanChangeDeniedReason) {
      return _iwnitgrm.PlanChangeDeniedReason.fromJson(data) as T;
    }
    if (t == _ijkhxmuq.ProcurementCancellationException) {
      return _ijkhxmuq.ProcurementCancellationException.fromJson(data) as T;
    }
    if (t == _iw0gwwvc.ProcurementDeniedException) {
      return _iw0gwwvc.ProcurementDeniedException.fromJson(data) as T;
    }
    if (t == _iibx2ckv.ProcurementDeniedReason) {
      return _iibx2ckv.ProcurementDeniedReason.fromJson(data) as T;
    }
    if (t == _iz0vc58a.ProjectSuspendedException) {
      return _iz0vc58a.ProjectSuspendedException.fromJson(data) as T;
    }
    if (t == _i8itwzl1.UnauthenticatedException) {
      return _i8itwzl1.UnauthenticatedException.fromJson(data) as T;
    }
    if (t == _is3nd795.UnauthorizedException) {
      return _is3nd795.UnauthorizedException.fromJson(data) as T;
    }
    if (t == _i0pso5ji.UsageSpendCapDeniedReason) {
      return _i0pso5ji.UsageSpendCapDeniedReason.fromJson(data) as T;
    }
    if (t == _is21hzeq.HttpResponseClass) {
      return _is21hzeq.HttpResponseClass.fromJson(data) as T;
    }
    if (t == _i3qziuyp.ServerpodRegion) {
      return _i3qziuyp.ServerpodRegion.fromJson(data) as T;
    }
    if (t == _i1i04ivn.PubsubEntry) {
      return _i1i04ivn.PubsubEntry.fromJson(data) as T;
    }
    if (t == _isc.getType<_icfmd76l.AppBuildFailureReason?>()) {
      return (data != null
              ? _icfmd76l.AppBuildFailureReason.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_inzpzayi.AppBuildStage?>()) {
      return (data != null ? _inzpzayi.AppBuildStage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8s6tf8y.AppBuildStatus?>()) {
      return (data != null ? _i8s6tf8y.AppBuildStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iy5t3gwf.AppBuildStepStatus?>()) {
      return (data != null ? _iy5t3gwf.AppBuildStepStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ij8v08n4.AppPlatform?>()) {
      return (data != null ? _ij8v08n4.AppPlatform.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icxgs6ao.UpcomingAppPlatform?>()) {
      return (data != null
              ? _icxgs6ao.UpcomingAppPlatform.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i4m2a6uw.BillingCustomerType?>()) {
      return (data != null
              ? _i4m2a6uw.BillingCustomerType.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i7vhubyw.BillingInfo?>()) {
      return (data != null ? _i7vhubyw.BillingInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i0j2fm74.BillingMappingType?>()) {
      return (data != null ? _i0j2fm74.BillingMappingType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izs8n7t0.InvoiceCause?>()) {
      return (data != null ? _izs8n7t0.InvoiceCause.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iry9161d.OwnerCause?>()) {
      return (data != null ? _iry9161d.OwnerCause.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iode8lcu.SubscriptionCause?>()) {
      return (data != null ? _iode8lcu.SubscriptionCause.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ik7ph1qq.VoucherCause?>()) {
      return (data != null ? _ik7ph1qq.VoucherCause.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7df4v4i.Owner?>()) {
      return (data != null ? _i7df4v4i.Owner.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikeafg5a.PaymentMethod?>()) {
      return (data != null ? _ikeafg5a.PaymentMethod.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i4cauyzh.PaymentMethodCard?>()) {
      return (data != null ? _i4cauyzh.PaymentMethodCard.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iq0xsybs.PaymentSetupIntent?>()) {
      return (data != null ? _iq0xsybs.PaymentSetupIntent.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ifggdq24.UsageSpendCap?>()) {
      return (data != null ? _ifggdq24.UsageSpendCap.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ikswfkzs.VatValidationStatus?>()) {
      return (data != null
              ? _ikswfkzs.VatValidationStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i676zbak.VoucherStatus?>()) {
      return (data != null ? _i676zbak.VoucherStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2gsen8i.BucketAccessRevocationReason?>()) {
      return (data != null
              ? _i2gsen8i.BucketAccessRevocationReason.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i8dv9s28.BucketFile?>()) {
      return (data != null ? _i8dv9s28.BucketFile.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ixt62bhu.BucketFileListing?>()) {
      return (data != null ? _ixt62bhu.BucketFileListing.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8eu07u2.BucketProvider?>()) {
      return (data != null ? _i8eu07u2.BucketProvider.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ikzjts3s.BucketResource?>()) {
      return (data != null ? _ikzjts3s.BucketResource.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_it8lkrr1.BucketServiceAccount?>()) {
      return (data != null
              ? _it8lkrr1.BucketServiceAccount.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i3vivpe2.BucketServiceAccountStatus?>()) {
      return (data != null
              ? _i3vivpe2.BucketServiceAccountStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_isqha6b2.BucketStatus?>()) {
      return (data != null ? _isqha6b2.BucketStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_in5j38rp.BucketVisibility?>()) {
      return (data != null ? _in5j38rp.BucketVisibility.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ixm27pxa.NoPriorDeploymentException?>()) {
      return (data != null
              ? _ixm27pxa.NoPriorDeploymentException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ibqxrsez.Capsule?>()) {
      return (data != null ? _ibqxrsez.Capsule.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilh5zv14.CapsuleResource?>()) {
      return (data != null ? _ilh5zv14.CapsuleResource.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2jsgnwd.ComputeInfo?>()) {
      return (data != null ? _i2jsgnwd.ComputeInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_isncq5hp.ComputeSizeOption?>()) {
      return (data != null ? _isncq5hp.ComputeSizeOption.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_itt1bys3.PendingConfigChanges?>()) {
      return (data != null
              ? _itt1bys3.PendingConfigChanges.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iheq245y.CustomDomainName?>()) {
      return (data != null ? _iheq245y.CustomDomainName.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ib41h1pi.DnsRecordType?>()) {
      return (data != null ? _ib41h1pi.DnsRecordType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ire28wq9.DomainNameStatus?>()) {
      return (data != null ? _ire28wq9.DomainNameStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8py5gak.DomainNameTarget?>()) {
      return (data != null ? _i8py5gak.DomainNameTarget.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_io3hi6yc.DatabaseSnapshotLimitException?>()) {
      return (data != null
              ? _io3hi6yc.DatabaseSnapshotLimitException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ifv8l1c3.BackupFrequency?>()) {
      return (data != null ? _ifv8l1c3.BackupFrequency.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iy6lcw8y.BackupSchedule?>()) {
      return (data != null ? _iy6lcw8y.BackupSchedule.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ipqxgh3i.DatabaseConnection?>()) {
      return (data != null ? _ipqxgh3i.DatabaseConnection.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_islskkwv.DatabaseInfo?>()) {
      return (data != null ? _islskkwv.DatabaseInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iptvro4o.DatabaseProvider?>()) {
      return (data != null ? _iptvro4o.DatabaseProvider.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_inz8j88p.DatabaseQuota?>()) {
      return (data != null ? _inz8j88p.DatabaseQuota.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i49mcfnh.DatabaseResource?>()) {
      return (data != null ? _i49mcfnh.DatabaseResource.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i6xy85up.DatabaseScaling?>()) {
      return (data != null ? _i6xy85up.DatabaseScaling.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ifxd5ia6.DatabaseSizeOption?>()) {
      return (data != null ? _ifxd5ia6.DatabaseSizeOption.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1q8jyc7.DatabaseSnapshot?>()) {
      return (data != null ? _i1q8jyc7.DatabaseSnapshot.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iiqkhpys.DatabaseUser?>()) {
      return (data != null ? _iiqkhpys.DatabaseUser.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7s8kwes.EnvironmentVariable?>()) {
      return (data != null
              ? _i7s8kwes.EnvironmentVariable.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iluqokqv.InternalEventMetadata?>()) {
      return (data != null
              ? _iluqokqv.InternalEventMetadata.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iwt7hqgw.LogRecord?>()) {
      return (data != null ? _iwt7hqgw.LogRecord.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izgm68si.CapsuleNetworkSeries?>()) {
      return (data != null
              ? _izgm68si.CapsuleNetworkSeries.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ifq3txzx.DatabaseMetrics?>()) {
      return (data != null ? _ifq3txzx.DatabaseMetrics.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihqubfzc.DatabaseMetricsStatus?>()) {
      return (data != null
              ? _ihqubfzc.DatabaseMetricsStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ixjvnalq.MetricSample?>()) {
      return (data != null ? _ixjvnalq.MetricSample.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igwmelc6.MetricsRange?>()) {
      return (data != null ? _igwmelc6.MetricsRange.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ia30stxm.PodResourceSeries?>()) {
      return (data != null ? _ia30stxm.PodResourceSeries.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9u2had9.ResponseClassSeries?>()) {
      return (data != null
              ? _i9u2had9.ResponseClassSeries.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i6f96f3s.ComputeCatalogInfo?>()) {
      return (data != null ? _i6f96f3s.ComputeCatalogInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ixsx3y2g.ComputeProductInfo?>()) {
      return (data != null ? _ixsx3y2g.ComputeProductInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ijiweskq.ComputeScalingInfo?>()) {
      return (data != null ? _ijiweskq.ComputeScalingInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ik99pp4r.ConcurrentSubscriptionUpdateException?>()) {
      return (data != null
              ? _ik99pp4r.ConcurrentSubscriptionUpdateException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i1kxda18.DatabaseCatalogInfo?>()) {
      return (data != null
              ? _i1kxda18.DatabaseCatalogInfo.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ie5edybc.DatabaseProductInfo?>()) {
      return (data != null
              ? _ie5edybc.DatabaseProductInfo.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i7kd6f8h.DatabaseScalingInfo?>()) {
      return (data != null
              ? _i7kd6f8h.DatabaseScalingInfo.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ioxhthdl.PlanInfo?>()) {
      return (data != null ? _ioxhthdl.PlanInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iagjhgs9.PlanType?>()) {
      return (data != null ? _iagjhgs9.PlanType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ica2axta.ProductBillingStatus?>()) {
      return (data != null
              ? _ica2axta.ProductBillingStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_is6epy3v.ProductType?>()) {
      return (data != null ? _is6epy3v.ProductType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwmabm4s.ProjectProductInfo?>()) {
      return (data != null ? _iwmabm4s.ProjectProductInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iera5yzg.SubscriptionInfo?>()) {
      return (data != null ? _iera5yzg.SubscriptionInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_immj5l46.Project?>()) {
      return (data != null ? _immj5l46.Project.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ic44wz71.ProjectCreationSource?>()) {
      return (data != null
              ? _ic44wz71.ProjectCreationSource.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iw7cdie6.ProjectLifecycleCause?>()) {
      return (data != null
              ? _iw7cdie6.ProjectLifecycleCause.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_isxdwq0u.ProjectLifecycleStatus?>()) {
      return (data != null
              ? _isxdwq0u.ProjectLifecycleStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ii3ojtfm.ProjectListFilter?>()) {
      return (data != null ? _ii3ojtfm.ProjectListFilter.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i58d5zzr.ProjectRole?>()) {
      return (data != null ? _i58d5zzr.ProjectRole.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iyeoiytn.ProjectSuspensionReason?>()) {
      return (data != null
              ? _iyeoiytn.ProjectSuspensionReason.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iw41fb37.Role?>()) {
      return (data != null ? _iw41fb37.Role.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icd2sct1.UserRoleMembership?>()) {
      return (data != null ? _icd2sct1.UserRoleMembership.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ikwy8e1b.BuildSecretType?>()) {
      return (data != null ? _ikwy8e1b.BuildSecretType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i3g0ekuz.SecretResource?>()) {
      return (data != null ? _i3g0ekuz.SecretResource.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_immhj4v3.SecretType?>()) {
      return (data != null ? _immhj4v3.SecretType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7kzg109.StoredSecretVersion?>()) {
      return (data != null
              ? _i7kzg109.StoredSecretVersion.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_im62j85v.CapsuleDeploymentStatus?>()) {
      return (data != null
              ? _im62j85v.CapsuleDeploymentStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i3wrl47t.CapsuleRevision?>()) {
      return (data != null ? _i3wrl47t.CapsuleRevision.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_in4d44nu.CapsuleState?>()) {
      return (data != null ? _in4d44nu.CapsuleState.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icnre768.CapsuleStatus?>()) {
      return (data != null ? _icnre768.CapsuleStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iov43xof.DeployAttempt?>()) {
      return (data != null ? _iov43xof.DeployAttempt.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iya32tlj.DeployAttemptKind?>()) {
      return (data != null ? _iya32tlj.DeployAttemptKind.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iwfg38ma.DeployAttemptStage?>()) {
      return (data != null ? _iwfg38ma.DeployAttemptStage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i7neienr.DeployProgressStatus?>()) {
      return (data != null
              ? _i7neienr.DeployProgressStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_imfv08in.DeployStageType?>()) {
      return (data != null ? _imfv08in.DeployStageType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i5bwr1bn.DeployCause?>()) {
      return (data != null ? _i5bwr1bn.DeployCause.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ipat6207.AppStoreConnectCredential?>()) {
      return (data != null
              ? _ipat6207.AppStoreConnectCredential.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i1a97vwb.AppStoreConnectCredentialInfo?>()) {
      return (data != null
              ? _i1a97vwb.AppStoreConnectCredentialInfo.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ipat6207.GooglePlayCredential?>()) {
      return (data != null
              ? _ipat6207.GooglePlayCredential.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i1a97vwb.GooglePlayCredentialInfo?>()) {
      return (data != null
              ? _i1a97vwb.GooglePlayCredentialInfo.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_inynab3f.StoreConnection?>()) {
      return (data != null ? _inynab3f.StoreConnection.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8gm9lx9.StoreType?>()) {
      return (data != null ? _i8gm9lx9.StoreType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_if5r4f3f.AcceptedTerms?>()) {
      return (data != null ? _if5r4f3f.AcceptedTerms.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iw0d3v4e.AuthReferrer?>()) {
      return (data != null ? _iw0d3v4e.AuthReferrer.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i10ygl5a.AuthSource?>()) {
      return (data != null ? _i10ygl5a.AuthSource.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_id23u3ft.AccountCause?>()) {
      return (data != null ? _id23u3ft.AccountCause.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5oxzvt4.AuthCause?>()) {
      return (data != null ? _i5oxzvt4.AuthCause.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izu6vt31.AuthRevocationScope?>()) {
      return (data != null
              ? _izu6vt31.AuthRevocationScope.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ixgtavg7.AuthSessionType?>()) {
      return (data != null ? _ixgtavg7.AuthSessionType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ipgl7nku.Terms?>()) {
      return (data != null ? _ipgl7nku.Terms.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iz26r0wp.User?>()) {
      return (data != null ? _iz26r0wp.User.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iu2mqg52.UserAccountStatus?>()) {
      return (data != null ? _iu2mqg52.UserAccountStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iptirt7i.UserLabel?>()) {
      return (data != null ? _iptirt7i.UserLabel.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_im281b2u.UserLabelMapping?>()) {
      return (data != null ? _im281b2u.UserLabelMapping.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_io29g54w.AdminProjectInfo?>()) {
      return (data != null ? _io29g54w.AdminProjectInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ijuf7cd8.AdminUserOwnerStatus?>()) {
      return (data != null
              ? _ijuf7cd8.AdminUserOwnerStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_inhawksa.AdminUserProjectMembership?>()) {
      return (data != null
              ? _inhawksa.AdminUserProjectMembership.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iebexyj8.AdminUserStatus?>()) {
      return (data != null ? _iebexyj8.AdminUserStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iwizwi49.AdminVoucher?>()) {
      return (data != null ? _iwizwi49.AdminVoucher.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iu1ze8tv.PaymentsInvoiceStatus?>()) {
      return (data != null
              ? _iu1ze8tv.PaymentsInvoiceStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iw02lteh.PaymentsStatus?>()) {
      return (data != null ? _iw02lteh.PaymentsStatus.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iv09xi1m.AndroidSigningAlreadySetException?>()) {
      return (data != null
              ? _iv09xi1m.AndroidSigningAlreadySetException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ikq3sgbj.AppBuildAllowanceExceededException?>()) {
      return (data != null
              ? _ikq3sgbj.AppBuildAllowanceExceededException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_izin2q4a.AppPlatformNotSetUpException?>()) {
      return (data != null
              ? _izin2q4a.AppPlatformNotSetUpException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ijed0rq9.AppPublishingDisabledException?>()) {
      return (data != null
              ? _ijed0rq9.AppPublishingDisabledException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i0oah05k.AndroidPublishingSetup?>()) {
      return (data != null
              ? _i0oah05k.AndroidPublishingSetup.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iife4rxz.AndroidSigning?>()) {
      return (data != null ? _iife4rxz.AndroidSigning.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i652pele.AppBuildArtifact?>()) {
      return (data != null ? _i652pele.AppBuildArtifact.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1ny4oxc.AppBuildArtifactKind?>()) {
      return (data != null
              ? _i1ny4oxc.AppBuildArtifactKind.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iyqovlj1.AppBuildDetail?>()) {
      return (data != null ? _iyqovlj1.AppBuildDetail.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8bymbss.AppBuildRef?>()) {
      return (data != null ? _i8bymbss.AppBuildRef.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izrhxmsy.AppBuildStepInfo?>()) {
      return (data != null ? _izrhxmsy.AppBuildStepInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ihsn401r.AppBuildStepLog?>()) {
      return (data != null ? _ihsn401r.AppBuildStepLog.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iyi5usgc.AppBuildSummary?>()) {
      return (data != null ? _iyi5usgc.AppBuildSummary.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i404f45k.AppBuildUsage?>()) {
      return (data != null ? _i404f45k.AppBuildUsage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ig1623xk.AppBuildsUpload?>()) {
      return (data != null ? _ig1623xk.AppBuildsUpload.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iont5uuo.AppIdentifierChange?>()) {
      return (data != null
              ? _iont5uuo.AppIdentifierChange.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i2sj9x5l.AppPublishingSetup?>()) {
      return (data != null ? _i2sj9x5l.AppPublishingSetup.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iyc8rxjv.AppStoreAccess?>()) {
      return (data != null ? _iyc8rxjv.AppStoreAccess.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ijctux07.GeneratedAndroidKeystore?>()) {
      return (data != null
              ? _ijctux07.GeneratedAndroidKeystore.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ikj2epgu.GooglePlayAccess?>()) {
      return (data != null ? _ikj2epgu.GooglePlayAccess.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i10kzmhu.IosBundleIdRegistration?>()) {
      return (data != null
              ? _i10kzmhu.IosBundleIdRegistration.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_inh3r59f.IosBundleIdRegistrationStatus?>()) {
      return (data != null
              ? _inh3r59f.IosBundleIdRegistrationStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ixfxvxdd.IosPublishingSetup?>()) {
      return (data != null ? _ixfxvxdd.IosPublishingSetup.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ix6c9g8d.IosSigning?>()) {
      return (data != null ? _ix6c9g8d.IosSigning.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ihqdfodo.EmailMethodBlockedException?>()) {
      return (data != null
              ? _ihqdfodo.EmailMethodBlockedException.fromJson(data)
              : null)
          as T;
    }
    if (t ==
        _isc.getType<_ilk02hh2.UserAccountRegistrationDeniedException?>()) {
      return (data != null
              ? _ilk02hh2.UserAccountRegistrationDeniedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i8z78m78.AcceptedTermsDTO?>()) {
      return (data != null ? _i8z78m78.AcceptedTermsDTO.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ic6o6jk9.AuthTokenInfo?>()) {
      return (data != null ? _ic6o6jk9.AuthTokenInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_il367b51.RequiredTerms?>()) {
      return (data != null ? _il367b51.RequiredTerms.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8767p8s.UsageSpendCapDeniedException?>()) {
      return (data != null
              ? _i8767p8s.UsageSpendCapDeniedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ibykmik2.VoucherRedemptionDeniedException?>()) {
      return (data != null
              ? _ibykmik2.VoucherRedemptionDeniedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ixkkqqw3.VoucherRedemptionDeniedReason?>()) {
      return (data != null
              ? _ixkkqqw3.VoucherRedemptionDeniedReason.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_icy9c8g7.RedeemedVoucher?>()) {
      return (data != null ? _icy9c8g7.RedeemedVoucher.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_igte1e9r.BucketAccessRevokedException?>()) {
      return (data != null
              ? _igte1e9r.BucketAccessRevokedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_izuy2njw.BucketRateLimitExceededException?>()) {
      return (data != null
              ? _izuy2njw.BucketRateLimitExceededException.fromJson(data)
              : null)
          as T;
    }
    if (t ==
        _isc.getType<_ih9vxrpp.BucketStorageIdentityUnavailableException?>()) {
      return (data != null
              ? _ih9vxrpp.BucketStorageIdentityUnavailableException.fromJson(
                  data,
                )
              : null)
          as T;
    }
    if (t == _isc.getType<_in5svsiw.DNSVerificationFailedException?>()) {
      return (data != null
              ? _in5svsiw.DNSVerificationFailedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iw8cnhxy.CustomDomainNameList?>()) {
      return (data != null
              ? _iw8cnhxy.CustomDomainNameList.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ivf1sqm0.CustomDomainNameWithDefaultDomains?>()) {
      return (data != null
              ? _ivf1sqm0.CustomDomainNameWithDefaultDomains.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ihvk6o6z.UploadTooLargeException?>()) {
      return (data != null
              ? _ihvk6o6z.UploadTooLargeException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_irxldgjy.InsightsConnectionDetail?>()) {
      return (data != null
              ? _irxldgjy.InsightsConnectionDetail.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ixr2s32y.DartSdkVersion?>()) {
      return (data != null ? _ixr2s32y.DartSdkVersion.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iv0kay60.DartSdkVersionPolicy?>()) {
      return (data != null
              ? _iv0kay60.DartSdkVersionPolicy.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ib7pq1fg.ProjectConfig?>()) {
      return (data != null ? _ib7pq1fg.ProjectConfig.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0cd290p.ProjectInfo?>()) {
      return (data != null ? _i0cd290p.ProjectInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iaa2toio.Timestamp?>()) {
      return (data != null ? _iaa2toio.Timestamp.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_id87teh5.ProjectProfileUpdate?>()) {
      return (data != null
              ? _id87teh5.ProjectProfileUpdate.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iglg9o3u.CapsuleStatusUnavailableException?>()) {
      return (data != null
              ? _iglg9o3u.CapsuleStatusUnavailableException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ivmk5dq6.CapsuleRuntimeStatus?>()) {
      return (data != null
              ? _ivmk5dq6.CapsuleRuntimeStatus.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iewvz7zd.DeployAttemptSummary?>()) {
      return (data != null
              ? _iewvz7zd.DeployAttemptSummary.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ilp6qxt4.BillingAccountBusyException?>()) {
      return (data != null
              ? _ilp6qxt4.BillingAccountBusyException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iftewfwx.BillingInfoIncompleteException?>()) {
      return (data != null
              ? _iftewfwx.BillingInfoIncompleteException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iv8o207k.DartSdkUnsupportedConstraintException?>()) {
      return (data != null
              ? _iv8o207k.DartSdkUnsupportedConstraintException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_inn0ooo2.DuplicateEntryException?>()) {
      return (data != null
              ? _inn0ooo2.DuplicateEntryException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i8kl75v5.InvalidValueException?>()) {
      return (data != null
              ? _i8kl75v5.InvalidValueException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ijqib2z2.NoCustomerBillingTypeException?>()) {
      return (data != null
              ? _ijqib2z2.NoCustomerBillingTypeException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i8k8a030.NoSubscriptionException?>()) {
      return (data != null
              ? _i8k8a030.NoSubscriptionException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iffy9d8d.NotFoundException?>()) {
      return (data != null ? _iffy9d8d.NotFoundException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iawp7ytp.PlanChangeDeniedException?>()) {
      return (data != null
              ? _iawp7ytp.PlanChangeDeniedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iwnitgrm.PlanChangeDeniedReason?>()) {
      return (data != null
              ? _iwnitgrm.PlanChangeDeniedReason.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ijkhxmuq.ProcurementCancellationException?>()) {
      return (data != null
              ? _ijkhxmuq.ProcurementCancellationException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iw0gwwvc.ProcurementDeniedException?>()) {
      return (data != null
              ? _iw0gwwvc.ProcurementDeniedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iibx2ckv.ProcurementDeniedReason?>()) {
      return (data != null
              ? _iibx2ckv.ProcurementDeniedReason.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iz0vc58a.ProjectSuspendedException?>()) {
      return (data != null
              ? _iz0vc58a.ProjectSuspendedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i8itwzl1.UnauthenticatedException?>()) {
      return (data != null
              ? _i8itwzl1.UnauthenticatedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_is3nd795.UnauthorizedException?>()) {
      return (data != null
              ? _is3nd795.UnauthorizedException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i0pso5ji.UsageSpendCapDeniedReason?>()) {
      return (data != null
              ? _i0pso5ji.UsageSpendCapDeniedReason.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_is21hzeq.HttpResponseClass?>()) {
      return (data != null ? _is21hzeq.HttpResponseClass.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i3qziuyp.ServerpodRegion?>()) {
      return (data != null ? _i3qziuyp.ServerpodRegion.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1i04ivn.PubsubEntry?>()) {
      return (data != null ? _i1i04ivn.PubsubEntry.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_immj5l46.Project>) {
      return (data as List)
              .map((e) => deserialize<_immj5l46.Project>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_immj5l46.Project>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_immj5l46.Project>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i8dv9s28.BucketFile>) {
      return (data as List)
              .map((e) => deserialize<_i8dv9s28.BucketFile>(e))
              .toList()
          as T;
    }
    if (t == List<_ixjvnalq.MetricSample>) {
      return (data as List)
              .map((e) => deserialize<_ixjvnalq.MetricSample>(e))
              .toList()
          as T;
    }
    if (t == List<_i9u2had9.ResponseClassSeries>) {
      return (data as List)
              .map((e) => deserialize<_i9u2had9.ResponseClassSeries>(e))
              .toList()
          as T;
    }
    if (t == List<_ixsx3y2g.ComputeProductInfo>) {
      return (data as List)
              .map((e) => deserialize<_ixsx3y2g.ComputeProductInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_ie5edybc.DatabaseProductInfo>) {
      return (data as List)
              .map((e) => deserialize<_ie5edybc.DatabaseProductInfo>(e))
              .toList()
          as T;
    }
    if (t == List<double>) {
      return (data as List).map((e) => deserialize<double>(e)).toList() as T;
    }
    if (t == List<_iwmabm4s.ProjectProductInfo>) {
      return (data as List)
              .map((e) => deserialize<_iwmabm4s.ProjectProductInfo>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iwmabm4s.ProjectProductInfo>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iwmabm4s.ProjectProductInfo>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iw41fb37.Role>) {
      return (data as List).map((e) => deserialize<_iw41fb37.Role>(e)).toList()
          as T;
    }
    if (t == _isc.getType<List<_iw41fb37.Role>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iw41fb37.Role>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_ibqxrsez.Capsule>) {
      return (data as List)
              .map((e) => deserialize<_ibqxrsez.Capsule>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ibqxrsez.Capsule>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ibqxrsez.Capsule>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_icd2sct1.UserRoleMembership>) {
      return (data as List)
              .map((e) => deserialize<_icd2sct1.UserRoleMembership>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_icd2sct1.UserRoleMembership>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_icd2sct1.UserRoleMembership>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i7kzg109.StoredSecretVersion>) {
      return (data as List)
              .map((e) => deserialize<_i7kzg109.StoredSecretVersion>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_i7kzg109.StoredSecretVersion>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i7kzg109.StoredSecretVersion>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<_iwfg38ma.DeployAttemptStage>) {
      return (data as List)
              .map((e) => deserialize<_iwfg38ma.DeployAttemptStage>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iwfg38ma.DeployAttemptStage>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iwfg38ma.DeployAttemptStage>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_im281b2u.UserLabelMapping>) {
      return (data as List)
              .map((e) => deserialize<_im281b2u.UserLabelMapping>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_im281b2u.UserLabelMapping>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_im281b2u.UserLabelMapping>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iw02lteh.PaymentsStatus>) {
      return (data as List)
              .map((e) => deserialize<_iw02lteh.PaymentsStatus>(e))
              .toList()
          as T;
    }
    if (t == List<_i58d5zzr.ProjectRole>) {
      return (data as List)
              .map((e) => deserialize<_i58d5zzr.ProjectRole>(e))
              .toList()
          as T;
    }
    if (t == List<_inhawksa.AdminUserProjectMembership>) {
      return (data as List)
              .map((e) => deserialize<_inhawksa.AdminUserProjectMembership>(e))
              .toList()
          as T;
    }
    if (t == List<_izrhxmsy.AppBuildStepInfo>) {
      return (data as List)
              .map((e) => deserialize<_izrhxmsy.AppBuildStepInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i8bymbss.AppBuildRef>) {
      return (data as List)
              .map((e) => deserialize<_i8bymbss.AppBuildRef>(e))
              .toList()
          as T;
    }
    if (t == List<_iont5uuo.AppIdentifierChange>) {
      return (data as List)
              .map((e) => deserialize<_iont5uuo.AppIdentifierChange>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_iont5uuo.AppIdentifierChange>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_iont5uuo.AppIdentifierChange>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_iheq245y.CustomDomainName>) {
      return (data as List)
              .map((e) => deserialize<_iheq245y.CustomDomainName>(e))
              .toList()
          as T;
    }
    if (t == Map<_i8py5gak.DomainNameTarget, String>) {
      return Map.fromEntries(
            (data as List).map(
              (e) => MapEntry(
                deserialize<_i8py5gak.DomainNameTarget>(e['k']),
                deserialize<String>(e['v']),
              ),
            ),
          )
          as T;
    }
    if (t == List<_ixr2s32y.DartSdkVersion>) {
      return (data as List)
              .map((e) => deserialize<_ixr2s32y.DartSdkVersion>(e))
              .toList()
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<Map<String, String>>) {
      return (data as List)
              .map((e) => deserialize<Map<String, String>>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _isc.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
          )
          as T;
    }
    if (t == List<(String, String)>) {
      return (data as List)
              .map((e) => deserialize<(String, String)>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<(String, String)>()) {
      return (
            deserialize<String>(((data as Map)['p'] as List)[0]),
            deserialize<String>(data['p'][1]),
          )
          as T;
    }
    if (t == _isc.getType<(String, String)>()) {
      return (
            deserialize<String>(((data as Map)['p'] as List)[0]),
            deserialize<String>(data['p'][1]),
          )
          as T;
    }
    if (t == List<_iavjecni.Project>) {
      return (data as List)
              .map((e) => deserialize<_iavjecni.Project>(e))
              .toList()
          as T;
    }
    if (t == List<_ixukenxa.ProjectInfo>) {
      return (data as List)
              .map((e) => deserialize<_ixukenxa.ProjectInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_i51mvi6s.DeployAttempt>) {
      return (data as List)
              .map((e) => deserialize<_i51mvi6s.DeployAttempt>(e))
              .toList()
          as T;
    }
    if (t == List<_ibu0ogga.User>) {
      return (data as List).map((e) => deserialize<_ibu0ogga.User>(e)).toList()
          as T;
    }
    if (t == List<_io9j0but.ProjectRole>) {
      return (data as List)
              .map((e) => deserialize<_io9j0but.ProjectRole>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_io9j0but.ProjectRole>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_io9j0but.ProjectRole>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i0pr0suh.AdminVoucher>) {
      return (data as List)
              .map((e) => deserialize<_i0pr0suh.AdminVoucher>(e))
              .toList()
          as T;
    }
    if (t == List<_id4pe5bk.AppPlatform>) {
      return (data as List)
              .map((e) => deserialize<_id4pe5bk.AppPlatform>(e))
              .toList()
          as T;
    }
    if (t == Map<_id4pe5bk.AppPlatform, String>) {
      return Map.fromEntries(
            (data as List).map(
              (e) => MapEntry(
                deserialize<_id4pe5bk.AppPlatform>(e['k']),
                deserialize<String>(e['v']),
              ),
            ),
          )
          as T;
    }
    if (t == _isc.getType<Map<_id4pe5bk.AppPlatform, String>?>()) {
      return (data != null
              ? Map.fromEntries(
                  (data as List).map(
                    (e) => MapEntry(
                      deserialize<_id4pe5bk.AppPlatform>(e['k']),
                      deserialize<String>(e['v']),
                    ),
                  ),
                )
              : null)
          as T;
    }
    if (t == _isc.getType<Map<String, String>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<String>(v)),
                )
              : null)
          as T;
    }
    if (t == List<_iy6jkon8.AppBuildSummary>) {
      return (data as List)
              .map((e) => deserialize<_iy6jkon8.AppBuildSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i7xp31jp.AppBuildArtifact>) {
      return (data as List)
              .map((e) => deserialize<_i7xp31jp.AppBuildArtifact>(e))
              .toList()
          as T;
    }
    if (t == List<_i4oajha3.UpcomingAppPlatform>) {
      return (data as List)
              .map((e) => deserialize<_i4oajha3.UpcomingAppPlatform>(e))
              .toList()
          as T;
    }
    if (t == List<_iu79vy7r.RequiredTerms>) {
      return (data as List)
              .map((e) => deserialize<_iu79vy7r.RequiredTerms>(e))
              .toList()
          as T;
    }
    if (t == List<_irrma5ts.AcceptedTermsDTO>) {
      return (data as List)
              .map((e) => deserialize<_irrma5ts.AcceptedTermsDTO>(e))
              .toList()
          as T;
    }
    if (t == List<_i9cx54ed.AuthTokenInfo>) {
      return (data as List)
              .map((e) => deserialize<_i9cx54ed.AuthTokenInfo>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_irrma5ts.AcceptedTermsDTO>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_irrma5ts.AcceptedTermsDTO>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_itisjjd4.PaymentMethod>) {
      return (data as List)
              .map((e) => deserialize<_itisjjd4.PaymentMethod>(e))
              .toList()
          as T;
    }
    if (t == List<_itj7xmug.BucketResource>) {
      return (data as List)
              .map((e) => deserialize<_itj7xmug.BucketResource>(e))
              .toList()
          as T;
    }
    if (t == List<_iztc790o.DatabaseUser>) {
      return (data as List)
              .map((e) => deserialize<_iztc790o.DatabaseUser>(e))
              .toList()
          as T;
    }
    if (t == List<_ia6js50c.DatabaseSnapshot>) {
      return (data as List)
              .map((e) => deserialize<_ia6js50c.DatabaseSnapshot>(e))
              .toList()
          as T;
    }
    if (t == List<_i82frs35.EnvironmentVariable>) {
      return (data as List)
              .map((e) => deserialize<_i82frs35.EnvironmentVariable>(e))
              .toList()
          as T;
    }
    if (t == List<_ie2iiqds.PodResourceSeries>) {
      return (data as List)
              .map((e) => deserialize<_ie2iiqds.PodResourceSeries>(e))
              .toList()
          as T;
    }
    if (t == List<_i2pv1k63.SubscriptionInfo>) {
      return (data as List)
              .map((e) => deserialize<_i2pv1k63.SubscriptionInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_ibsngdn1.PlanInfo>) {
      return (data as List)
              .map((e) => deserialize<_ibsngdn1.PlanInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_iavafiww.Role>) {
      return (data as List).map((e) => deserialize<_iavafiww.Role>(e)).toList()
          as T;
    }
    if (t == List<_iy77socp.DeployAttemptStage>) {
      return (data as List)
              .map((e) => deserialize<_iy77socp.DeployAttemptStage>(e))
              .toList()
          as T;
    }
    if (t == List<_ibvsp6v6.StoreConnection>) {
      return (data as List)
              .map((e) => deserialize<_ibvsp6v6.StoreConnection>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _icfmd76l.AppBuildFailureReason => 'AppBuildFailureReason',
      _inzpzayi.AppBuildStage => 'AppBuildStage',
      _i8s6tf8y.AppBuildStatus => 'AppBuildStatus',
      _iy5t3gwf.AppBuildStepStatus => 'AppBuildStepStatus',
      _ij8v08n4.AppPlatform => 'AppPlatform',
      _icxgs6ao.UpcomingAppPlatform => 'UpcomingAppPlatform',
      _i4m2a6uw.BillingCustomerType => 'BillingCustomerType',
      _i7vhubyw.BillingInfo => 'BillingInfo',
      _i0j2fm74.BillingMappingType => 'BillingMappingType',
      _izs8n7t0.InvoiceCause => 'InvoiceCause',
      _iry9161d.OwnerCause => 'OwnerCause',
      _iode8lcu.SubscriptionCause => 'SubscriptionCause',
      _ik7ph1qq.VoucherCause => 'VoucherCause',
      _i7df4v4i.Owner => 'Owner',
      _ikeafg5a.PaymentMethod => 'PaymentMethod',
      _i4cauyzh.PaymentMethodCard => 'PaymentMethodCard',
      _iq0xsybs.PaymentSetupIntent => 'PaymentSetupIntent',
      _ifggdq24.UsageSpendCap => 'UsageSpendCap',
      _ikswfkzs.VatValidationStatus => 'VatValidationStatus',
      _i676zbak.VoucherStatus => 'VoucherStatus',
      _i2gsen8i.BucketAccessRevocationReason => 'BucketAccessRevocationReason',
      _i8dv9s28.BucketFile => 'BucketFile',
      _ixt62bhu.BucketFileListing => 'BucketFileListing',
      _i8eu07u2.BucketProvider => 'BucketProvider',
      _ikzjts3s.BucketResource => 'BucketResource',
      _it8lkrr1.BucketServiceAccount => 'BucketServiceAccount',
      _i3vivpe2.BucketServiceAccountStatus => 'BucketServiceAccountStatus',
      _isqha6b2.BucketStatus => 'BucketStatus',
      _in5j38rp.BucketVisibility => 'BucketVisibility',
      _ixm27pxa.NoPriorDeploymentException => 'NoPriorDeploymentException',
      _ibqxrsez.Capsule => 'Capsule',
      _ilh5zv14.CapsuleResource => 'CapsuleResource',
      _i2jsgnwd.ComputeInfo => 'ComputeInfo',
      _isncq5hp.ComputeSizeOption => 'ComputeSizeOption',
      _itt1bys3.PendingConfigChanges => 'PendingConfigChanges',
      _iheq245y.CustomDomainName => 'CustomDomainName',
      _ib41h1pi.DnsRecordType => 'DnsRecordType',
      _ire28wq9.DomainNameStatus => 'DomainNameStatus',
      _i8py5gak.DomainNameTarget => 'DomainNameTarget',
      _io3hi6yc.DatabaseSnapshotLimitException =>
        'DatabaseSnapshotLimitException',
      _ifv8l1c3.BackupFrequency => 'BackupFrequency',
      _iy6lcw8y.BackupSchedule => 'BackupSchedule',
      _ipqxgh3i.DatabaseConnection => 'DatabaseConnection',
      _islskkwv.DatabaseInfo => 'DatabaseInfo',
      _iptvro4o.DatabaseProvider => 'DatabaseProvider',
      _inz8j88p.DatabaseQuota => 'DatabaseQuota',
      _i49mcfnh.DatabaseResource => 'DatabaseResource',
      _i6xy85up.DatabaseScaling => 'DatabaseScaling',
      _ifxd5ia6.DatabaseSizeOption => 'DatabaseSizeOption',
      _i1q8jyc7.DatabaseSnapshot => 'DatabaseSnapshot',
      _iiqkhpys.DatabaseUser => 'DatabaseUser',
      _i7s8kwes.EnvironmentVariable => 'EnvironmentVariable',
      _iluqokqv.InternalEventMetadata => 'InternalEventMetadata',
      _iwt7hqgw.LogRecord => 'LogRecord',
      _izgm68si.CapsuleNetworkSeries => 'CapsuleNetworkSeries',
      _ifq3txzx.DatabaseMetrics => 'DatabaseMetrics',
      _ihqubfzc.DatabaseMetricsStatus => 'DatabaseMetricsStatus',
      _ixjvnalq.MetricSample => 'MetricSample',
      _igwmelc6.MetricsRange => 'MetricsRange',
      _ia30stxm.PodResourceSeries => 'PodResourceSeries',
      _i9u2had9.ResponseClassSeries => 'ResponseClassSeries',
      _i6f96f3s.ComputeCatalogInfo => 'ComputeCatalogInfo',
      _ixsx3y2g.ComputeProductInfo => 'ComputeProductInfo',
      _ijiweskq.ComputeScalingInfo => 'ComputeScalingInfo',
      _ik99pp4r.ConcurrentSubscriptionUpdateException =>
        'ConcurrentSubscriptionUpdateException',
      _i1kxda18.DatabaseCatalogInfo => 'DatabaseCatalogInfo',
      _ie5edybc.DatabaseProductInfo => 'DatabaseProductInfo',
      _i7kd6f8h.DatabaseScalingInfo => 'DatabaseScalingInfo',
      _ioxhthdl.PlanInfo => 'PlanInfo',
      _iagjhgs9.PlanType => 'PlanType',
      _ica2axta.ProductBillingStatus => 'ProductBillingStatus',
      _is6epy3v.ProductType => 'ProductType',
      _iwmabm4s.ProjectProductInfo => 'ProjectProductInfo',
      _iera5yzg.SubscriptionInfo => 'SubscriptionInfo',
      _immj5l46.Project => 'Project',
      _ic44wz71.ProjectCreationSource => 'ProjectCreationSource',
      _iw7cdie6.ProjectLifecycleCause => 'ProjectLifecycleCause',
      _isxdwq0u.ProjectLifecycleStatus => 'ProjectLifecycleStatus',
      _ii3ojtfm.ProjectListFilter => 'ProjectListFilter',
      _i58d5zzr.ProjectRole => 'ProjectRole',
      _iyeoiytn.ProjectSuspensionReason => 'ProjectSuspensionReason',
      _iw41fb37.Role => 'Role',
      _icd2sct1.UserRoleMembership => 'UserRoleMembership',
      _ikwy8e1b.BuildSecretType => 'BuildSecretType',
      _i3g0ekuz.SecretResource => 'SecretResource',
      _immhj4v3.SecretType => 'SecretType',
      _i7kzg109.StoredSecretVersion => 'StoredSecretVersion',
      _im62j85v.CapsuleDeploymentStatus => 'CapsuleDeploymentStatus',
      _i3wrl47t.CapsuleRevision => 'CapsuleRevision',
      _in4d44nu.CapsuleState => 'CapsuleState',
      _icnre768.CapsuleStatus => 'CapsuleStatus',
      _iov43xof.DeployAttempt => 'DeployAttempt',
      _iya32tlj.DeployAttemptKind => 'DeployAttemptKind',
      _iwfg38ma.DeployAttemptStage => 'DeployAttemptStage',
      _i7neienr.DeployProgressStatus => 'DeployProgressStatus',
      _imfv08in.DeployStageType => 'DeployStageType',
      _i5bwr1bn.DeployCause => 'DeployCause',
      _ipat6207.AppStoreConnectCredential => 'AppStoreConnectCredential',
      _i1a97vwb.AppStoreConnectCredentialInfo =>
        'AppStoreConnectCredentialInfo',
      _ipat6207.GooglePlayCredential => 'GooglePlayCredential',
      _i1a97vwb.GooglePlayCredentialInfo => 'GooglePlayCredentialInfo',
      _inynab3f.StoreConnection => 'StoreConnection',
      _i8gm9lx9.StoreType => 'StoreType',
      _if5r4f3f.AcceptedTerms => 'AcceptedTerms',
      _iw0d3v4e.AuthReferrer => 'AuthReferrer',
      _i10ygl5a.AuthSource => 'AuthSource',
      _id23u3ft.AccountCause => 'AccountCause',
      _i5oxzvt4.AuthCause => 'AuthCause',
      _izu6vt31.AuthRevocationScope => 'AuthRevocationScope',
      _ixgtavg7.AuthSessionType => 'AuthSessionType',
      _ipgl7nku.Terms => 'Terms',
      _iz26r0wp.User => 'User',
      _iu2mqg52.UserAccountStatus => 'UserAccountStatus',
      _iptirt7i.UserLabel => 'UserLabel',
      _im281b2u.UserLabelMapping => 'UserLabelMapping',
      _io29g54w.AdminProjectInfo => 'AdminProjectInfo',
      _ijuf7cd8.AdminUserOwnerStatus => 'AdminUserOwnerStatus',
      _inhawksa.AdminUserProjectMembership => 'AdminUserProjectMembership',
      _iebexyj8.AdminUserStatus => 'AdminUserStatus',
      _iwizwi49.AdminVoucher => 'AdminVoucher',
      _iu1ze8tv.PaymentsInvoiceStatus => 'PaymentsInvoiceStatus',
      _iw02lteh.PaymentsStatus => 'PaymentsStatus',
      _iv09xi1m.AndroidSigningAlreadySetException =>
        'AndroidSigningAlreadySetException',
      _ikq3sgbj.AppBuildAllowanceExceededException =>
        'AppBuildAllowanceExceededException',
      _izin2q4a.AppPlatformNotSetUpException => 'AppPlatformNotSetUpException',
      _ijed0rq9.AppPublishingDisabledException =>
        'AppPublishingDisabledException',
      _i0oah05k.AndroidPublishingSetup => 'AndroidPublishingSetup',
      _iife4rxz.AndroidSigning => 'AndroidSigning',
      _i652pele.AppBuildArtifact => 'AppBuildArtifact',
      _i1ny4oxc.AppBuildArtifactKind => 'AppBuildArtifactKind',
      _iyqovlj1.AppBuildDetail => 'AppBuildDetail',
      _i8bymbss.AppBuildRef => 'AppBuildRef',
      _izrhxmsy.AppBuildStepInfo => 'AppBuildStepInfo',
      _ihsn401r.AppBuildStepLog => 'AppBuildStepLog',
      _iyi5usgc.AppBuildSummary => 'AppBuildSummary',
      _i404f45k.AppBuildUsage => 'AppBuildUsage',
      _ig1623xk.AppBuildsUpload => 'AppBuildsUpload',
      _iont5uuo.AppIdentifierChange => 'AppIdentifierChange',
      _i2sj9x5l.AppPublishingSetup => 'AppPublishingSetup',
      _iyc8rxjv.AppStoreAccess => 'AppStoreAccess',
      _ijctux07.GeneratedAndroidKeystore => 'GeneratedAndroidKeystore',
      _ikj2epgu.GooglePlayAccess => 'GooglePlayAccess',
      _i10kzmhu.IosBundleIdRegistration => 'IosBundleIdRegistration',
      _inh3r59f.IosBundleIdRegistrationStatus =>
        'IosBundleIdRegistrationStatus',
      _ixfxvxdd.IosPublishingSetup => 'IosPublishingSetup',
      _ix6c9g8d.IosSigning => 'IosSigning',
      _ihqdfodo.EmailMethodBlockedException => 'EmailMethodBlockedException',
      _ilk02hh2.UserAccountRegistrationDeniedException =>
        'UserAccountRegistrationDeniedException',
      _i8z78m78.AcceptedTermsDTO => 'AcceptedTermsDTO',
      _ic6o6jk9.AuthTokenInfo => 'AuthTokenInfo',
      _il367b51.RequiredTerms => 'RequiredTerms',
      _i8767p8s.UsageSpendCapDeniedException => 'UsageSpendCapDeniedException',
      _ibykmik2.VoucherRedemptionDeniedException =>
        'VoucherRedemptionDeniedException',
      _ixkkqqw3.VoucherRedemptionDeniedReason =>
        'VoucherRedemptionDeniedReason',
      _icy9c8g7.RedeemedVoucher => 'RedeemedVoucher',
      _igte1e9r.BucketAccessRevokedException => 'BucketAccessRevokedException',
      _izuy2njw.BucketRateLimitExceededException =>
        'BucketRateLimitExceededException',
      _ih9vxrpp.BucketStorageIdentityUnavailableException =>
        'BucketStorageIdentityUnavailableException',
      _in5svsiw.DNSVerificationFailedException =>
        'DNSVerificationFailedException',
      _iw8cnhxy.CustomDomainNameList => 'CustomDomainNameList',
      _ivf1sqm0.CustomDomainNameWithDefaultDomains =>
        'CustomDomainNameWithDefaultDomains',
      _ihvk6o6z.UploadTooLargeException => 'UploadTooLargeException',
      _irxldgjy.InsightsConnectionDetail => 'InsightsConnectionDetail',
      _ixr2s32y.DartSdkVersion => 'DartSdkVersion',
      _iv0kay60.DartSdkVersionPolicy => 'DartSdkVersionPolicy',
      _ib7pq1fg.ProjectConfig => 'ProjectConfig',
      _i0cd290p.ProjectInfo => 'ProjectInfo',
      _iaa2toio.Timestamp => 'Timestamp',
      _id87teh5.ProjectProfileUpdate => 'ProjectProfileUpdate',
      _iglg9o3u.CapsuleStatusUnavailableException =>
        'CapsuleStatusUnavailableException',
      _ivmk5dq6.CapsuleRuntimeStatus => 'CapsuleRuntimeStatus',
      _iewvz7zd.DeployAttemptSummary => 'DeployAttemptSummary',
      _ilp6qxt4.BillingAccountBusyException => 'BillingAccountBusyException',
      _iftewfwx.BillingInfoIncompleteException =>
        'BillingInfoIncompleteException',
      _iv8o207k.DartSdkUnsupportedConstraintException =>
        'DartSdkUnsupportedConstraintException',
      _inn0ooo2.DuplicateEntryException => 'DuplicateEntryException',
      _i8kl75v5.InvalidValueException => 'InvalidValueException',
      _ijqib2z2.NoCustomerBillingTypeException =>
        'NoCustomerBillingTypeException',
      _i8k8a030.NoSubscriptionException => 'NoSubscriptionException',
      _iffy9d8d.NotFoundException => 'NotFoundException',
      _iawp7ytp.PlanChangeDeniedException => 'PlanChangeDeniedException',
      _iwnitgrm.PlanChangeDeniedReason => 'PlanChangeDeniedReason',
      _ijkhxmuq.ProcurementCancellationException =>
        'ProcurementCancellationException',
      _iw0gwwvc.ProcurementDeniedException => 'ProcurementDeniedException',
      _iibx2ckv.ProcurementDeniedReason => 'ProcurementDeniedReason',
      _iz0vc58a.ProjectSuspendedException => 'ProjectSuspendedException',
      _i8itwzl1.UnauthenticatedException => 'UnauthenticatedException',
      _is3nd795.UnauthorizedException => 'UnauthorizedException',
      _i0pso5ji.UsageSpendCapDeniedReason => 'UsageSpendCapDeniedReason',
      _is21hzeq.HttpResponseClass => 'HttpResponseClass',
      _i3qziuyp.ServerpodRegion => 'ServerpodRegion',
      _i1i04ivn.PubsubEntry => 'PubsubEntry',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'ground_control.',
        '',
      );
    }

    switch (data) {
      case _icfmd76l.AppBuildFailureReason():
        return 'AppBuildFailureReason';
      case _inzpzayi.AppBuildStage():
        return 'AppBuildStage';
      case _i8s6tf8y.AppBuildStatus():
        return 'AppBuildStatus';
      case _iy5t3gwf.AppBuildStepStatus():
        return 'AppBuildStepStatus';
      case _ij8v08n4.AppPlatform():
        return 'AppPlatform';
      case _icxgs6ao.UpcomingAppPlatform():
        return 'UpcomingAppPlatform';
      case _i4m2a6uw.BillingCustomerType():
        return 'BillingCustomerType';
      case _i7vhubyw.BillingInfo():
        return 'BillingInfo';
      case _i0j2fm74.BillingMappingType():
        return 'BillingMappingType';
      case _izs8n7t0.InvoiceCause():
        return 'InvoiceCause';
      case _iry9161d.OwnerCause():
        return 'OwnerCause';
      case _iode8lcu.SubscriptionCause():
        return 'SubscriptionCause';
      case _ik7ph1qq.VoucherCause():
        return 'VoucherCause';
      case _i7df4v4i.Owner():
        return 'Owner';
      case _ikeafg5a.PaymentMethod():
        return 'PaymentMethod';
      case _i4cauyzh.PaymentMethodCard():
        return 'PaymentMethodCard';
      case _iq0xsybs.PaymentSetupIntent():
        return 'PaymentSetupIntent';
      case _ifggdq24.UsageSpendCap():
        return 'UsageSpendCap';
      case _ikswfkzs.VatValidationStatus():
        return 'VatValidationStatus';
      case _i676zbak.VoucherStatus():
        return 'VoucherStatus';
      case _i2gsen8i.BucketAccessRevocationReason():
        return 'BucketAccessRevocationReason';
      case _i8dv9s28.BucketFile():
        return 'BucketFile';
      case _ixt62bhu.BucketFileListing():
        return 'BucketFileListing';
      case _i8eu07u2.BucketProvider():
        return 'BucketProvider';
      case _ikzjts3s.BucketResource():
        return 'BucketResource';
      case _it8lkrr1.BucketServiceAccount():
        return 'BucketServiceAccount';
      case _i3vivpe2.BucketServiceAccountStatus():
        return 'BucketServiceAccountStatus';
      case _isqha6b2.BucketStatus():
        return 'BucketStatus';
      case _in5j38rp.BucketVisibility():
        return 'BucketVisibility';
      case _ixm27pxa.NoPriorDeploymentException():
        return 'NoPriorDeploymentException';
      case _ibqxrsez.Capsule():
        return 'Capsule';
      case _ilh5zv14.CapsuleResource():
        return 'CapsuleResource';
      case _i2jsgnwd.ComputeInfo():
        return 'ComputeInfo';
      case _isncq5hp.ComputeSizeOption():
        return 'ComputeSizeOption';
      case _itt1bys3.PendingConfigChanges():
        return 'PendingConfigChanges';
      case _iheq245y.CustomDomainName():
        return 'CustomDomainName';
      case _ib41h1pi.DnsRecordType():
        return 'DnsRecordType';
      case _ire28wq9.DomainNameStatus():
        return 'DomainNameStatus';
      case _i8py5gak.DomainNameTarget():
        return 'DomainNameTarget';
      case _io3hi6yc.DatabaseSnapshotLimitException():
        return 'DatabaseSnapshotLimitException';
      case _ifv8l1c3.BackupFrequency():
        return 'BackupFrequency';
      case _iy6lcw8y.BackupSchedule():
        return 'BackupSchedule';
      case _ipqxgh3i.DatabaseConnection():
        return 'DatabaseConnection';
      case _islskkwv.DatabaseInfo():
        return 'DatabaseInfo';
      case _iptvro4o.DatabaseProvider():
        return 'DatabaseProvider';
      case _inz8j88p.DatabaseQuota():
        return 'DatabaseQuota';
      case _i49mcfnh.DatabaseResource():
        return 'DatabaseResource';
      case _i6xy85up.DatabaseScaling():
        return 'DatabaseScaling';
      case _ifxd5ia6.DatabaseSizeOption():
        return 'DatabaseSizeOption';
      case _i1q8jyc7.DatabaseSnapshot():
        return 'DatabaseSnapshot';
      case _iiqkhpys.DatabaseUser():
        return 'DatabaseUser';
      case _i7s8kwes.EnvironmentVariable():
        return 'EnvironmentVariable';
      case _iluqokqv.InternalEventMetadata():
        return 'InternalEventMetadata';
      case _iwt7hqgw.LogRecord():
        return 'LogRecord';
      case _izgm68si.CapsuleNetworkSeries():
        return 'CapsuleNetworkSeries';
      case _ifq3txzx.DatabaseMetrics():
        return 'DatabaseMetrics';
      case _ihqubfzc.DatabaseMetricsStatus():
        return 'DatabaseMetricsStatus';
      case _ixjvnalq.MetricSample():
        return 'MetricSample';
      case _igwmelc6.MetricsRange():
        return 'MetricsRange';
      case _ia30stxm.PodResourceSeries():
        return 'PodResourceSeries';
      case _i9u2had9.ResponseClassSeries():
        return 'ResponseClassSeries';
      case _i6f96f3s.ComputeCatalogInfo():
        return 'ComputeCatalogInfo';
      case _ixsx3y2g.ComputeProductInfo():
        return 'ComputeProductInfo';
      case _ijiweskq.ComputeScalingInfo():
        return 'ComputeScalingInfo';
      case _ik99pp4r.ConcurrentSubscriptionUpdateException():
        return 'ConcurrentSubscriptionUpdateException';
      case _i1kxda18.DatabaseCatalogInfo():
        return 'DatabaseCatalogInfo';
      case _ie5edybc.DatabaseProductInfo():
        return 'DatabaseProductInfo';
      case _i7kd6f8h.DatabaseScalingInfo():
        return 'DatabaseScalingInfo';
      case _ioxhthdl.PlanInfo():
        return 'PlanInfo';
      case _iagjhgs9.PlanType():
        return 'PlanType';
      case _ica2axta.ProductBillingStatus():
        return 'ProductBillingStatus';
      case _is6epy3v.ProductType():
        return 'ProductType';
      case _iwmabm4s.ProjectProductInfo():
        return 'ProjectProductInfo';
      case _iera5yzg.SubscriptionInfo():
        return 'SubscriptionInfo';
      case _immj5l46.Project():
        return 'Project';
      case _ic44wz71.ProjectCreationSource():
        return 'ProjectCreationSource';
      case _iw7cdie6.ProjectLifecycleCause():
        return 'ProjectLifecycleCause';
      case _isxdwq0u.ProjectLifecycleStatus():
        return 'ProjectLifecycleStatus';
      case _ii3ojtfm.ProjectListFilter():
        return 'ProjectListFilter';
      case _i58d5zzr.ProjectRole():
        return 'ProjectRole';
      case _iyeoiytn.ProjectSuspensionReason():
        return 'ProjectSuspensionReason';
      case _iw41fb37.Role():
        return 'Role';
      case _icd2sct1.UserRoleMembership():
        return 'UserRoleMembership';
      case _ikwy8e1b.BuildSecretType():
        return 'BuildSecretType';
      case _i3g0ekuz.SecretResource():
        return 'SecretResource';
      case _immhj4v3.SecretType():
        return 'SecretType';
      case _i7kzg109.StoredSecretVersion():
        return 'StoredSecretVersion';
      case _im62j85v.CapsuleDeploymentStatus():
        return 'CapsuleDeploymentStatus';
      case _i3wrl47t.CapsuleRevision():
        return 'CapsuleRevision';
      case _in4d44nu.CapsuleState():
        return 'CapsuleState';
      case _icnre768.CapsuleStatus():
        return 'CapsuleStatus';
      case _iov43xof.DeployAttempt():
        return 'DeployAttempt';
      case _iya32tlj.DeployAttemptKind():
        return 'DeployAttemptKind';
      case _iwfg38ma.DeployAttemptStage():
        return 'DeployAttemptStage';
      case _i7neienr.DeployProgressStatus():
        return 'DeployProgressStatus';
      case _imfv08in.DeployStageType():
        return 'DeployStageType';
      case _i5bwr1bn.DeployCause():
        return 'DeployCause';
      case _ipat6207.AppStoreConnectCredential():
        return 'AppStoreConnectCredential';
      case _i1a97vwb.AppStoreConnectCredentialInfo():
        return 'AppStoreConnectCredentialInfo';
      case _ipat6207.GooglePlayCredential():
        return 'GooglePlayCredential';
      case _i1a97vwb.GooglePlayCredentialInfo():
        return 'GooglePlayCredentialInfo';
      case _inynab3f.StoreConnection():
        return 'StoreConnection';
      case _i8gm9lx9.StoreType():
        return 'StoreType';
      case _if5r4f3f.AcceptedTerms():
        return 'AcceptedTerms';
      case _iw0d3v4e.AuthReferrer():
        return 'AuthReferrer';
      case _i10ygl5a.AuthSource():
        return 'AuthSource';
      case _id23u3ft.AccountCause():
        return 'AccountCause';
      case _i5oxzvt4.AuthCause():
        return 'AuthCause';
      case _izu6vt31.AuthRevocationScope():
        return 'AuthRevocationScope';
      case _ixgtavg7.AuthSessionType():
        return 'AuthSessionType';
      case _ipgl7nku.Terms():
        return 'Terms';
      case _iz26r0wp.User():
        return 'User';
      case _iu2mqg52.UserAccountStatus():
        return 'UserAccountStatus';
      case _iptirt7i.UserLabel():
        return 'UserLabel';
      case _im281b2u.UserLabelMapping():
        return 'UserLabelMapping';
      case _io29g54w.AdminProjectInfo():
        return 'AdminProjectInfo';
      case _ijuf7cd8.AdminUserOwnerStatus():
        return 'AdminUserOwnerStatus';
      case _inhawksa.AdminUserProjectMembership():
        return 'AdminUserProjectMembership';
      case _iebexyj8.AdminUserStatus():
        return 'AdminUserStatus';
      case _iwizwi49.AdminVoucher():
        return 'AdminVoucher';
      case _iu1ze8tv.PaymentsInvoiceStatus():
        return 'PaymentsInvoiceStatus';
      case _iw02lteh.PaymentsStatus():
        return 'PaymentsStatus';
      case _iv09xi1m.AndroidSigningAlreadySetException():
        return 'AndroidSigningAlreadySetException';
      case _ikq3sgbj.AppBuildAllowanceExceededException():
        return 'AppBuildAllowanceExceededException';
      case _izin2q4a.AppPlatformNotSetUpException():
        return 'AppPlatformNotSetUpException';
      case _ijed0rq9.AppPublishingDisabledException():
        return 'AppPublishingDisabledException';
      case _i0oah05k.AndroidPublishingSetup():
        return 'AndroidPublishingSetup';
      case _iife4rxz.AndroidSigning():
        return 'AndroidSigning';
      case _i652pele.AppBuildArtifact():
        return 'AppBuildArtifact';
      case _i1ny4oxc.AppBuildArtifactKind():
        return 'AppBuildArtifactKind';
      case _iyqovlj1.AppBuildDetail():
        return 'AppBuildDetail';
      case _i8bymbss.AppBuildRef():
        return 'AppBuildRef';
      case _izrhxmsy.AppBuildStepInfo():
        return 'AppBuildStepInfo';
      case _ihsn401r.AppBuildStepLog():
        return 'AppBuildStepLog';
      case _iyi5usgc.AppBuildSummary():
        return 'AppBuildSummary';
      case _i404f45k.AppBuildUsage():
        return 'AppBuildUsage';
      case _ig1623xk.AppBuildsUpload():
        return 'AppBuildsUpload';
      case _iont5uuo.AppIdentifierChange():
        return 'AppIdentifierChange';
      case _i2sj9x5l.AppPublishingSetup():
        return 'AppPublishingSetup';
      case _iyc8rxjv.AppStoreAccess():
        return 'AppStoreAccess';
      case _ijctux07.GeneratedAndroidKeystore():
        return 'GeneratedAndroidKeystore';
      case _ikj2epgu.GooglePlayAccess():
        return 'GooglePlayAccess';
      case _i10kzmhu.IosBundleIdRegistration():
        return 'IosBundleIdRegistration';
      case _inh3r59f.IosBundleIdRegistrationStatus():
        return 'IosBundleIdRegistrationStatus';
      case _ixfxvxdd.IosPublishingSetup():
        return 'IosPublishingSetup';
      case _ix6c9g8d.IosSigning():
        return 'IosSigning';
      case _ihqdfodo.EmailMethodBlockedException():
        return 'EmailMethodBlockedException';
      case _ilk02hh2.UserAccountRegistrationDeniedException():
        return 'UserAccountRegistrationDeniedException';
      case _i8z78m78.AcceptedTermsDTO():
        return 'AcceptedTermsDTO';
      case _ic6o6jk9.AuthTokenInfo():
        return 'AuthTokenInfo';
      case _il367b51.RequiredTerms():
        return 'RequiredTerms';
      case _i8767p8s.UsageSpendCapDeniedException():
        return 'UsageSpendCapDeniedException';
      case _ibykmik2.VoucherRedemptionDeniedException():
        return 'VoucherRedemptionDeniedException';
      case _ixkkqqw3.VoucherRedemptionDeniedReason():
        return 'VoucherRedemptionDeniedReason';
      case _icy9c8g7.RedeemedVoucher():
        return 'RedeemedVoucher';
      case _igte1e9r.BucketAccessRevokedException():
        return 'BucketAccessRevokedException';
      case _izuy2njw.BucketRateLimitExceededException():
        return 'BucketRateLimitExceededException';
      case _ih9vxrpp.BucketStorageIdentityUnavailableException():
        return 'BucketStorageIdentityUnavailableException';
      case _in5svsiw.DNSVerificationFailedException():
        return 'DNSVerificationFailedException';
      case _iw8cnhxy.CustomDomainNameList():
        return 'CustomDomainNameList';
      case _ivf1sqm0.CustomDomainNameWithDefaultDomains():
        return 'CustomDomainNameWithDefaultDomains';
      case _ihvk6o6z.UploadTooLargeException():
        return 'UploadTooLargeException';
      case _irxldgjy.InsightsConnectionDetail():
        return 'InsightsConnectionDetail';
      case _ixr2s32y.DartSdkVersion():
        return 'DartSdkVersion';
      case _iv0kay60.DartSdkVersionPolicy():
        return 'DartSdkVersionPolicy';
      case _ib7pq1fg.ProjectConfig():
        return 'ProjectConfig';
      case _i0cd290p.ProjectInfo():
        return 'ProjectInfo';
      case _iaa2toio.Timestamp():
        return 'Timestamp';
      case _id87teh5.ProjectProfileUpdate():
        return 'ProjectProfileUpdate';
      case _iglg9o3u.CapsuleStatusUnavailableException():
        return 'CapsuleStatusUnavailableException';
      case _ivmk5dq6.CapsuleRuntimeStatus():
        return 'CapsuleRuntimeStatus';
      case _iewvz7zd.DeployAttemptSummary():
        return 'DeployAttemptSummary';
      case _ilp6qxt4.BillingAccountBusyException():
        return 'BillingAccountBusyException';
      case _iftewfwx.BillingInfoIncompleteException():
        return 'BillingInfoIncompleteException';
      case _iv8o207k.DartSdkUnsupportedConstraintException():
        return 'DartSdkUnsupportedConstraintException';
      case _inn0ooo2.DuplicateEntryException():
        return 'DuplicateEntryException';
      case _i8kl75v5.InvalidValueException():
        return 'InvalidValueException';
      case _ijqib2z2.NoCustomerBillingTypeException():
        return 'NoCustomerBillingTypeException';
      case _i8k8a030.NoSubscriptionException():
        return 'NoSubscriptionException';
      case _iffy9d8d.NotFoundException():
        return 'NotFoundException';
      case _iawp7ytp.PlanChangeDeniedException():
        return 'PlanChangeDeniedException';
      case _iwnitgrm.PlanChangeDeniedReason():
        return 'PlanChangeDeniedReason';
      case _ijkhxmuq.ProcurementCancellationException():
        return 'ProcurementCancellationException';
      case _iw0gwwvc.ProcurementDeniedException():
        return 'ProcurementDeniedException';
      case _iibx2ckv.ProcurementDeniedReason():
        return 'ProcurementDeniedReason';
      case _iz0vc58a.ProjectSuspendedException():
        return 'ProjectSuspendedException';
      case _i8itwzl1.UnauthenticatedException():
        return 'UnauthenticatedException';
      case _is3nd795.UnauthorizedException():
        return 'UnauthorizedException';
      case _i0pso5ji.UsageSpendCapDeniedReason():
        return 'UsageSpendCapDeniedReason';
      case _is21hzeq.HttpResponseClass():
        return 'HttpResponseClass';
      case _i3qziuyp.ServerpodRegion():
        return 'ServerpodRegion';
      case _i1i04ivn.PubsubEntry():
        return 'PubsubEntry';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AppBuildFailureReason') {
      return deserialize<_icfmd76l.AppBuildFailureReason>(data['data']);
    }
    if (dataClassName == 'AppBuildStage') {
      return deserialize<_inzpzayi.AppBuildStage>(data['data']);
    }
    if (dataClassName == 'AppBuildStatus') {
      return deserialize<_i8s6tf8y.AppBuildStatus>(data['data']);
    }
    if (dataClassName == 'AppBuildStepStatus') {
      return deserialize<_iy5t3gwf.AppBuildStepStatus>(data['data']);
    }
    if (dataClassName == 'AppPlatform') {
      return deserialize<_ij8v08n4.AppPlatform>(data['data']);
    }
    if (dataClassName == 'UpcomingAppPlatform') {
      return deserialize<_icxgs6ao.UpcomingAppPlatform>(data['data']);
    }
    if (dataClassName == 'BillingCustomerType') {
      return deserialize<_i4m2a6uw.BillingCustomerType>(data['data']);
    }
    if (dataClassName == 'BillingInfo') {
      return deserialize<_i7vhubyw.BillingInfo>(data['data']);
    }
    if (dataClassName == 'BillingMappingType') {
      return deserialize<_i0j2fm74.BillingMappingType>(data['data']);
    }
    if (dataClassName == 'InvoiceCause') {
      return deserialize<_izs8n7t0.InvoiceCause>(data['data']);
    }
    if (dataClassName == 'OwnerCause') {
      return deserialize<_iry9161d.OwnerCause>(data['data']);
    }
    if (dataClassName == 'SubscriptionCause') {
      return deserialize<_iode8lcu.SubscriptionCause>(data['data']);
    }
    if (dataClassName == 'VoucherCause') {
      return deserialize<_ik7ph1qq.VoucherCause>(data['data']);
    }
    if (dataClassName == 'Owner') {
      return deserialize<_i7df4v4i.Owner>(data['data']);
    }
    if (dataClassName == 'PaymentMethod') {
      return deserialize<_ikeafg5a.PaymentMethod>(data['data']);
    }
    if (dataClassName == 'PaymentMethodCard') {
      return deserialize<_i4cauyzh.PaymentMethodCard>(data['data']);
    }
    if (dataClassName == 'PaymentSetupIntent') {
      return deserialize<_iq0xsybs.PaymentSetupIntent>(data['data']);
    }
    if (dataClassName == 'UsageSpendCap') {
      return deserialize<_ifggdq24.UsageSpendCap>(data['data']);
    }
    if (dataClassName == 'VatValidationStatus') {
      return deserialize<_ikswfkzs.VatValidationStatus>(data['data']);
    }
    if (dataClassName == 'VoucherStatus') {
      return deserialize<_i676zbak.VoucherStatus>(data['data']);
    }
    if (dataClassName == 'BucketAccessRevocationReason') {
      return deserialize<_i2gsen8i.BucketAccessRevocationReason>(data['data']);
    }
    if (dataClassName == 'BucketFile') {
      return deserialize<_i8dv9s28.BucketFile>(data['data']);
    }
    if (dataClassName == 'BucketFileListing') {
      return deserialize<_ixt62bhu.BucketFileListing>(data['data']);
    }
    if (dataClassName == 'BucketProvider') {
      return deserialize<_i8eu07u2.BucketProvider>(data['data']);
    }
    if (dataClassName == 'BucketResource') {
      return deserialize<_ikzjts3s.BucketResource>(data['data']);
    }
    if (dataClassName == 'BucketServiceAccount') {
      return deserialize<_it8lkrr1.BucketServiceAccount>(data['data']);
    }
    if (dataClassName == 'BucketServiceAccountStatus') {
      return deserialize<_i3vivpe2.BucketServiceAccountStatus>(data['data']);
    }
    if (dataClassName == 'BucketStatus') {
      return deserialize<_isqha6b2.BucketStatus>(data['data']);
    }
    if (dataClassName == 'BucketVisibility') {
      return deserialize<_in5j38rp.BucketVisibility>(data['data']);
    }
    if (dataClassName == 'NoPriorDeploymentException') {
      return deserialize<_ixm27pxa.NoPriorDeploymentException>(data['data']);
    }
    if (dataClassName == 'Capsule') {
      return deserialize<_ibqxrsez.Capsule>(data['data']);
    }
    if (dataClassName == 'CapsuleResource') {
      return deserialize<_ilh5zv14.CapsuleResource>(data['data']);
    }
    if (dataClassName == 'ComputeInfo') {
      return deserialize<_i2jsgnwd.ComputeInfo>(data['data']);
    }
    if (dataClassName == 'ComputeSizeOption') {
      return deserialize<_isncq5hp.ComputeSizeOption>(data['data']);
    }
    if (dataClassName == 'PendingConfigChanges') {
      return deserialize<_itt1bys3.PendingConfigChanges>(data['data']);
    }
    if (dataClassName == 'CustomDomainName') {
      return deserialize<_iheq245y.CustomDomainName>(data['data']);
    }
    if (dataClassName == 'DnsRecordType') {
      return deserialize<_ib41h1pi.DnsRecordType>(data['data']);
    }
    if (dataClassName == 'DomainNameStatus') {
      return deserialize<_ire28wq9.DomainNameStatus>(data['data']);
    }
    if (dataClassName == 'DomainNameTarget') {
      return deserialize<_i8py5gak.DomainNameTarget>(data['data']);
    }
    if (dataClassName == 'DatabaseSnapshotLimitException') {
      return deserialize<_io3hi6yc.DatabaseSnapshotLimitException>(
        data['data'],
      );
    }
    if (dataClassName == 'BackupFrequency') {
      return deserialize<_ifv8l1c3.BackupFrequency>(data['data']);
    }
    if (dataClassName == 'BackupSchedule') {
      return deserialize<_iy6lcw8y.BackupSchedule>(data['data']);
    }
    if (dataClassName == 'DatabaseConnection') {
      return deserialize<_ipqxgh3i.DatabaseConnection>(data['data']);
    }
    if (dataClassName == 'DatabaseInfo') {
      return deserialize<_islskkwv.DatabaseInfo>(data['data']);
    }
    if (dataClassName == 'DatabaseProvider') {
      return deserialize<_iptvro4o.DatabaseProvider>(data['data']);
    }
    if (dataClassName == 'DatabaseQuota') {
      return deserialize<_inz8j88p.DatabaseQuota>(data['data']);
    }
    if (dataClassName == 'DatabaseResource') {
      return deserialize<_i49mcfnh.DatabaseResource>(data['data']);
    }
    if (dataClassName == 'DatabaseScaling') {
      return deserialize<_i6xy85up.DatabaseScaling>(data['data']);
    }
    if (dataClassName == 'DatabaseSizeOption') {
      return deserialize<_ifxd5ia6.DatabaseSizeOption>(data['data']);
    }
    if (dataClassName == 'DatabaseSnapshot') {
      return deserialize<_i1q8jyc7.DatabaseSnapshot>(data['data']);
    }
    if (dataClassName == 'DatabaseUser') {
      return deserialize<_iiqkhpys.DatabaseUser>(data['data']);
    }
    if (dataClassName == 'EnvironmentVariable') {
      return deserialize<_i7s8kwes.EnvironmentVariable>(data['data']);
    }
    if (dataClassName == 'InternalEventMetadata') {
      return deserialize<_iluqokqv.InternalEventMetadata>(data['data']);
    }
    if (dataClassName == 'LogRecord') {
      return deserialize<_iwt7hqgw.LogRecord>(data['data']);
    }
    if (dataClassName == 'CapsuleNetworkSeries') {
      return deserialize<_izgm68si.CapsuleNetworkSeries>(data['data']);
    }
    if (dataClassName == 'DatabaseMetrics') {
      return deserialize<_ifq3txzx.DatabaseMetrics>(data['data']);
    }
    if (dataClassName == 'DatabaseMetricsStatus') {
      return deserialize<_ihqubfzc.DatabaseMetricsStatus>(data['data']);
    }
    if (dataClassName == 'MetricSample') {
      return deserialize<_ixjvnalq.MetricSample>(data['data']);
    }
    if (dataClassName == 'MetricsRange') {
      return deserialize<_igwmelc6.MetricsRange>(data['data']);
    }
    if (dataClassName == 'PodResourceSeries') {
      return deserialize<_ia30stxm.PodResourceSeries>(data['data']);
    }
    if (dataClassName == 'ResponseClassSeries') {
      return deserialize<_i9u2had9.ResponseClassSeries>(data['data']);
    }
    if (dataClassName == 'ComputeCatalogInfo') {
      return deserialize<_i6f96f3s.ComputeCatalogInfo>(data['data']);
    }
    if (dataClassName == 'ComputeProductInfo') {
      return deserialize<_ixsx3y2g.ComputeProductInfo>(data['data']);
    }
    if (dataClassName == 'ComputeScalingInfo') {
      return deserialize<_ijiweskq.ComputeScalingInfo>(data['data']);
    }
    if (dataClassName == 'ConcurrentSubscriptionUpdateException') {
      return deserialize<_ik99pp4r.ConcurrentSubscriptionUpdateException>(
        data['data'],
      );
    }
    if (dataClassName == 'DatabaseCatalogInfo') {
      return deserialize<_i1kxda18.DatabaseCatalogInfo>(data['data']);
    }
    if (dataClassName == 'DatabaseProductInfo') {
      return deserialize<_ie5edybc.DatabaseProductInfo>(data['data']);
    }
    if (dataClassName == 'DatabaseScalingInfo') {
      return deserialize<_i7kd6f8h.DatabaseScalingInfo>(data['data']);
    }
    if (dataClassName == 'PlanInfo') {
      return deserialize<_ioxhthdl.PlanInfo>(data['data']);
    }
    if (dataClassName == 'PlanType') {
      return deserialize<_iagjhgs9.PlanType>(data['data']);
    }
    if (dataClassName == 'ProductBillingStatus') {
      return deserialize<_ica2axta.ProductBillingStatus>(data['data']);
    }
    if (dataClassName == 'ProductType') {
      return deserialize<_is6epy3v.ProductType>(data['data']);
    }
    if (dataClassName == 'ProjectProductInfo') {
      return deserialize<_iwmabm4s.ProjectProductInfo>(data['data']);
    }
    if (dataClassName == 'SubscriptionInfo') {
      return deserialize<_iera5yzg.SubscriptionInfo>(data['data']);
    }
    if (dataClassName == 'Project') {
      return deserialize<_immj5l46.Project>(data['data']);
    }
    if (dataClassName == 'ProjectCreationSource') {
      return deserialize<_ic44wz71.ProjectCreationSource>(data['data']);
    }
    if (dataClassName == 'ProjectLifecycleCause') {
      return deserialize<_iw7cdie6.ProjectLifecycleCause>(data['data']);
    }
    if (dataClassName == 'ProjectLifecycleStatus') {
      return deserialize<_isxdwq0u.ProjectLifecycleStatus>(data['data']);
    }
    if (dataClassName == 'ProjectListFilter') {
      return deserialize<_ii3ojtfm.ProjectListFilter>(data['data']);
    }
    if (dataClassName == 'ProjectRole') {
      return deserialize<_i58d5zzr.ProjectRole>(data['data']);
    }
    if (dataClassName == 'ProjectSuspensionReason') {
      return deserialize<_iyeoiytn.ProjectSuspensionReason>(data['data']);
    }
    if (dataClassName == 'Role') {
      return deserialize<_iw41fb37.Role>(data['data']);
    }
    if (dataClassName == 'UserRoleMembership') {
      return deserialize<_icd2sct1.UserRoleMembership>(data['data']);
    }
    if (dataClassName == 'BuildSecretType') {
      return deserialize<_ikwy8e1b.BuildSecretType>(data['data']);
    }
    if (dataClassName == 'SecretResource') {
      return deserialize<_i3g0ekuz.SecretResource>(data['data']);
    }
    if (dataClassName == 'SecretType') {
      return deserialize<_immhj4v3.SecretType>(data['data']);
    }
    if (dataClassName == 'StoredSecretVersion') {
      return deserialize<_i7kzg109.StoredSecretVersion>(data['data']);
    }
    if (dataClassName == 'CapsuleDeploymentStatus') {
      return deserialize<_im62j85v.CapsuleDeploymentStatus>(data['data']);
    }
    if (dataClassName == 'CapsuleRevision') {
      return deserialize<_i3wrl47t.CapsuleRevision>(data['data']);
    }
    if (dataClassName == 'CapsuleState') {
      return deserialize<_in4d44nu.CapsuleState>(data['data']);
    }
    if (dataClassName == 'CapsuleStatus') {
      return deserialize<_icnre768.CapsuleStatus>(data['data']);
    }
    if (dataClassName == 'DeployAttempt') {
      return deserialize<_iov43xof.DeployAttempt>(data['data']);
    }
    if (dataClassName == 'DeployAttemptKind') {
      return deserialize<_iya32tlj.DeployAttemptKind>(data['data']);
    }
    if (dataClassName == 'DeployAttemptStage') {
      return deserialize<_iwfg38ma.DeployAttemptStage>(data['data']);
    }
    if (dataClassName == 'DeployProgressStatus') {
      return deserialize<_i7neienr.DeployProgressStatus>(data['data']);
    }
    if (dataClassName == 'DeployStageType') {
      return deserialize<_imfv08in.DeployStageType>(data['data']);
    }
    if (dataClassName == 'DeployCause') {
      return deserialize<_i5bwr1bn.DeployCause>(data['data']);
    }
    if (dataClassName == 'AppStoreConnectCredential') {
      return deserialize<_ipat6207.AppStoreConnectCredential>(data['data']);
    }
    if (dataClassName == 'AppStoreConnectCredentialInfo') {
      return deserialize<_i1a97vwb.AppStoreConnectCredentialInfo>(data['data']);
    }
    if (dataClassName == 'GooglePlayCredential') {
      return deserialize<_ipat6207.GooglePlayCredential>(data['data']);
    }
    if (dataClassName == 'GooglePlayCredentialInfo') {
      return deserialize<_i1a97vwb.GooglePlayCredentialInfo>(data['data']);
    }
    if (dataClassName == 'StoreConnection') {
      return deserialize<_inynab3f.StoreConnection>(data['data']);
    }
    if (dataClassName == 'StoreType') {
      return deserialize<_i8gm9lx9.StoreType>(data['data']);
    }
    if (dataClassName == 'AcceptedTerms') {
      return deserialize<_if5r4f3f.AcceptedTerms>(data['data']);
    }
    if (dataClassName == 'AuthReferrer') {
      return deserialize<_iw0d3v4e.AuthReferrer>(data['data']);
    }
    if (dataClassName == 'AuthSource') {
      return deserialize<_i10ygl5a.AuthSource>(data['data']);
    }
    if (dataClassName == 'AccountCause') {
      return deserialize<_id23u3ft.AccountCause>(data['data']);
    }
    if (dataClassName == 'AuthCause') {
      return deserialize<_i5oxzvt4.AuthCause>(data['data']);
    }
    if (dataClassName == 'AuthRevocationScope') {
      return deserialize<_izu6vt31.AuthRevocationScope>(data['data']);
    }
    if (dataClassName == 'AuthSessionType') {
      return deserialize<_ixgtavg7.AuthSessionType>(data['data']);
    }
    if (dataClassName == 'Terms') {
      return deserialize<_ipgl7nku.Terms>(data['data']);
    }
    if (dataClassName == 'User') {
      return deserialize<_iz26r0wp.User>(data['data']);
    }
    if (dataClassName == 'UserAccountStatus') {
      return deserialize<_iu2mqg52.UserAccountStatus>(data['data']);
    }
    if (dataClassName == 'UserLabel') {
      return deserialize<_iptirt7i.UserLabel>(data['data']);
    }
    if (dataClassName == 'UserLabelMapping') {
      return deserialize<_im281b2u.UserLabelMapping>(data['data']);
    }
    if (dataClassName == 'AdminProjectInfo') {
      return deserialize<_io29g54w.AdminProjectInfo>(data['data']);
    }
    if (dataClassName == 'AdminUserOwnerStatus') {
      return deserialize<_ijuf7cd8.AdminUserOwnerStatus>(data['data']);
    }
    if (dataClassName == 'AdminUserProjectMembership') {
      return deserialize<_inhawksa.AdminUserProjectMembership>(data['data']);
    }
    if (dataClassName == 'AdminUserStatus') {
      return deserialize<_iebexyj8.AdminUserStatus>(data['data']);
    }
    if (dataClassName == 'AdminVoucher') {
      return deserialize<_iwizwi49.AdminVoucher>(data['data']);
    }
    if (dataClassName == 'PaymentsInvoiceStatus') {
      return deserialize<_iu1ze8tv.PaymentsInvoiceStatus>(data['data']);
    }
    if (dataClassName == 'PaymentsStatus') {
      return deserialize<_iw02lteh.PaymentsStatus>(data['data']);
    }
    if (dataClassName == 'AndroidSigningAlreadySetException') {
      return deserialize<_iv09xi1m.AndroidSigningAlreadySetException>(
        data['data'],
      );
    }
    if (dataClassName == 'AppBuildAllowanceExceededException') {
      return deserialize<_ikq3sgbj.AppBuildAllowanceExceededException>(
        data['data'],
      );
    }
    if (dataClassName == 'AppPlatformNotSetUpException') {
      return deserialize<_izin2q4a.AppPlatformNotSetUpException>(data['data']);
    }
    if (dataClassName == 'AppPublishingDisabledException') {
      return deserialize<_ijed0rq9.AppPublishingDisabledException>(
        data['data'],
      );
    }
    if (dataClassName == 'AndroidPublishingSetup') {
      return deserialize<_i0oah05k.AndroidPublishingSetup>(data['data']);
    }
    if (dataClassName == 'AndroidSigning') {
      return deserialize<_iife4rxz.AndroidSigning>(data['data']);
    }
    if (dataClassName == 'AppBuildArtifact') {
      return deserialize<_i652pele.AppBuildArtifact>(data['data']);
    }
    if (dataClassName == 'AppBuildArtifactKind') {
      return deserialize<_i1ny4oxc.AppBuildArtifactKind>(data['data']);
    }
    if (dataClassName == 'AppBuildDetail') {
      return deserialize<_iyqovlj1.AppBuildDetail>(data['data']);
    }
    if (dataClassName == 'AppBuildRef') {
      return deserialize<_i8bymbss.AppBuildRef>(data['data']);
    }
    if (dataClassName == 'AppBuildStepInfo') {
      return deserialize<_izrhxmsy.AppBuildStepInfo>(data['data']);
    }
    if (dataClassName == 'AppBuildStepLog') {
      return deserialize<_ihsn401r.AppBuildStepLog>(data['data']);
    }
    if (dataClassName == 'AppBuildSummary') {
      return deserialize<_iyi5usgc.AppBuildSummary>(data['data']);
    }
    if (dataClassName == 'AppBuildUsage') {
      return deserialize<_i404f45k.AppBuildUsage>(data['data']);
    }
    if (dataClassName == 'AppBuildsUpload') {
      return deserialize<_ig1623xk.AppBuildsUpload>(data['data']);
    }
    if (dataClassName == 'AppIdentifierChange') {
      return deserialize<_iont5uuo.AppIdentifierChange>(data['data']);
    }
    if (dataClassName == 'AppPublishingSetup') {
      return deserialize<_i2sj9x5l.AppPublishingSetup>(data['data']);
    }
    if (dataClassName == 'AppStoreAccess') {
      return deserialize<_iyc8rxjv.AppStoreAccess>(data['data']);
    }
    if (dataClassName == 'GeneratedAndroidKeystore') {
      return deserialize<_ijctux07.GeneratedAndroidKeystore>(data['data']);
    }
    if (dataClassName == 'GooglePlayAccess') {
      return deserialize<_ikj2epgu.GooglePlayAccess>(data['data']);
    }
    if (dataClassName == 'IosBundleIdRegistration') {
      return deserialize<_i10kzmhu.IosBundleIdRegistration>(data['data']);
    }
    if (dataClassName == 'IosBundleIdRegistrationStatus') {
      return deserialize<_inh3r59f.IosBundleIdRegistrationStatus>(data['data']);
    }
    if (dataClassName == 'IosPublishingSetup') {
      return deserialize<_ixfxvxdd.IosPublishingSetup>(data['data']);
    }
    if (dataClassName == 'IosSigning') {
      return deserialize<_ix6c9g8d.IosSigning>(data['data']);
    }
    if (dataClassName == 'EmailMethodBlockedException') {
      return deserialize<_ihqdfodo.EmailMethodBlockedException>(data['data']);
    }
    if (dataClassName == 'UserAccountRegistrationDeniedException') {
      return deserialize<_ilk02hh2.UserAccountRegistrationDeniedException>(
        data['data'],
      );
    }
    if (dataClassName == 'AcceptedTermsDTO') {
      return deserialize<_i8z78m78.AcceptedTermsDTO>(data['data']);
    }
    if (dataClassName == 'AuthTokenInfo') {
      return deserialize<_ic6o6jk9.AuthTokenInfo>(data['data']);
    }
    if (dataClassName == 'RequiredTerms') {
      return deserialize<_il367b51.RequiredTerms>(data['data']);
    }
    if (dataClassName == 'UsageSpendCapDeniedException') {
      return deserialize<_i8767p8s.UsageSpendCapDeniedException>(data['data']);
    }
    if (dataClassName == 'VoucherRedemptionDeniedException') {
      return deserialize<_ibykmik2.VoucherRedemptionDeniedException>(
        data['data'],
      );
    }
    if (dataClassName == 'VoucherRedemptionDeniedReason') {
      return deserialize<_ixkkqqw3.VoucherRedemptionDeniedReason>(data['data']);
    }
    if (dataClassName == 'RedeemedVoucher') {
      return deserialize<_icy9c8g7.RedeemedVoucher>(data['data']);
    }
    if (dataClassName == 'BucketAccessRevokedException') {
      return deserialize<_igte1e9r.BucketAccessRevokedException>(data['data']);
    }
    if (dataClassName == 'BucketRateLimitExceededException') {
      return deserialize<_izuy2njw.BucketRateLimitExceededException>(
        data['data'],
      );
    }
    if (dataClassName == 'BucketStorageIdentityUnavailableException') {
      return deserialize<_ih9vxrpp.BucketStorageIdentityUnavailableException>(
        data['data'],
      );
    }
    if (dataClassName == 'DNSVerificationFailedException') {
      return deserialize<_in5svsiw.DNSVerificationFailedException>(
        data['data'],
      );
    }
    if (dataClassName == 'CustomDomainNameList') {
      return deserialize<_iw8cnhxy.CustomDomainNameList>(data['data']);
    }
    if (dataClassName == 'CustomDomainNameWithDefaultDomains') {
      return deserialize<_ivf1sqm0.CustomDomainNameWithDefaultDomains>(
        data['data'],
      );
    }
    if (dataClassName == 'UploadTooLargeException') {
      return deserialize<_ihvk6o6z.UploadTooLargeException>(data['data']);
    }
    if (dataClassName == 'InsightsConnectionDetail') {
      return deserialize<_irxldgjy.InsightsConnectionDetail>(data['data']);
    }
    if (dataClassName == 'DartSdkVersion') {
      return deserialize<_ixr2s32y.DartSdkVersion>(data['data']);
    }
    if (dataClassName == 'DartSdkVersionPolicy') {
      return deserialize<_iv0kay60.DartSdkVersionPolicy>(data['data']);
    }
    if (dataClassName == 'ProjectConfig') {
      return deserialize<_ib7pq1fg.ProjectConfig>(data['data']);
    }
    if (dataClassName == 'ProjectInfo') {
      return deserialize<_i0cd290p.ProjectInfo>(data['data']);
    }
    if (dataClassName == 'Timestamp') {
      return deserialize<_iaa2toio.Timestamp>(data['data']);
    }
    if (dataClassName == 'ProjectProfileUpdate') {
      return deserialize<_id87teh5.ProjectProfileUpdate>(data['data']);
    }
    if (dataClassName == 'CapsuleStatusUnavailableException') {
      return deserialize<_iglg9o3u.CapsuleStatusUnavailableException>(
        data['data'],
      );
    }
    if (dataClassName == 'CapsuleRuntimeStatus') {
      return deserialize<_ivmk5dq6.CapsuleRuntimeStatus>(data['data']);
    }
    if (dataClassName == 'DeployAttemptSummary') {
      return deserialize<_iewvz7zd.DeployAttemptSummary>(data['data']);
    }
    if (dataClassName == 'BillingAccountBusyException') {
      return deserialize<_ilp6qxt4.BillingAccountBusyException>(data['data']);
    }
    if (dataClassName == 'BillingInfoIncompleteException') {
      return deserialize<_iftewfwx.BillingInfoIncompleteException>(
        data['data'],
      );
    }
    if (dataClassName == 'DartSdkUnsupportedConstraintException') {
      return deserialize<_iv8o207k.DartSdkUnsupportedConstraintException>(
        data['data'],
      );
    }
    if (dataClassName == 'DuplicateEntryException') {
      return deserialize<_inn0ooo2.DuplicateEntryException>(data['data']);
    }
    if (dataClassName == 'InvalidValueException') {
      return deserialize<_i8kl75v5.InvalidValueException>(data['data']);
    }
    if (dataClassName == 'NoCustomerBillingTypeException') {
      return deserialize<_ijqib2z2.NoCustomerBillingTypeException>(
        data['data'],
      );
    }
    if (dataClassName == 'NoSubscriptionException') {
      return deserialize<_i8k8a030.NoSubscriptionException>(data['data']);
    }
    if (dataClassName == 'NotFoundException') {
      return deserialize<_iffy9d8d.NotFoundException>(data['data']);
    }
    if (dataClassName == 'PlanChangeDeniedException') {
      return deserialize<_iawp7ytp.PlanChangeDeniedException>(data['data']);
    }
    if (dataClassName == 'PlanChangeDeniedReason') {
      return deserialize<_iwnitgrm.PlanChangeDeniedReason>(data['data']);
    }
    if (dataClassName == 'ProcurementCancellationException') {
      return deserialize<_ijkhxmuq.ProcurementCancellationException>(
        data['data'],
      );
    }
    if (dataClassName == 'ProcurementDeniedException') {
      return deserialize<_iw0gwwvc.ProcurementDeniedException>(data['data']);
    }
    if (dataClassName == 'ProcurementDeniedReason') {
      return deserialize<_iibx2ckv.ProcurementDeniedReason>(data['data']);
    }
    if (dataClassName == 'ProjectSuspendedException') {
      return deserialize<_iz0vc58a.ProjectSuspendedException>(data['data']);
    }
    if (dataClassName == 'UnauthenticatedException') {
      return deserialize<_i8itwzl1.UnauthenticatedException>(data['data']);
    }
    if (dataClassName == 'UnauthorizedException') {
      return deserialize<_is3nd795.UnauthorizedException>(data['data']);
    }
    if (dataClassName == 'UsageSpendCapDeniedReason') {
      return deserialize<_i0pso5ji.UsageSpendCapDeniedReason>(data['data']);
    }
    if (dataClassName == 'HttpResponseClass') {
      return deserialize<_is21hzeq.HttpResponseClass>(data['data']);
    }
    if (dataClassName == 'ServerpodRegion') {
      return deserialize<_i3qziuyp.ServerpodRegion>(data['data']);
    }
    if (dataClassName == 'PubsubEntry') {
      return deserialize<_i1i04ivn.PubsubEntry>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('ground_control', this);
    _iacc.Protocol().registerHostProtocol('ground_control', this);
  }

  @override
  String getModuleName() => 'ground_control';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    if (record is (String, String)) {
      return {
        "p": [record.$1, record.$2],
      };
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }

  /// Maps container types (like [List], [Map], [Set]) containing
  /// [Record]s or non-String-keyed [Map]s to their JSON representation.
  ///
  /// It should not be called for [SerializableModel] types. These
  /// handle the "[Record] in container" mapping internally already.
  ///
  /// It is only supposed to be called from generated protocol code.
  ///
  /// Returns either a `List<dynamic>` (for List, Sets, and Maps with
  /// non-String keys) or a `Map<String, dynamic>` in case the input was
  /// a `Map<String, …>`.
  Object? mapContainerToJson(Object obj) {
    if (obj is! Iterable && obj is! Map) {
      throw ArgumentError.value(
        obj,
        'obj',
        'The object to serialize should be of type List, Map, or Set',
      );
    }

    dynamic mapIfNeeded(Object? obj) {
      return switch (obj) {
        Record record => mapRecordToJson(record),
        Iterable iterable => mapContainerToJson(iterable),
        Map map => mapContainerToJson(map),
        Object? value => value,
      };
    }

    switch (obj) {
      case Map<String, dynamic>():
        return {
          for (var entry in obj.entries) entry.key: mapIfNeeded(entry.value),
        };
      case Map():
        return [
          for (var entry in obj.entries)
            {'k': mapIfNeeded(entry.key), 'v': mapIfNeeded(entry.value)},
        ];

      case Iterable():
        return [for (var e in obj) mapIfNeeded(e)];
    }

    return obj;
  }
}
