import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:bioquest/features/content/data/content_validator.dart';
import 'package:bioquest/features/content/domain/models.dart';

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
