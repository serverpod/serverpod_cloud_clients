/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class InternalEventMetadata
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  InternalEventMetadata._({
    required this.topic,
    required this.listener,
    required this.publishedAt,
    this.publishedByUserAuthId,
    this.publishedByAdminEndpoint,
  });

  factory InternalEventMetadata({
    required String topic,
    required String listener,
    required DateTime publishedAt,
    String? publishedByUserAuthId,
    bool? publishedByAdminEndpoint,
  }) = _InternalEventMetadataImpl;

  factory InternalEventMetadata.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return InternalEventMetadata(
      topic: jsonSerialization['topic'] as String,
      listener: jsonSerialization['listener'] as String,
      publishedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['publishedAt'],
      ),
      publishedByUserAuthId:
          jsonSerialization['publishedByUserAuthId'] as String?,
      publishedByAdminEndpoint:
          jsonSerialization['publishedByAdminEndpoint'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(
              jsonSerialization['publishedByAdminEndpoint'],
            ),
    );
  }

  String topic;

  String listener;

  DateTime publishedAt;

  /// The authentication id of the user whose request published the event.
  /// Null when the event was not published in a session authenticated as a
  /// user, and on an event published before this was recorded.
  String? publishedByUserAuthId;

  /// Whether the event was published in a call to an endpoint that requires
  /// the admin scope. Null on an event published before this was recorded.
  bool? publishedByAdminEndpoint;

  /// Returns a shallow copy of this [InternalEventMetadata]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  InternalEventMetadata copyWith({
    String? topic,
    String? listener,
    DateTime? publishedAt,
    String? publishedByUserAuthId,
    bool? publishedByAdminEndpoint,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InternalEventMetadata',
      'topic': topic,
      'listener': listener,
      'publishedAt': publishedAt.toJson(),
      if (publishedByUserAuthId != null)
        'publishedByUserAuthId': publishedByUserAuthId,
      if (publishedByAdminEndpoint != null)
        'publishedByAdminEndpoint': publishedByAdminEndpoint,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InternalEventMetadata',
      'topic': topic,
      'listener': listener,
      'publishedAt': publishedAt.toJson(),
      if (publishedByUserAuthId != null)
        'publishedByUserAuthId': publishedByUserAuthId,
      if (publishedByAdminEndpoint != null)
        'publishedByAdminEndpoint': publishedByAdminEndpoint,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _InternalEventMetadataImpl extends InternalEventMetadata {
  _InternalEventMetadataImpl({
    required String topic,
    required String listener,
    required DateTime publishedAt,
    String? publishedByUserAuthId,
    bool? publishedByAdminEndpoint,
  }) : super._(
         topic: topic,
         listener: listener,
         publishedAt: publishedAt,
         publishedByUserAuthId: publishedByUserAuthId,
         publishedByAdminEndpoint: publishedByAdminEndpoint,
       );

  /// Returns a shallow copy of this [InternalEventMetadata]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  InternalEventMetadata copyWith({
    String? topic,
    String? listener,
    DateTime? publishedAt,
    Object? publishedByUserAuthId = _Undefined,
    Object? publishedByAdminEndpoint = _Undefined,
  }) {
    return InternalEventMetadata(
      topic: topic ?? this.topic,
      listener: listener ?? this.listener,
      publishedAt: publishedAt ?? this.publishedAt,
      publishedByUserAuthId: publishedByUserAuthId is String?
          ? publishedByUserAuthId
          : this.publishedByUserAuthId,
      publishedByAdminEndpoint: publishedByAdminEndpoint is bool?
          ? publishedByAdminEndpoint
          : this.publishedByAdminEndpoint,
    );
  }
}
