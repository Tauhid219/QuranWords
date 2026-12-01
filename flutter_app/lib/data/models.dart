/// Content as published by the admin panel (see backend ContentPublisher).
library;

enum PartOfSpeech {
  noun('ইসম', 'Noun'),
  verb("ফে'ল", 'Verb'),
  particle('হরফ', 'Particle');

  const PartOfSpeech(this.labelBn, this.labelEn);
  final String labelBn;
  final String labelEn;

  static PartOfSpeech? tryParse(Object? value) {
    for (final p in values) {
      if (p.name == value) return p;
    }
    return null;
  }
}

class WordGroup {
  const WordGroup({
    required this.id,
    required this.titleBn,
    this.titleEn,
    this.description,
    this.sortOrder = 0,
  });

  /// Id used for published words that have no group.
  static const ungroupedId = -1;

  final int id;
  final String titleBn;
  final String? titleEn;
  final String? description;
  final int sortOrder;

  factory WordGroup.fromJson(Map<String, dynamic> j) => WordGroup(
        id: j['id'] as int,
        titleBn: j['title_bn'] as String,
        titleEn: j['title_en'] as String?,
        description: j['description'] as String?,
        sortOrder: (j['sort_order'] as int?) ?? 0,
      );
}

class WordExample {
  const WordExample({
    required this.surah,
    required this.ayah,
    required this.wordForm,
    required this.ayahArabic,
    this.translationBn,
    this.translationBnSource,
    this.translationEn,
    this.translationEnSource,
  });

  final int surah;
  final int ayah;
  final String wordForm;
  final String ayahArabic;
  final String? translationBn;
  final String? translationBnSource;
  final String? translationEn;
  final String? translationEnSource;

  factory WordExample.fromJson(Map<String, dynamic> j) => WordExample(
        surah: j['surah'] as int,
        ayah: j['ayah'] as int,
        wordForm: j['word_form'] as String,
        ayahArabic: j['ayah_arabic'] as String,
        translationBn: j['translation_bn'] as String?,
        translationBnSource: j['translation_bn_source'] as String?,
        translationEn: j['translation_en'] as String?,
        translationEnSource: j['translation_en_source'] as String?,
      );
}

class Word {
  const Word({
    required this.id,
    required this.groupId,
    required this.position,
    required this.arabic,
    required this.transliterationBn,
    required this.transliterationEn,
    required this.meaningBn,
    required this.meaningEn,
    this.root,
    this.partOfSpeech,
    this.quranFrequency,
    this.audioUrl,
    this.example,
  });

  final int id;
  final int groupId; // WordGroup.ungroupedId when not in a group
  final int position;
  final String arabic;
  final String? root;
  final PartOfSpeech? partOfSpeech;
  final String transliterationBn;
  final String transliterationEn;
  final String meaningBn;
  final String meaningEn;
  final int? quranFrequency;
  final String? audioUrl;
  final WordExample? example;

  factory Word.fromJson(Map<String, dynamic> j) => Word(
        id: j['id'] as int,
        groupId: (j['group_id'] as int?) ?? WordGroup.ungroupedId,
        position: (j['position'] as int?) ?? 0,
        arabic: j['arabic'] as String,
        root: j['root'] as String?,
        partOfSpeech: PartOfSpeech.tryParse(j['part_of_speech']),
        transliterationBn: j['transliteration_bn'] as String,
        transliterationEn: j['transliteration_en'] as String,
        meaningBn: j['meaning_bn'] as String,
        meaningEn: j['meaning_en'] as String,
        quranFrequency: j['quran_frequency'] as int?,
        audioUrl: j['audio_url'] as String?,
        example: j['example'] == null
            ? null
            : WordExample.fromJson(j['example'] as Map<String, dynamic>),
      );
}

/// One published version of all content, with lookup helpers.
class ContentSnapshot {
  ContentSnapshot({
    required this.version,
    required this.groups,
    required this.words,
    this.publishedAt,
  }) {
    for (final w in words) {
      _byGroup.putIfAbsent(w.groupId, () => []).add(w);
    }
    for (final list in _byGroup.values) {
      list.sort((a, b) => a.position.compareTo(b.position));
    }
  }

  static const supportedSchema = 1;

  final int version;
  final DateTime? publishedAt;
  final List<WordGroup> groups; // ordered, incl. virtual "other words" group
  final List<Word> words;
  final Map<int, List<Word>> _byGroup = {};

  bool get isEmpty => words.isEmpty;

  List<Word> wordsOf(int groupId) => _byGroup[groupId] ?? const [];

  factory ContentSnapshot.empty() =>
      ContentSnapshot(version: 0, groups: const [], words: const []);

  /// Throws [FormatException] if the JSON is not a snapshot this app understands.
  factory ContentSnapshot.fromJson(Map<String, dynamic> j) {
    final schema = j['schema'];
    if (schema != supportedSchema) {
      throw FormatException('Unsupported content schema: $schema');
    }

    final words = (j['words'] as List)
        .map((e) => Word.fromJson(e as Map<String, dynamic>))
        .toList();
    final groups = (j['groups'] as List)
        .map((e) => WordGroup.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    if (words.any((w) => w.groupId == WordGroup.ungroupedId)) {
      groups.add(const WordGroup(
        id: WordGroup.ungroupedId,
        titleBn: 'অন্যান্য শব্দ',
        titleEn: 'Other words',
        sortOrder: 1 << 30,
      ));
    }

    return ContentSnapshot(
      version: j['version'] as int,
      publishedAt: DateTime.tryParse((j['published_at'] as String?) ?? ''),
      groups: groups,
      words: words,
    );
  }
}
