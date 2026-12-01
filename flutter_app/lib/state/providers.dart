import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content_repository.dart';
import '../data/models.dart';
import '../data/progress.dart';
import '../data/settings.dart';

// ---------------------------------------------------------------------------
// Dependencies (overridden in main() and in tests)
// ---------------------------------------------------------------------------

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in main()'),
);

final contentRepositoryProvider =
    Provider<ContentRepository>((ref) => DefaultContentRepository());

final progressStoreProvider =
    Provider<ProgressStore>((ref) => SqliteProgressStore());

// ---------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------

class SettingsNotifier extends Notifier<AppSettings> {
  static const _meaningKey = 'meaning_language';

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString(_meaningKey);
    return AppSettings(
      meaningLanguage: MeaningLanguage.values.firstWhere(
        (m) => m.name == saved,
        orElse: () => MeaningLanguage.both,
      ),
    );
  }

  Future<void> setMeaningLanguage(MeaningLanguage value) async {
    state = state.copyWith(meaningLanguage: value);
    await ref.read(sharedPreferencesProvider).setString(_meaningKey, value.name);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

// ---------------------------------------------------------------------------
// Content (offline first, background sync)
// ---------------------------------------------------------------------------

class ContentNotifier extends AsyncNotifier<ContentSnapshot> {
  bool _syncing = false;

  @override
  Future<ContentSnapshot> build() async {
    final snapshot = await ref.watch(contentRepositoryProvider).loadLocal();
    // Check for a newer version in the background; never blocks the UI.
    Future(() => sync());
    return snapshot;
  }

  /// Fetches a newer version from the server if there is one.
  Future<SyncResult> sync() async {
    if (_syncing) return SyncResult.alreadyLatest;
    _syncing = true;
    try {
      final current = state.value?.version ?? 0;
      final (result, snapshot) =
          await ref.read(contentRepositoryProvider).sync(current);
      if (ref.mounted && snapshot != null) {
        state = AsyncData(snapshot);
      }
      return result;
    } finally {
      _syncing = false;
    }
  }
}

final contentProvider =
    AsyncNotifierProvider<ContentNotifier, ContentSnapshot>(ContentNotifier.new);

// ---------------------------------------------------------------------------
// Progress
// ---------------------------------------------------------------------------

class ProgressNotifier extends AsyncNotifier<Map<int, WordProgress>> {
  @override
  Future<Map<int, WordProgress>> build() =>
      ref.watch(progressStoreProvider).loadAll();

  WordProgress _current(int wordId) =>
      state.value?[wordId] ?? WordProgress(wordId: wordId);

  Future<void> _put(WordProgress p) async {
    state = AsyncData({...?state.value, p.wordId: p});
    await ref.read(progressStoreProvider).save(p);
  }

  /// Learn screen: "মনে আছে" (true) or "আবার শিখি" (false).
  Future<void> recordLearn(int wordId, {required bool remembered}) {
    final p = _current(wordId);
    return _put(p.copyWith(
      status: remembered ? WordStatus.known : WordStatus.learning,
      seenCount: p.seenCount + 1,
      updatedAt: DateTime.now(),
    ));
  }

  /// Quiz answer.
  Future<void> recordQuiz(int wordId, {required bool correct}) {
    final p = _current(wordId);
    return _put(p.copyWith(
      status: correct ? WordStatus.known : WordStatus.learning,
      correctCount: p.correctCount + (correct ? 1 : 0),
      wrongCount: p.wrongCount + (correct ? 0 : 1),
      updatedAt: DateTime.now(),
    ));
  }

  Future<void> reset() async {
    await ref.read(progressStoreProvider).clear();
    state = const AsyncData({});
  }
}

final progressProvider =
    AsyncNotifierProvider<ProgressNotifier, Map<int, WordProgress>>(
        ProgressNotifier.new);

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

WordStatus statusOf(Map<int, WordProgress> progress, int wordId) =>
    progress[wordId]?.status ?? WordStatus.fresh;

int knownCount(Iterable<Word> words, Map<int, WordProgress> progress) =>
    words.where((w) => statusOf(progress, w.id) == WordStatus.known).length;
