import 'package:quran_words/data/content_repository.dart';
import 'package:quran_words/data/models.dart';

/// Test content shaped exactly like the backend's /api/v1/content response.
Map<String, dynamic> sampleContentJson({int version = 3}) => {
      'schema': 1,
      'version': version,
      'published_at': '2026-12-01T10:00:00+06:00',
      'groups': [
        {'id': 10, 'title_bn': 'ধাপ ১', 'title_en': 'Step 1', 'description': null, 'sort_order': 1},
      ],
      'words': [
        _word(1, 10, 1, 'رَبّ', 'রব্ব', 'Rabb', 'প্রতিপালক', 'Lord',
            example: {
              'surah': 1,
              'ayah': 2,
              'word_form': 'رَبِّ',
              'ayah_arabic': 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ',
              'translation_bn': 'সকল প্রশংসা আল্লাহর, যিনি সকল জগতের রব।',
              'translation_bn_source': 'test',
              'translation_en': 'All praise is for Allah, Lord of the worlds.',
              'translation_en_source': 'test',
            }),
        _word(2, 10, 2, 'كِتَاب', 'কিতাব', 'Kitab', 'গ্রন্থ', 'Book'),
        _word(3, 10, 3, 'نُور', 'নূর', 'Nur', 'আলো', 'Light'),
        _word(4, null, 1, 'يَوْم', 'ইয়াওম', 'Yawm', 'দিন', 'Day'),
      ],
    };

Map<String, dynamic> _word(int id, int? group, int pos, String ar, String tbn,
        String ten, String mbn, String men,
        {Map<String, dynamic>? example}) =>
    {
      'id': id,
      'group_id': group,
      'position': pos,
      'arabic': ar,
      'arabic_plain': ar,
      'root': 'ر ب ب',
      'part_of_speech': 'noun',
      'transliteration_bn': tbn,
      'transliteration_en': ten,
      'meaning_bn': mbn,
      'meaning_en': men,
      'quran_frequency': 100 + id,
      'audio_url': null,
      'example': example,
    };

ContentSnapshot sampleSnapshot() => ContentSnapshot.fromJson(sampleContentJson());

class FakeContentRepository implements ContentRepository {
  FakeContentRepository(this.local, {this.remote});

  final ContentSnapshot local;
  ContentSnapshot? remote;
  int syncCalls = 0;

  @override
  Future<ContentSnapshot> loadLocal() async => local;

  @override
  Future<(SyncResult, ContentSnapshot?)> sync(int currentVersion) async {
    syncCalls++;
    final r = remote;
    if (r == null) return (SyncResult.failed, null);
    if (r.version <= currentVersion) return (SyncResult.alreadyLatest, null);
    return (SyncResult.updated, r);
  }
}
