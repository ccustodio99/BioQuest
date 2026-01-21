import 'dart:io';

import 'package:bioquest/features/content/domain/learning_material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

Future<void> openLearningMaterialImpl(LearningMaterial material) async {
  final bytes = await rootBundle.load(material.assetPath);
  final tempDir = await getTemporaryDirectory();
  final fileName = material.assetPath.split('/').last;
  final output = File('${tempDir.path}/$fileName');
  await output.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
  final result = await OpenFilex.open(output.path);
  if (result.type != ResultType.done) {
    final message = result.message.isEmpty
        ? 'Unable to open learning material.'
        : result.message;
    throw Exception(message);
  }
}
