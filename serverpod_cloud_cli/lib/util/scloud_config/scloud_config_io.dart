import 'dart:io';

import 'package:serverpod_cloud_cli/constants.dart';
import 'package:serverpod_cloud_cli/util/scloud_config/json_to_yaml.dart';
import 'package:serverpod_cloud_cli/util/scloud_config/scloud_config_model.dart';
import 'package:yaml/yaml.dart';

import 'yaml_schema.dart';

final _schema = YamlMap.wrap({
  'project': YamlMap.wrap({
    'projectId': String,
    'dartSdk': YamlOptional(String),
    'app': YamlOptional(
      YamlMap.wrap({
        'dir': YamlOptional(String),
        'target': YamlOptional(String),
        'flutterSdk': YamlOptional(String),
        // Unquoted, a version like 27.2 is a YAML number.
        'xcodeVersion': YamlOptional(YamlUnion({String, double})),
        'identifiers': YamlOptional(
          YamlMap.wrap({
            'ios': YamlOptional(String),
            'android': YamlOptional(String),
          }),
        ),
        'dartDefineFromFile': YamlOptional(
          YamlUnion({
            [String],
            String,
          }),
        ),
      }),
    ),
    'scripts': YamlOptional(
      YamlMap.wrap({
        'pre_deploy': YamlOptional(
          YamlUnion({
            [String],
            String,
          }),
        ),
        'post_deploy': YamlOptional(
          YamlUnion({
            [String],
            String,
          }),
        ),
      }),
    ),
  }),
});

final _yamlSchema = YamlSchema(_schema);

abstract final class ScloudConfigIO {
  static const _projectChildIndent = '  ';

  static const _dartSdkDocumentationUrl =
      'https://docs.serverpod.dev/cloud/reference/dart-sdk-versions';

  static Map<String, dynamic> _parseConfigYaml(String configYaml) {
    final data = loadYaml(configYaml);

    if (data is! YamlMap) {
      throw Exception('Invalid YAML data');
    }
    _yamlSchema.validate(data);

    return _convertYamlToMap(data);
  }

  static Map<String, dynamic> _convertYamlToMap(YamlMap yamlMap) {
    return Map<String, dynamic>.fromEntries(
      yamlMap.entries.map(
        (entry) =>
            MapEntry(entry.key as String, _convertYamlValue(entry.value)),
      ),
    );
  }

  static dynamic _convertYamlValue(dynamic value) {
    if (value is YamlMap) {
      return _convertYamlToMap(value);
    } else if (value is YamlList) {
      return value.map(_convertYamlValue).toList();
    } else {
      return value;
    }
  }

  static void writeToFile(ScloudConfig config, String configFilePath) {
    final output = _mergeProjectConfigWithCurrentConfigAsYaml(
      config,
      configFilePath,
    );
    final content =
        ProjectConfigFileConstants.defaultYamlFileHeader +
        _insertDartSdkGuidance(output);
    File(configFilePath)
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  static String _insertDartSdkGuidance(String yaml) {
    final lines = yaml.split('\n');
    final projectIdIndex = lines.indexWhere(
      (line) => line.startsWith('${_projectChildIndent}projectId:'),
    );
    if (projectIdIndex < 0) {
      return yaml;
    }

    final hasDartSdk = lines.any(
      (line) => line.startsWith('${_projectChildIndent}dartSdk:'),
    );

    lines.insertAll(projectIdIndex + 1, [
      '$_projectChildIndent# Set dartSdk to pin the Dart SDK version.',
      '$_projectChildIndent# Without it, the version comes from .tool-versions '
          'or your pubspec constraints.',
      '$_projectChildIndent# See $_dartSdkDocumentationUrl',
      if (!hasDartSdk) '$_projectChildIndent# dartSdk: "3.13"',
    ]);

    return lines.join('\n');
  }

  static ScloudConfig? readFromFile(String configFilePath) {
    final yaml = _tryReadFile(configFilePath);
    if (yaml == null) {
      return null;
    }

    return ScloudConfig.fromMap(_parseConfigYaml(yaml));
  }

  static String? _tryReadFile(String filePath) {
    try {
      return File(filePath).readAsStringSync();
    } catch (e) {
      return null;
    }
  }

  static String _mergeProjectConfigWithCurrentConfigAsYaml(
    ScloudConfig config,
    String filePath,
  ) {
    final yaml = _tryReadFile(filePath);

    if (yaml == null) {
      return jsonToYaml(config.toMap());
    }

    final Map<String, dynamic> cloudConfig = _parseConfigYaml(yaml);
    final scloudConfig = ScloudConfig.fromMap(cloudConfig);

    return jsonToYaml(
      scloudConfig
          .copyWith(
            projectId: config.projectId,
            dartSdk: config.dartSdk ?? scloudConfig.dartSdk,
            appDir: config.appDir ?? scloudConfig.appDir,
            scripts: config.scripts,
          )
          .toMap(),
    );
  }
}
