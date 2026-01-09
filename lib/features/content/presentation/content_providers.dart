import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bioquest/features/content/data/content_repository.dart';
import 'package:bioquest/features/content/domain/models.dart';

const _worldContentAsset = 'assets/content/world_1.json';

final contentRepositoryProvider = Provider<ContentRepository>(
  (_) => ContentRepository(),
);

final worldProvider = FutureProvider<World>((ref) {
  final repository = ref.watch(contentRepositoryProvider);
  return repository.loadWorld(_worldContentAsset);
});
