import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

enum WordStatus {
  /// Never seen.
  fresh,

  /// Seen, but the learner chose "আবার শিখি" or answered wrong in a quiz.
  learning,

  /// The learner chose "মনে আছে" or answered right in a quiz.
  known,
}

class WordProgress {
  const WordProgress({
    required this.wordId,
    this.status = WordStatus.fresh,
    this.seenCount = 0,
    this.correctCount = 0,
    this.wrongCount = 0,
    this.updatedAt,
  });

  final int wordId;
  final WordStatus status;
  final int seenCount;
  final int correctCount;
  final int wrongCount;
  final DateTime? updatedAt;

  WordProgress copyWith({
    WordStatus? status,
    int? seenCount,
    int? correctCount,
    int? wrongCount,
    DateTime? updatedAt,
  }) =>
      WordProgress(
        wordId: wordId,
        status: status ?? this.status,
        seenCount: seenCount ?? this.seenCount,
        correctCount: correctCount ?? this.correctCount,
        wrongCount: wrongCount ?? this.wrongCount,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, Object?> toRow() => {
        'word_id': wordId,
        'status': status.index,
        'seen_count': seenCount,
        'correct_count': correctCount,
        'wrong_count': wrongCount,
        'updated_at': updatedAt?.toIso8601String(),
      };

  factory WordProgress.fromRow(Map<String, Object?> r) => WordProgress(
        wordId: r['word_id'] as int,
        status: WordStatus.values[r['status'] as int],
        seenCount: r['seen_count'] as int,
        correctCount: r['correct_count'] as int,
        wrongCount: r['wrong_count'] as int,
        updatedAt: DateTime.tryParse((r['updated_at'] as String?) ?? ''),
      );
}

/// Learner progress, stored on the phone only.
abstract class ProgressStore {
  Future<Map<int, WordProgress>> loadAll();
  Future<void> save(WordProgress progress);
  Future<void> clear();
}

class SqliteProgressStore implements ProgressStore {
  Database? _db;

  Future<Database> _open() async {
    return _db ??= await openDatabase(
      p.join(await getDatabasesPath(), 'progress.db'),
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE word_progress (
          word_id INTEGER PRIMARY KEY,
          status INTEGER NOT NULL,
          seen_count INTEGER NOT NULL DEFAULT 0,
          correct_count INTEGER NOT NULL DEFAULT 0,
          wrong_count INTEGER NOT NULL DEFAULT 0,
          updated_at TEXT
        )
      '''),
    );
  }

  @override
  Future<Map<int, WordProgress>> loadAll() async {
    final rows = await (await _open()).query('word_progress');
    return {
      for (final r in rows) r['word_id'] as int: WordProgress.fromRow(r),
    };
  }

  @override
  Future<void> save(WordProgress progress) async {
    await (await _open()).insert(
      'word_progress',
      progress.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> clear() async {
    await (await _open()).delete('word_progress');
  }
}

/// In-memory store, used in tests.
class MemoryProgressStore implements ProgressStore {
  final Map<int, WordProgress> data = {};

  @override
  Future<Map<int, WordProgress>> loadAll() async => Map.of(data);

  @override
  Future<void> save(WordProgress progress) async =>
      data[progress.wordId] = progress;

  @override
  Future<void> clear() async => data.clear();
}
