import 'package:bioquest/features/content/domain/learning_material.dart';

import 'learning_material_opener_stub.dart'
    if (dart.library.io) 'learning_material_opener_io.dart';

Future<void> openLearningMaterial(LearningMaterial material) {
  return openLearningMaterialImpl(material);
}
