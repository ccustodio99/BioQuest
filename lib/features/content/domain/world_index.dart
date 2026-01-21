class WorldSummary {
  const WorldSummary({
    required this.worldId,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    this.coverAsset,
  });

  final String worldId;
  final String title;
  final String subtitle;
  final String assetPath;
  final String? coverAsset;

  factory WorldSummary.fromJson(Map<String, dynamic> json) {
    return WorldSummary(
      worldId: json['worldId'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      assetPath: json['assetPath'] as String,
      coverAsset:
          json['cover_asset'] as String? ?? json['coverAsset'] as String?,
    );
  }
}

class WorldIndex {
  WorldIndex({required List<WorldSummary> worlds})
    : worlds = List<WorldSummary>.unmodifiable(worlds);

  final List<WorldSummary> worlds;

  factory WorldIndex.fromJson(Map<String, dynamic> json) {
    final worlds = (json['worlds'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(WorldSummary.fromJson)
        .toList(growable: false);

    return WorldIndex(worlds: worlds);
  }
}
