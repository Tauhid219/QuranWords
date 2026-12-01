import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/bangla.dart';
import '../../data/content_repository.dart';
import '../../data/settings.dart';
import '../../state/providers.dart';

String syncResultText(SyncResult result) => switch (result) {
      SyncResult.updated => 'নতুন শব্দ পাওয়া গেছে, আপডেট হয়েছে।',
      SyncResult.alreadyLatest => 'সব শব্দ হালনাগাদ আছে।',
      SyncResult.nothingPublished => 'সার্ভারে এখনো কোনো শব্দ প্রকাশ করা হয়নি।',
      SyncResult.failed =>
        'সার্ভারের সাথে সংযোগ করা যায়নি। ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।',
    };

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _syncing = false;

  Future<void> _sync() async {
    setState(() => _syncing = true);
    final result = await ref.read(contentProvider.notifier).sync();
    if (!mounted) return;
    setState(() => _syncing = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(syncResultText(result))));
  }

  Future<void> _resetProgress() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('অগ্রগতি মুছবেন?'),
        content: const Text(
            'সব শব্দের শেখার অগ্রগতি মুছে যাবে এবং আবার শুরু থেকে শিখতে হবে।'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('না'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('হ্যাঁ, মুছুন'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(progressProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final snapshot = ref.watch(contentProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('সেটিংস')),
      body: ListView(
        children: [
          const _Header('অর্থ দেখানোর ভাষা'),
          RadioGroup<MeaningLanguage>(
            groupValue: settings.meaningLanguage,
            onChanged: (v) {
              if (v != null) {
                ref.read(settingsProvider.notifier).setMeaningLanguage(v);
              }
            },
            child: Column(
              children: [
                for (final lang in MeaningLanguage.values)
                  RadioListTile<MeaningLanguage>(
                    value: lang,
                    title: Text(lang.label),
                  ),
              ],
            ),
          ),
          const Divider(),
          const _Header('শব্দের তালিকা'),
          ListTile(
            leading: const Icon(Icons.library_books_outlined),
            title: Text(snapshot == null || snapshot.version == 0
                ? 'এখনো কোনো শব্দ নেই'
                : 'সংস্করণ ${bn(snapshot.version)} · ${bn(snapshot.words.length)}টি শব্দ'),
            subtitle: const Text('ইন্টারনেট থাকলে নতুন শব্দ নিজে থেকেই আসে'),
          ),
          ListTile(
            leading: _syncing
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
            title: const Text('এখনই নতুন শব্দ খুঁজুন'),
            onTap: _syncing ? null : _sync,
          ),
          const Divider(),
          const _Header('অগ্রগতি'),
          ListTile(
            leading: const Icon(Icons.restart_alt),
            title: const Text('শেখার অগ্রগতি মুছে ফেলুন'),
            onTap: _resetProgress,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
