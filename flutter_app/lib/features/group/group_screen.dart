import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bangla.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/progress.dart';
import '../../state/providers.dart';
import '../../widgets/word_widgets.dart';
import '../learn/learn_screen.dart';
import '../quiz/quiz_screen.dart';

class GroupScreen extends ConsumerWidget {
  const GroupScreen({super.key, required this.group});
  final WordGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(contentProvider).value;
    final progress = ref.watch(progressProvider).value ?? const {};
    final language = ref.watch(settingsProvider).meaningLanguage;
    final words = snapshot?.wordsOf(group.id) ?? const <Word>[];

    final known = knownCount(words, progress);
    final toLearn =
        words.where((w) => statusOf(progress, w.id) != WordStatus.known).toList();

    return Scaffold(
      appBar: AppBar(title: Text(group.titleBn)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          if (group.description != null && group.description!.isNotEmpty) ...[
            Text(group.description!, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 12),
          ],
          Text('${bn(known)} / ${bn(words.length)} শব্দ শেখা হয়েছে'),
          const SizedBox(height: 8),
          ProgressBar(value: words.isEmpty ? 0 : known / words.length),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.school_outlined),
            label: Text(toLearn.isEmpty
                ? 'সব শব্দ আবার দেখুন'
                : 'শিখুন (${bn(toLearn.length)}টি শব্দ বাকি)'),
            onPressed: words.isEmpty
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => LearnScreen(
                        group: group,
                        words: toLearn.isEmpty ? words : toLearn,
                      ),
                    )),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.quiz_outlined),
            label: const Text('কুইজ দিন'),
            onPressed: words.length < 2
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => QuizScreen(group: group),
                    )),
          ),
          const SizedBox(height: 20),
          for (final w in words)
            _WordRow(
              word: w,
              status: statusOf(progress, w.id),
              showBangla: language.showBangla,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => LearnScreen(group: group, words: [w]),
              )),
            ),
        ],
      ),
    );
  }
}

class _WordRow extends StatelessWidget {
  const _WordRow({
    required this.word,
    required this.status,
    required this.showBangla,
    required this.onTap,
  });

  final Word word;
  final WordStatus status;
  final bool showBangla;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (status) {
      WordStatus.known => (Icons.check_circle_rounded, AppColors.green),
      WordStatus.learning => (Icons.replay_circle_filled_rounded, AppColors.gold),
      WordStatus.fresh => (Icons.circle_outlined, Colors.black26),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: color),
          title: Text(showBangla ? word.meaningBn : word.meaningEn),
          subtitle: Text(word.transliterationBn),
          trailing: ArabicText(word.arabic, fontSize: 26),
        ),
      ),
    );
  }
}
