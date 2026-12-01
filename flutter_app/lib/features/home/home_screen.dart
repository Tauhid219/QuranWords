import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bangla.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/progress.dart';
import '../../state/providers.dart';
import '../../widgets/word_widgets.dart';
import '../group/group_screen.dart';
import '../learn/learn_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentProvider);
    final progress = ref.watch(progressProvider).value ?? const {};

    return Scaffold(
      appBar: AppBar(
        title: const Text('QuranWords'),
        actions: [
          IconButton(
            tooltip: 'সেটিংস',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _Message(
          icon: Icons.error_outline,
          text: 'শব্দগুলো লোড করা যায়নি।',
          action: () => ref.invalidate(contentProvider),
        ),
        data: (snapshot) => snapshot.isEmpty
            ? _Message(
                icon: Icons.cloud_download_outlined,
                text: 'এখনো কোনো শব্দ নেই।\nইন্টারনেট চালু করে আবার চেষ্টা করুন।',
                action: () => _syncWithFeedback(context, ref),
              )
            : RefreshIndicator(
                onRefresh: () => _syncWithFeedback(context, ref),
                child: _HomeBody(snapshot: snapshot, progress: progress),
              ),
      ),
    );
  }
}

Future<void> _syncWithFeedback(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await ref.read(contentProvider.notifier).sync();
  messenger.showSnackBar(SnackBar(content: Text(syncResultText(result))));
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.snapshot, required this.progress});
  final ContentSnapshot snapshot;
  final Map<int, WordProgress> progress;

  @override
  Widget build(BuildContext context) {
    final total = snapshot.words.length;
    final known = knownCount(snapshot.words, progress);

    // Continue with the first group that still has words to learn.
    final nextGroup = snapshot.groups.cast<WordGroup?>().firstWhere(
          (g) => knownCount(snapshot.wordsOf(g!.id), progress) <
              snapshot.wordsOf(g.id).length,
          orElse: () => null,
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Text(
          'প্রতিদিন কুরআনের নতুন শব্দ আবিষ্কারের আনন্দ',
          style: TextStyle(
            fontSize: 15,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: AppColors.green,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'আপনার অগ্রগতি',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  '${bn(known)} / ${bn(total)} শব্দ শেখা হয়েছে',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : known / total,
                    minHeight: 8,
                    color: AppColors.gold,
                    backgroundColor: Colors.white24,
                  ),
                ),
                if (nextGroup != null) ...[
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.green,
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text('শেখা চালিয়ে যান · ${nextGroup.titleBn}'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LearnScreen(group: nextGroup),
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  const Text(
                    'মাশাআল্লাহ! সব শব্দ শেখা হয়ে গেছে।',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'শব্দের গ্রুপ',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        for (final group in snapshot.groups) ...[
          _GroupTile(
            group: group,
            words: snapshot.wordsOf(group.id),
            progress: progress,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({
    required this.group,
    required this.words,
    required this.progress,
  });

  final WordGroup group;
  final List<Word> words;
  final Map<int, WordProgress> progress;

  @override
  Widget build(BuildContext context) {
    final known = knownCount(words, progress);
    final done = words.isNotEmpty && known == words.length;
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => GroupScreen(group: group)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor:
                    done ? AppColors.green : AppColors.green.withValues(alpha: 0.1),
                foregroundColor: done ? Colors.white : AppColors.green,
                child: done
                    ? const Icon(Icons.check_rounded)
                    : Text(bn(words.length),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.titleBn,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (group.titleEn != null)
                      Text(
                        group.titleEn!,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 8),
                    ProgressBar(
                      value: words.isEmpty ? 0 : known / words.length,
                      height: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${bn(known)}/${bn(words.length)}',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});
  final IconData icon;
  final String text;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.green.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            if (action != null) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(160, 48)),
                onPressed: action,
                icon: const Icon(Icons.refresh),
                label: const Text('আবার চেষ্টা করুন'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
