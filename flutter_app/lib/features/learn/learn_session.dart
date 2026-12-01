import 'dart:collection';

import '../../data/models.dart';

/// Order of cards in one learning session.
///
/// "মনে আছে" removes the card; "আবার শিখি" sends it to the back of the
/// queue so it comes again later in the same session.
class LearnSession {
  LearnSession(List<Word> words)
      : total = words.length,
        _queue = Queue.of(words);

  final int total;
  final Queue<Word> _queue;
  final Set<int> _again = {};

  Word? get current => _queue.isEmpty ? null : _queue.first;

  bool get isFinished => _queue.isEmpty;

  /// How many cards are done (remembered).
  int get doneCount => total - _queue.length;

  /// Words the learner marked "আবার শিখি" at least once in this session.
  int get againCount => _again.length;

  void remembered() {
    if (_queue.isNotEmpty) _queue.removeFirst();
  }

  void again() {
    if (_queue.isEmpty) return;
    final w = _queue.removeFirst();
    _again.add(w.id);
    _queue.addLast(w);
  }
}
