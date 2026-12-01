import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_words/app.dart';
import 'package:quran_words/data/models.dart';
import 'package:quran_words/data/progress.dart';
import 'package:quran_words/features/splash/splash_screen.dart';
import 'package:quran_words/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures.dart';

Future<(MemoryProgressStore, FakeContentRepository)> pumpApp(
  WidgetTester tester, {
  ContentSnapshot? local,
  ContentSnapshot? remote,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final store = MemoryProgressStore();
  final repo = FakeContentRepository(local ?? sampleSnapshot(), remote: remote);

  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      contentRepositoryProvider.overrideWithValue(repo),
      progressStoreProvider.overrideWithValue(store),
      splashDurationProvider.overrideWithValue(Duration.zero),
    ],
    child: const QuranWordsApp(),
  ));
  await tester.pumpAndSettle();
  return (store, repo);
}

void main() {
  testWidgets('splash screen shows first, then moves to home by itself', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        contentRepositoryProvider.overrideWithValue(FakeContentRepository(sampleSnapshot())),
        progressStoreProvider.overrideWithValue(MemoryProgressStore()),
        splashDurationProvider.overrideWithValue(const Duration(seconds: 2)),
      ],
      child: const QuranWordsApp(),
    ));

    expect(find.text('QuranWords'), findsOneWidget);
    expect(find.text('كَلِمَات'), findsOneWidget);
    expect(find.text('শব্দের গ্রুপ'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('শব্দের গ্রুপ'), findsNothing, reason: 'still on splash');

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('শব্দের গ্রুপ'), findsOneWidget);
    expect(find.text('كَلِمَات'), findsNothing);
  });

  testWidgets('home shows progress and groups, and syncs in background', (tester) async {
    final (_, repo) = await pumpApp(tester);

    expect(find.text('০ / ৪ শব্দ শেখা হয়েছে'), findsOneWidget);
    expect(find.text('ধাপ ১'), findsOneWidget);
    expect(find.text('অন্যান্য শব্দ'), findsOneWidget);
    expect(repo.syncCalls, 1);
  });

  testWidgets('empty content shows a friendly message', (tester) async {
    await pumpApp(tester, local: ContentSnapshot.empty());
    expect(find.textContaining('এখনো কোনো শব্দ নেই'), findsOneWidget);
  });

  testWidgets('a newer version from the server replaces local content', (tester) async {
    final remote = ContentSnapshot.fromJson(sampleContentJson(version: 9)
      ..['words'] = (sampleContentJson()['words'] as List).take(2).toList());
    await pumpApp(tester, remote: remote);

    expect(find.text('০ / ২ শব্দ শেখা হয়েছে'), findsOneWidget);
  });

  testWidgets('learn flow: card shows word and ayah, answers are saved', (tester) async {
    final (store, _) = await pumpApp(tester);

    await tester.tap(find.textContaining('শেখা চালিয়ে যান'));
    await tester.pumpAndSettle();

    // First card: رَبّ with meaning, transliteration and the example ayah.
    expect(find.text('রব্ব  ·  Rabb'), findsOneWidget);
    expect(find.text('প্রতিপালক'), findsOneWidget);
    expect(find.text('Lord'), findsOneWidget);
    expect(find.text('সূরা আল-ফাতিহা · ১:২'), findsOneWidget);
    expect(find.text('শব্দ · ০১ / ০৩'), findsOneWidget);

    await tester.tap(find.text('🤔 আবার শিখি'));
    await tester.pumpAndSettle();
    expect(store.data[1]!.status, WordStatus.learning);
    expect(find.text('গ্রন্থ'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('😊 মনে আছে'));
      await tester.pumpAndSettle();
    }

    expect(find.text('মাশাআল্লাহ!'), findsOneWidget);
    expect(store.data.values.where((p) => p.status == WordStatus.known), hasLength(3));

    await tester.tap(find.text('ফিরে যান'));
    await tester.pumpAndSettle();
    expect(find.text('৩ / ৪ শব্দ শেখা হয়েছে'), findsOneWidget);
  });

  testWidgets('quiz: choosing an option gives feedback and a result', (tester) async {
    final (store, _) = await pumpApp(tester);

    await tester.tap(find.text('ধাপ ১'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('কুইজ দিন'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 3; i++) {
      expect(find.text('প্রশ্ন ${['১', '২', '৩'][i]} / ৩'), findsOneWidget);
      // Tap the first option, whatever it is.
      final option = find.descendant(of: find.byType(InkWell), matching: find.byType(Text)).first;
      await tester.tap(option);
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp(r'^(সঠিক! 🎉|সঠিক উত্তর: )')),
        findsOneWidget,
      );
      await tester.tap(find.text(i < 2 ? 'পরবর্তী' : 'ফলাফল দেখুন'));
      await tester.pumpAndSettle();
    }

    expect(find.textContaining('৩টির মধ্যে'), findsOneWidget);
    expect(store.data, hasLength(3));
  });

  testWidgets('settings: switching to English-only changes the meaning shown', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('সেটিংস'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('শুধু English'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('ধাপ ১'));
    await tester.pumpAndSettle();
    expect(find.text('Lord'), findsOneWidget);
    expect(find.text('প্রতিপালক'), findsNothing);
  });
}
