<?php

namespace App\Support;

class Arabic
{
    /**
     * Strip harakat, Quranic annotation marks and tatweel, and normalise
     * alef variants, so that "اسْم", "ٱسْمِ" and "اسم" all match each other.
     */
    public static function plain(?string $text): string
    {
        if ($text === null) {
            return '';
        }

        // Tashkeel (064B–065F), superscript alef (0670), Quranic marks (06D6–06ED), tatweel (0640)
        $text = preg_replace('/[\x{064B}-\x{065F}\x{0670}\x{06D6}-\x{06ED}\x{0640}]/u', '', $text);

        // Alef wasla / hamza / madda variants → bare alef
        $text = str_replace(['ٱ', 'أ', 'إ', 'آ'], 'ا', $text);

        return trim(preg_replace('/\s+/u', ' ', $text));
    }
}
