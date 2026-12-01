import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../core/bangla.dart';
import '../core/surah_names.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../data/settings.dart';

/// Arabic text with the Quranic font, always right-to-left.
class ArabicText extends StatelessWidget {
  const ArabicText(
    this.text, {
    super.key,
    this.fontSize = 28,
    this.color,
    this.fontWeight,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final double fontSize;
  final Color? color;
  final FontWeight? fontWeight;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign: textAlign,
      style: TextStyle(
        fontFamily: AppFonts.arabic,
        fontSize: fontSize,
        height: 1.9,
        color: color ?? Theme.of(context).colorScheme.onSurface,
        fontWeight: fontWeight,
      ),
    );
  }
}

/// "রব্ব · Rabb"
class TransliterationLine extends StatelessWidget {
  const TransliterationLine(this.word, {super.key});
  final Word word;

  @override
  Widget build(BuildContext context) {
    return Text(
      '${word.transliterationBn}  ·  ${word.transliterationEn}',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 17,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Meaning in the chosen language(s): Bangla large, English below.
class MeaningView extends StatelessWidget {
  const MeaningView(this.word, {super.key, required this.language});
  final Word word;
  final MeaningLanguage language;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primaryIsBangla = language.showBangla;

    return Column(
      children: [
        Text(
          primaryIsBangla ? word.meaningBn : word.meaningEn,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: scheme.primary,
            height: 1.3,
          ),
        ),
        if (language == MeaningLanguage.both) ...[
          const SizedBox(height: 4),
          Text(
            word.meaningEn,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

/// Root, part of speech and frequency as small chips.
class WordInfoChips extends StatelessWidget {
  const WordInfoChips(this.word, {super.key});
  final Word word;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (word.root != null && word.root!.trim().isNotEmpty)
        _Chip(children: [
          const Text('মূল: '),
          Text(
            word.root!,
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontFamily: AppFonts.arabic, fontSize: 16),
          ),
        ]),
      if (word.partOfSpeech != null)
        _Chip(children: [Text(word.partOfSpeech!.labelBn)]),
      if (word.quranFrequency != null)
        _Chip(children: [Text('কুরআনে ${bn(word.quranFrequency!)} বার')]),
    ];

    if (chips.isEmpty) return const SizedBox.shrink();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: chips,
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 14, color: Color(0xFF6B5320)),
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

/// The example ayah with the taught word highlighted, its translation and
/// reference ("সূরা আল-ফাতিহা · ১:২").
class AyahCard extends StatelessWidget {
  const AyahCard(this.example, {super.key, required this.language});
  final WordExample example;
  final MeaningLanguage language;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final parts = splitAyahForHighlight(example.ayahArabic, example.wordForm);

    final translation = language.showBangla
        ? (example.translationBn ?? example.translationEn)
        : (example.translationEn ?? example.translationBn);
    final showSecondEnglish = language == MeaningLanguage.both &&
        example.translationBn != null &&
        example.translationEn != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'কুরআনে শব্দটির ব্যবহার',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text.rich(
              TextSpan(
                children: [
                  for (final part in parts)
                    TextSpan(
                      text: part.text,
                      style: part.highlight
                          ? TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                              backgroundColor:
                                  AppColors.gold.withValues(alpha: 0.18),
                            )
                          : null,
                    ),
                ],
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.arabic,
                fontSize: 24,
                height: 2,
                color: scheme.onSurface,
              ),
            ),
            if (translation != null) ...[
              const SizedBox(height: 6),
              Text(
                translation,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
            ],
            if (showSecondEnglish) ...[
              const SizedBox(height: 4),
              Text(
                example.translationEn!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'সূরা ${surahNameBn(example.surah)} · ${bn(example.surah)}:${bn(example.ayah)}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thin rounded progress bar.
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, this.height = 8});
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: height,
        backgroundColor: AppColors.green.withValues(alpha: 0.1),
      ),
    );
  }
}
