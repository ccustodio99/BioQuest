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
  final data = bytes.buffer.asUint8List(
    bytes.offsetInBytes,
    bytes.lengthInBytes,
  );
  await output.writeAsBytes(data, flush: true);
  final mimeType = _mimeTypeFor(material.fileType);
  final result = await OpenFilex.open(output.path, type: mimeType);
  if (result.type != ResultType.done) {
    final message = result.message.isEmpty
        ? 'Unable to open learning material.'
        : result.message;
    throw Exception(message);
  }
}

String? _mimeTypeFor(String fileType) {
  switch (fileType.toLowerCase()) {
    case 'pdf':
      return 'application/pdf';
    case 'doc':
      return 'application/msword';
    case 'docx':
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    case 'ppt':
      return 'application/vnd.ms-powerpoint';
    case 'pptx':
      return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
    default:
      return null;
  }
}
