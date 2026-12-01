import 'dart:math';

import '../../core/arabic.dart';
import '../../data/models.dart';
import '../../data/settings.dart';

class QuizQuestion {
  const QuizQuestion({
    required this.word,
    required this.options,
    required this.correctIndex,
  });

  final Word word;
  final List<String> options;
  final int correctIndex;
}

/// The meaning shown in quiz options. Options use one language only, so
/// "both" uses Bangla.
String quizMeaning(Word w, MeaningLanguage lang) =>
    lang == MeaningLanguage.english ? w.meaningEn : w.meaningBn;

/// Builds one multiple-choice question per word in [groupWords].
///
/// Wrong options come from the same group first, then from [allWords].
/// Options are distinct; words with fewer than 2 possible options are skipped.
List<QuizQuestion> buildQuiz({
  required List<Word> groupWords,
  required List<Word> allWords,
  required MeaningLanguage language,
  Random? random,
  int optionCount = 4,
}) {
  final rng = random ?? Random();
  final questions = <QuizQuestion>[];

  for (final word in groupWords) {
    final correct = quizMeaning(word, language).trim();
    final spelling = arabicPlain(word.arabic);

    // Words spelled the same (e.g. مَا "what" and مَا "not") are never used as
    // wrong options: their meaning would also be a correct answer.
    List<String> poolFrom(List<Word> source) => (source
            .where((w) => w.id != word.id && arabicPlain(w.arabic) != spelling)
            .map((w) => quizMeaning(w, language).trim())
            .where((m) => m.isNotEmpty && m != correct)
            .toSet()
            .toList())
          ..shuffle(rng);

    final distractors = <String>[];
    for (final m in [...poolFrom(groupWords), ...poolFrom(allWords)]) {
      if (distractors.length >= optionCount - 1) break;
      if (!distractors.contains(m)) distractors.add(m);
    }
    if (distractors.isEmpty) continue;

    final options = [correct, ...distractors]..shuffle(rng);
    questions.add(QuizQuestion(
      word: word,
      options: options,
      correctIndex: options.indexOf(correct),
    ));
  }

  return questions..shuffle(rng);
}
