<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable(['version', 'word_count', 'group_count', 'content_hash', 'payload', 'notes', 'published_by'])]
#[Hidden(['payload'])]
class ContentVersion extends Model
{
    protected function casts(): array
    {
        return [
            'version' => 'integer',
            'word_count' => 'integer',
            'group_count' => 'integer',
        ];
    }

    public static function latestVersion(): ?self
    {
        return static::query()->orderByDesc('version')->first();
    }

    /** @return BelongsTo<User, $this> */
    public function publisher(): BelongsTo
    {
        return $this->belongsTo(User::class, 'published_by');
    }
}
