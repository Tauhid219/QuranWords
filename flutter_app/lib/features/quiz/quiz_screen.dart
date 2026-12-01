import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bangla.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import '../../widgets/word_widgets.dart';
import 'quiz_builder.dart';

/// Multiple-choice quiz for a group. No timer, no penalty — just feedback.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.group});
  final WordGroup group;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late List<QuizQuestion> _questions;
  int _index = 0;
  int? _selected;
  int _correct = 0;
  final List<Word> _missed = [];

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final snapshot = ref.read(contentProvider).value;
    _questions = buildQuiz(
      groupWords: snapshot?.wordsOf(widget.group.id) ?? const [],
      allWords: snapshot?.words ?? const [],
      language: ref.read(settingsProvider).meaningLanguage,
    );
    _index = 0;
    _selected = null;
    _correct = 0;
    _missed.clear();
  }

  void _choose(int option) {
    if (_selected != null) return;
    final q = _questions[_index];
    final isCorrect = option == q.correctIndex;
    ref
        .read(progressProvider.notifier)
        .recordQuiz(q.word.id, correct: isCorrect);
    setState(() {
      _selected = option;
      if (isCorrect) {
        _correct++;
      } else {
        _missed.add(q.word);
      }
    });
  }

  void _next() => setState(() {
        _index++;
        _selected = null;
      });

  @override
  Widget build(BuildContext context) {
    final finished = _index >= _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('কুইজ · ${widget.group.titleBn}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ProgressBar(
              value: _questions.isEmpty ? 0 : _index / _questions.length,
              height: 6,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: _questions.isEmpty
            ? const Center(child: Text('কুইজের জন্য যথেষ্ট শব্দ নেই।'))
            : finished
                ? _result(context)
                : _question(context, _questions[_index]),
      ),
    );
  }

  Widget _question(BuildContext context, QuizQuestion q) {
    final scheme = Theme.of(context).colorScheme;
    final answered = _selected != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'প্রশ্ন ${bn(_index + 1)} / ${bn(_questions.length)}',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Text(
            'এই শব্দের অর্থ কী?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant),
          ),
          ArabicText(
            q.word.arabic,
            fontSize: 56,
            color: AppColors.green,
            fontWeight: FontWeight.w700,
          ),
          TransliterationLine(q.word),
          const SizedBox(height: 24),
          for (var i = 0; i < q.options.length; i++) ...[
            _OptionButton(
              text: q.options[i],
              state: !answered
                  ? _OptionState.idle
                  : i == q.correctIndex
                      ? _OptionState.correct
                      : i == _selected
                          ? _OptionState.wrong
                          : _OptionState.dimmed,
              onTap: () => _choose(i),
            ),
            const SizedBox(height: 10),
          ],
          const Spacer(),
          if (answered) ...[
            Text(
              _selected == q.correctIndex
                  ? 'সঠিক! 🎉'
                  : 'সঠিক উত্তর: ${q.options[q.correctIndex]}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: _selected == q.correctIndex
                    ? AppColors.correct
                    : AppColors.wrong,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _next,
              child: Text(
                _index + 1 < _questions.length ? 'পরবর্তী' : 'ফলাফল দেখুন',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _result(BuildContext context) {
    final total = _questions.length;
    final language = ref.read(settingsProvider).meaningLanguage;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),
        Icon(
          _correct == total ? Icons.emoji_events_rounded : Icons.thumb_up_alt_rounded,
          size: 64,
          color: AppColors.gold,
        ),
        const SizedBox(height: 12),
        Text(
          '${bn(total)}টির মধ্যে ${bn(_correct)}টি সঠিক',
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.green),
        ),
        const SizedBox(height: 8),
        Text(
          _correct == total
              ? 'মাশাআল্লাহ! সবগুলো সঠিক।'
              : 'চমৎকার চেষ্টা! নিচের শব্দগুলো আরেকবার দেখে নিন।',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 20),
        for (final w in _missed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                title: Text(quizMeaning(w, language)),
                subtitle: Text(w.transliterationBn),
                trailing: ArabicText(w.arabic, fontSize: 26),
              ),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.replay_rounded),
          label: const Text('আবার কুইজ দিন'),
          onPressed: () => setState(_start),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ফিরে যান'),
        ),
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, icon) = switch (state) {
      _OptionState.idle => (Colors.white, Colors.black12, null),
      _OptionState.correct => (
          AppColors.correct.withValues(alpha: 0.1),
          AppColors.correct,
          Icons.check_circle_rounded,
        ),
      _OptionState.wrong => (
          AppColors.wrong.withValues(alpha: 0.08),
          AppColors.wrong,
          Icons.cancel_rounded,
        ),
      _OptionState.dimmed => (Colors.white, Colors.black12, null),
    };

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: state == _OptionState.idle ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 17,
                    color: state == _OptionState.dimmed ? Colors.black45 : null,
                  ),
                ),
              ),
              if (icon != null) Icon(icon, color: border),
            ],
          ),
        ),
      ),
    );
  }
}
