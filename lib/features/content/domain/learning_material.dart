import 'dart:collection';

import 'package:bioquest/features/content/data/content_validator.dart';

class LearningMaterial {
  LearningMaterial({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.fileType,
    required List<String> worldIds,
  }) : worldIds = UnmodifiableListView(worldIds);

  final String id;
  final String title;
  final String subtitle;
  final String assetPath;
  final String fileType;
  final UnmodifiableListView<String> worldIds;

  bool appliesTo(String worldId) =>
      worldIds.isEmpty || worldIds.contains(worldId);

  factory LearningMaterial.fromJson(Map<String, dynamic> json) {
    final id = _requireString(json, 'id');
    final title = _requireString(json, 'title', parent: id);
    final subtitle = _requireString(json, 'subtitle', parent: id);
    final assetPath = _requireString(json, 'assetPath', parent: id);
    final fileType = _requireString(json, 'fileType', parent: id);
    final worldIds = _parseWorldIds(json['worldIds'], id);

    return LearningMaterial(
      id: id,
      title: title,
      subtitle: subtitle,
      assetPath: assetPath,
      fileType: fileType,
      worldIds: worldIds,
    );
  }

  static List<String> _parseWorldIds(Object? raw, String id) {
    if (raw == null) {
      return const [];
    }
    if (raw is! List) {
      throw ContentValidationException(
        'Learning material "$id" worldIds must be a list.',
      );
    }
    final resolved = <String>[];
    for (final entry in raw) {
      if (entry is! String || entry.isEmpty) {
        throw ContentValidationException(
          'Learning material "$id" worldIds must be non-empty strings.',
        );
      }
      resolved.add(entry);
    }
    return resolved;
  }

  static String _requireString(
    Map<String, dynamic> map,
    String key, {
    String? parent,
  }) {
    final value = map[key];
    if (value is! String || value.isEmpty) {
      final context = parent == null ? '' : ' for "$parent"';
      throw ContentValidationException('Missing or invalid "$key"$context.');
    }
    return value;
  }
}
