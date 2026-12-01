<?php

namespace App\Models;

use Database\Factories\WordGroupFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable(['title_bn', 'title_en', 'description', 'sort_order'])]
class WordGroup extends Model
{
    /** @use HasFactory<WordGroupFactory> */
    use HasFactory;

    protected static function booted(): void
    {
        static::creating(function (WordGroup $group) {
            if (! $group->sort_order) {
                $group->sort_order = (int) static::max('sort_order') + 1;
            }
        });
    }

    /** @return HasMany<Word, $this> */
    public function words(): HasMany
    {
        return $this->hasMany(Word::class)->orderBy('position');
    }
}
