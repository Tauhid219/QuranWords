<?php

namespace App\Services;

use App\Models\ContentVersion;
use App\Models\User;
use App\Models\Word;
use App\Models\WordGroup;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use RuntimeException;

/**
 * Builds the app's content snapshot (published words + their groups) and stores it
 * as a numbered ContentVersion. The app downloads the latest snapshot and keeps it offline.
 */
class ContentPublisher
{
    /** Snapshot format version; bump if the JSON shape changes incompatibly. */
    public const SCHEMA = 1;

    /**
     * @return array{groups: list<array<string, mixed>>, words: list<array<string, mixed>>}
     */
    public function buildContent(): array
    {
        $words = Word::query()
            ->where('is_published', true)
            ->with('example')
            ->orderByRaw('word_group_id is null')   // grouped words first
            ->orderBy('word_group_id')
            ->orderBy('position')
            ->orderBy('id')
            ->get();

        $groupIds = $words->pluck('word_group_id')->filter()->unique();

        $groups = WordGroup::query()
            ->whereIn('id', $groupIds)
            ->orderBy('sort_order')
            ->get()
            ->map(fn (WordGroup $g) => [
                'id' => $g->id,
                'title_bn' => $g->title_bn,
                'title_en' => $g->title_en,
                'description' => $g->description,
                'sort_order' => $g->sort_order,
            ])->values()->all();

        $words = $words->map(fn (Word $w) => [
            'id' => $w->id,
            'group_id' => $w->word_group_id,
            'position' => $w->position,
            'arabic' => $w->arabic,
            'arabic_plain' => $w->arabic_plain,
            'root' => $w->root,
            'part_of_speech' => $w->part_of_speech?->value,
            'transliteration_bn' => $w->transliteration_bn,
            'transliteration_en' => $w->transliteration_en,
            'meaning_bn' => $w->meaning_bn,
            'meaning_en' => $w->meaning_en,
            'quran_frequency' => $w->quran_frequency,
            'audio_url' => $w->audio_path ? Storage::disk('public')->url($w->audio_path) : null,
            'example' => $w->example ? [
                'surah' => $w->example->surah_number,
                'ayah' => $w->example->ayah_number,
                'word_form' => $w->example->word_form,
                'ayah_arabic' => $w->example->ayah_arabic,
                'translation_bn' => $w->example->translation_bn,
                'translation_bn_source' => $w->example->translation_bn_source,
                'translation_en' => $w->example->translation_en,
                'translation_en_source' => $w->example->translation_en_source,
            ] : null,
        ])->values()->all();

        return ['groups' => $groups, 'words' => $words];
    }

    public function hash(array $content): string
    {
        return hash('sha256', json_encode($content, JSON_UNESCAPED_UNICODE));
    }

    /** True when the current published words differ from the latest published version. */
    public function hasUnpublishedChanges(): bool
    {
        $latest = ContentVersion::latestVersion();

        return ! $latest || $latest->content_hash !== $this->hash($this->buildContent());
    }

    public function publish(?User $publisher = null, ?string $notes = null): ContentVersion
    {
        $content = $this->buildContent();

        if ($content['words'] === []) {
            throw new RuntimeException('There are no published words to send to the app.');
        }

        $hash = $this->hash($content);

        return DB::transaction(function () use ($content, $hash, $publisher, $notes) {
            $latest = ContentVersion::query()->lockForUpdate()->orderByDesc('version')->first();

            if ($latest && $latest->content_hash === $hash) {
                throw new RuntimeException('Nothing has changed since version '.$latest->version.'.');
            }

            $version = ($latest?->version ?? 0) + 1;
            $publishedAt = now();

            $payload = [
                'schema' => self::SCHEMA,
                'version' => $version,
                'published_at' => $publishedAt->toIso8601String(),
                ...$content,
            ];

            return ContentVersion::create([
                'version' => $version,
                'word_count' => count($content['words']),
                'group_count' => count($content['groups']),
                'content_hash' => $hash,
                'payload' => json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES),
                'notes' => $notes,
                'published_by' => $publisher?->id,
            ]);
        });
    }
}
