import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:bioquest/features/content/data/content_validator.dart';
import 'package:bioquest/features/content/domain/learning_material.dart';
import 'package:bioquest/features/content/domain/world.dart';
import 'package:bioquest/features/content/domain/world_index.dart';

class ContentRepository {
  ContentRepository({AssetBundle? assetBundle})
    : _assetBundle = assetBundle ?? rootBundle;

  final AssetBundle _assetBundle;

  Future<World> loadWorld(String assetPath) async {
    late final String raw;
    try {
      raw = await _assetBundle.loadString(assetPath);
    } on FlutterError catch (error) {
      throw ContentValidationException(
        'Unable to load "$assetPath": ${error.message}',
      );
    }

    final decoded = _decodeWorld(raw);
    ContentValidator.validateWorld(decoded);

    return World.fromJson(decoded);
  }

  Future<WorldIndex> loadWorldIndex(String assetPath) async {
    late final String raw;
    try {
      raw = await _assetBundle.loadString(assetPath);
    } on FlutterError catch (error) {
      throw ContentValidationException(
        'Unable to load "$assetPath": ${error.message}',
      );
    }

    final decoded = _decodeWorld(raw);
    if (decoded['worlds'] is! List) {
      throw ContentValidationException(
        'World index must include a "worlds" array.',
      );
    }

    return WorldIndex.fromJson(decoded);
  }

  Future<List<LearningMaterial>> loadLearningMaterials(String assetPath) async {
    late final String raw;
    try {
      raw = await _assetBundle.loadString(assetPath);
    } on FlutterError catch (error) {
      throw ContentValidationException(
        'Unable to load "$assetPath": ${error.message}',
      );
    }

    final decoded = _decodeWorld(raw);
    final entries = decoded['learningMaterials'];
    if (entries is! List) {
      throw ContentValidationException(
        'Learning materials JSON must include a "learningMaterials" array.',
      );
    }

    return entries
        .cast<Map<String, dynamic>>()
        .map(LearningMaterial.fromJson)
        .toList(growable: false);
  }

  Map<String, dynamic> _decodeWorld(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException catch (error) {
      throw ContentValidationException(
        'Content JSON is malformed: ${error.message}',
      );
    }

    throw ContentValidationException('World content must be a JSON object.');
  }
}
