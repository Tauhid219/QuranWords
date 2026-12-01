import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bangla.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/settings.dart';
import '../../state/providers.dart';
import '../../widgets/word_widgets.dart';
import '../quiz/quiz_screen.dart';
import 'learn_session.dart';

/// One word at a time: Arabic, transliteration, meaning, example ayah, then
/// "আবার শিখি" / "মনে আছে".
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key, required this.group, this.words});

  final WordGroup group;

  /// Words for this session; defaults to all words of [group].
  final List<Word>? words;

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  late LearnSession _session;

  @override
  void initState() {
    super.initState();
    final words = widget.words ??
        ref.read(contentProvider).value?.wordsOf(widget.group.id) ??
        const <Word>[];
    _session = LearnSession(words);
  }

  void _answer({required bool remembered}) {
    final word = _session.current;
    if (word == null) return;
    ref
        .read(progressProvider.notifier)
        .recordLearn(word.id, remembered: remembered);
    setState(() => remembered ? _session.remembered() : _session.again());
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(settingsProvider).meaningLanguage;
    final word = _session.current;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.group.titleBn),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ProgressBar(
              value: _session.total == 0 ? 0 : _session.doneCount / _session.total,
              height: 6,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: word == null
            ? _SessionDone(group: widget.group, session: _session)
            : AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _WordCard(
                  key: ValueKey('${word.id}-${_session.doneCount}-${_session.againCount}'),
                  word: word,
                  index: _session.doneCount + 1,
                  total: _session.total,
                  language: language,
                  onAgain: () => _answer(remembered: false),
                  onRemembered: () => _answer(remembered: true),
                ),
              ),
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard({
    super.key,
    required this.word,
    required this.index,
    required this.total,
    required this.language,
    required this.onAgain,
    required this.onRemembered,
  });

  final Word word;
  final int index;
  final int total;
  final MeaningLanguage language;
  final VoidCallback onAgain;
  final VoidCallback onRemembered;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            children: [
              Text(
                'শব্দ · ${bn2(index)} / ${bn2(total)}',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              ArabicText(
                word.arabic,
                fontSize: 64,
                color: AppColors.green,
                fontWeight: FontWeight.w700,
              ),
              TransliterationLine(word),
              const SizedBox(height: 16),
              MeaningView(word, language: language),
              const SizedBox(height: 14),
              WordInfoChips(word),
              // TODO(audio): play word.audioUrl (normal + slow) once audio is added.
              if (word.example != null) ...[
                const SizedBox(height: 20),
                AyahCard(word.example!, language: language),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            children: [
              Text(
                'শব্দটির অর্থ কি মনে রাখতে পেরেছেন?',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onAgain,
                      child: const Text('🤔 আবার শিখি'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: onRemembered,
                      child: const Text('😊 মনে আছে'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SessionDone extends ConsumerWidget {
  const _SessionDone({required this.group, required this.session});
  final WordGroup group;
  final LearnSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupWordCount =
        ref.watch(contentProvider).value?.wordsOf(group.id).length ?? 0;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.auto_awesome_rounded, size: 64, color: AppColors.gold),
          const SizedBox(height: 16),
          Text(
            'মাশাআল্লাহ!',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.green),
          ),
          const SizedBox(height: 8),
          Text(
            '${bn(session.total)}টি শব্দ দেখা হলো।',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17),
          ),
          const SizedBox(height: 32),
          if (groupWordCount >= 2) ...[
            FilledButton.icon(
              icon: const Icon(Icons.quiz_outlined),
              label: const Text('এবার কুইজ দিন'),
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => QuizScreen(group: group)),
              ),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ফিরে যান'),
          ),
        ],
      ),
    );
  }
}
