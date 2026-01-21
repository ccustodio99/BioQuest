import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/data/content_validator.dart';

class _FakeAssetBundle extends AssetBundle {
  _FakeAssetBundle(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    final data = assets[key];
    if (data == null) {
      throw FlutterError('Asset not found: $key');
    }
    final encoded = utf8.encode(data);
    return ByteData.view(Uint8List.fromList(encoded).buffer);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final data = assets[key];
    if (data == null) {
      throw FlutterError('Asset not found: $key');
    }
    return data;
  }

  @override
  void evict(String key) {}
}

void main() {
  const assetPath = 'assets/content/world_1.json';

  test('ContentRepository loads a valid world asset', () async {
    final content = await File(assetPath).readAsString();
    final repository = ContentRepository(
      assetBundle: _FakeAssetBundle({assetPath: content}),
    );

    final world = await repository.loadWorld(assetPath);

    expect(world.worldId, 'world_1');
    expect(world.stations, isNotEmpty);
    expect(world.zones, isNotEmpty);
    expect(world.zones.first.label, 'Cell Foundations');
  });

  test('ContentRepository surfaces validation failures', () async {
    final badJson = jsonEncode({
      'title': 'Incomplete world',
      'subtitle': 'Missing worldId and stations',
    });
    final repository = ContentRepository(
      assetBundle: _FakeAssetBundle({assetPath: badJson}),
    );

    await expectLater(
      repository.loadWorld(assetPath),
      throwsA(isA<ContentValidationException>()),
    );
  });
}
