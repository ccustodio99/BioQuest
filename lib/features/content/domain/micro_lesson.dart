class MicroLesson {
  MicroLesson({
    required this.title,
    required List<String> bullets,
    this.imageAsset,
  }) : bullets = List<String>.unmodifiable(bullets);

  final String title;
  final List<String> bullets;
  final String? imageAsset;

  factory MicroLesson.fromJson(Object? value) {
    if (value is String) {
      return MicroLesson(title: 'Micro-lesson', bullets: [value]);
    }

    if (value is! Map<String, dynamic>) {
      throw const FormatException(
        'Micro-lesson content must be a string or map.',
      );
    }

    final title = value['title'];
    final bullets = value['bullets'];
    if (title is! String || title.isEmpty) {
      throw const FormatException('Micro-lesson title is missing or invalid.');
    }
    if (bullets is! List || bullets.isEmpty) {
      throw const FormatException(
        'Micro-lesson bullets are missing or invalid.',
      );
    }

    final bulletList = <String>[];
    for (final entry in bullets) {
      if (entry is! String || entry.isEmpty) {
        throw const FormatException(
          'Micro-lesson bullets must be non-empty strings.',
        );
      }
      bulletList.add(entry);
    }

    final imageAsset = value['imageAsset'];
    if (imageAsset != null && (imageAsset is! String || imageAsset.isEmpty)) {
      throw const FormatException('Micro-lesson imageAsset must be a string.');
    }

    return MicroLesson(
      title: title,
      bullets: bulletList,
      imageAsset: imageAsset as String?,
    );
  }
}
