<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'surah_number', 'ayah_number', 'word_form', 'ayah_arabic',
    'translation_bn', 'translation_bn_source', 'translation_en', 'translation_en_source', 'sort_order',
])]
class WordExample extends Model
{
    protected function casts(): array
    {
        return [
            'surah_number' => 'integer',
            'ayah_number' => 'integer',
            'sort_order' => 'integer',
        ];
    }

    /** @return BelongsTo<Word, $this> */
    public function word(): BelongsTo
    {
        return $this->belongsTo(Word::class);
    }
}
