import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_words/core/arabic.dart';
import 'package:quran_words/core/bangla.dart';
import 'package:quran_words/core/surah_names.dart';
import 'package:quran_words/data/models.dart';
import 'package:quran_words/data/settings.dart';
import 'package:quran_words/features/learn/learn_session.dart';
import 'package:quran_words/features/quiz/quiz_builder.dart';

import 'fixtures.dart';

void main() {
  group('bangla', () {
    test('converts digits', () {
      expect(bn(2026), '২০২৬');
      expect(bn2(7), '০৭');
      expect(bn('1:2'), '১:২');
    });
  });

  group('arabic', () {
    test('plain form strips harakat and normalises alef (same as backend)', () {
      expect(arabicPlain('ٱسْمِ'), 'اسم');
      expect(arabicPlain('ٱللَّهِ'), 'الله');
      expect(arabicPlain('اسْم'), arabicPlain('اسم'));
    });

    test('highlights the word form inside the ayah', () {
      final parts = splitAyahForHighlight('ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ', 'رَبِّ');
      expect(parts.where((p) => p.highlight).map((p) => p.text), ['رَبِّ']);
      expect(parts.map((p) => p.text).join(), 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ');
    });

    test('no highlight when form is not found', () {
      final parts = splitAyahForHighlight('بِسْمِ ٱللَّهِ', 'كِتَاب');
      expect(parts, hasLength(1));
      expect(parts.single.highlight, isFalse);
    });
  });

  test('there are 114 surah names in both languages', () {
    expect(surahNamesBn, hasLength(114));
    expect(surahNamesEn, hasLength(114));
    expect(surahNameBn(1), 'আল-ফাতিহা');
    expect(surahNameEn(114), 'An-Nas');
    expect(surahNameBn(0), '');
  });

  group('ContentSnapshot', () {
    test('parses backend JSON and orders words within groups', () {
      final s = sampleSnapshot();
      expect(s.version, 3);
      expect(s.words, hasLength(4));
      expect(s.wordsOf(10).map((w) => w.id), [1, 2, 3]);
      expect(s.words.first.partOfSpeech, PartOfSpeech.noun);
      expect(s.words.first.example!.surah, 1);
    });

    test('puts words without a group into a virtual "other words" group at the end', () {
      final s = sampleSnapshot();
      expect(s.groups.last.id, WordGroup.ungroupedId);
      expect(s.groups.last.titleBn, 'অন্যান্য শব্দ');
      expect(s.wordsOf(WordGroup.ungroupedId).single.meaningEn, 'Day');
    });

    test('rejects an unknown schema', () {
      final json = sampleContentJson()..['schema'] = 99;
      expect(() => ContentSnapshot.fromJson(json), throwsFormatException);
    });
  });

  group('LearnSession', () {
    test('"again" sends the card to the back; "remembered" finishes it', () {
      final words = sampleSnapshot().wordsOf(10);
      final s = LearnSession(words);

      expect(s.current!.id, 1);
      s.again();
      expect(s.current!.id, 2);
      s.remembered();
      s.remembered();
      expect(s.current!.id, 1, reason: 'the "again" word comes back');
      expect(s.doneCount, 2);
      s.remembered();
      expect(s.isFinished, isTrue);
      expect(s.againCount, 1);
    });

    test('single-word session can repeat the same word', () {
      final s = LearnSession([sampleSnapshot().words.first]);
      s.again();
      expect(s.current!.id, 1);
      s.remembered();
      expect(s.isFinished, isTrue);
    });
  });

  group('buildQuiz', () {
    test('one question per word, with distinct options containing the answer', () {
      final snap = sampleSnapshot();
      final qs = buildQuiz(
        groupWords: snap.wordsOf(10),
        allWords: snap.words,
        language: MeaningLanguage.both,
        random: Random(1),
      );

      expect(qs, hasLength(3));
      for (final q in qs) {
        expect(q.options.toSet(), hasLength(q.options.length));
        expect(q.options[q.correctIndex], q.word.meaningBn);
        expect(q.options, hasLength(4), reason: '3 from group + 1 from all words');
      }
    });

    test('uses English meanings when English-only is chosen', () {
      final snap = sampleSnapshot();
      final qs = buildQuiz(
        groupWords: snap.wordsOf(10),
        allWords: snap.words,
        language: MeaningLanguage.english,
        random: Random(2),
      );
      expect(qs.first.options[qs.first.correctIndex], qs.first.word.meaningEn);
    });

    test('never offers the meaning of a same-spelled word as a wrong option', () {
      Word w(int id, String ar, String bnMeaning) => Word(
            id: id, groupId: 1, position: id, arabic: ar,
            transliterationBn: '', transliterationEn: '',
            meaningBn: bnMeaning, meaningEn: bnMeaning,
          );
      final words = [w(1, 'مَا', 'কী'), w(2, 'مَا', 'না'), w(3, 'لَا', 'না-বোধক লা'), w(4, 'مَن', 'কে')];

      for (var seed = 0; seed < 20; seed++) {
        final qs = buildQuiz(
          groupWords: words, allWords: words,
          language: MeaningLanguage.bangla, random: Random(seed),
        );
        final q1 = qs.firstWhere((q) => q.word.id == 1);
        expect(q1.options, isNot(contains('না')));
        final q2 = qs.firstWhere((q) => q.word.id == 2);
        expect(q2.options, isNot(contains('কী')));
      }
    });

    test('skips a word when no other meaning exists', () {
      final one = [sampleSnapshot().words.first];
      expect(
        buildQuiz(groupWords: one, allWords: one, language: MeaningLanguage.both),
        isEmpty,
      );
    });
  });
}
