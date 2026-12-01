<?php

namespace Database\Factories;

use App\Models\Word;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<Word> */
class WordFactory extends Factory
{
    public function definition(): array
    {
        return [
            'arabic' => 'اسْم',
            'root' => 'س م و',
            'part_of_speech' => 'noun',
            'transliteration_bn' => 'ইসম',
            'transliteration_en' => 'ism',
            'meaning_bn' => 'নাম',
            'meaning_en' => 'name',
            'quran_frequency' => 39,
        ];
    }
}
