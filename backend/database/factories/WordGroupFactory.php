<?php

namespace Database\Factories;

use App\Models\WordGroup;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<WordGroup> */
class WordGroupFactory extends Factory
{
    public function definition(): array
    {
        return [
            'title_bn' => 'ধাপ '.fake()->unique()->numberBetween(1, 999),
            'title_en' => 'Step '.fake()->numberBetween(1, 999),
        ];
    }
}
