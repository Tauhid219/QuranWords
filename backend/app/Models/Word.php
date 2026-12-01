<?php

namespace App\Models;

use App\Enums\PartOfSpeech;
use App\Support\Arabic;
use Database\Factories\WordFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

#[Fillable([
    'word_group_id', 'arabic', 'root', 'part_of_speech',
    'transliteration_bn', 'transliteration_en', 'meaning_bn', 'meaning_en',
    'quran_frequency', 'audio_path', 'is_published', 'notes',
])]
class Word extends Model
{
    /** @use HasFactory<WordFactory> */
    use HasFactory;

    protected function casts(): array
    {
        return [
            'part_of_speech' => PartOfSpeech::class,
            'is_published' => 'boolean',
            'quran_frequency' => 'integer',
            'position' => 'integer',
        ];
    }

    protected static function booted(): void
    {
        static::saving(function (Word $word) {
            $word->arabic_plain = Arabic::plain($word->arabic);

            // New word in a group, or moved to another group → append at the end of that group.
            if ($word->word_group_id && ($word->isDirty('word_group_id') || ! $word->exists)) {
                $word->position = (int) static::where('word_group_id', $word->word_group_id)->max('position') + 1;
            }
        });
    }

    /** @return BelongsTo<WordGroup, $this> */
    public function group(): BelongsTo
    {
        return $this->belongsTo(WordGroup::class, 'word_group_id');
    }

    /** @return HasMany<WordExample, $this> */
    public function examples(): HasMany
    {
        return $this->hasMany(WordExample::class)->orderBy('sort_order');
    }

    /**
     * The single example used for now (the first one).
     *
     * @return HasOne<WordExample, $this>
     */
    public function example(): HasOne
    {
        return $this->hasOne(WordExample::class)->oldestOfMany('sort_order');
    }
}
