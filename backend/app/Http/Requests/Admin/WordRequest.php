<?php

namespace App\Http\Requests\Admin;

use App\Enums\PartOfSpeech;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class WordRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        // The example block is optional, but once any of its main fields is filled, the core ones become required.
        $exampleRequired = 'required_with:example.surah_number,example.ayah_number,example.word_form,example.ayah_arabic';

        return [
            'word_group_id' => ['nullable', 'integer', 'exists:word_groups,id'],
            'arabic' => ['required', 'string', 'max:100'],
            'root' => ['nullable', 'string', 'max:50'],
            'part_of_speech' => ['nullable', Rule::enum(PartOfSpeech::class)],
            'transliteration_bn' => ['required', 'string', 'max:100'],
            'transliteration_en' => ['required', 'string', 'max:100'],
            'meaning_bn' => ['required', 'string', 'max:255'],
            'meaning_en' => ['required', 'string', 'max:255'],
            'quran_frequency' => ['nullable', 'integer', 'min:0', 'max:100000'],
            'is_published' => ['boolean'],
            'notes' => ['nullable', 'string', 'max:5000'],

            'example.surah_number' => ['nullable', $exampleRequired, 'integer', 'between:1,114'],
            'example.ayah_number' => ['nullable', $exampleRequired, 'integer', 'between:1,286'],
            'example.word_form' => ['nullable', $exampleRequired, 'string', 'max:100'],
            'example.ayah_arabic' => ['nullable', $exampleRequired, 'string', 'max:5000'],
            'example.translation_bn' => ['nullable', 'string', 'max:5000'],
            'example.translation_bn_source' => ['nullable', 'string', 'max:255'],
            'example.translation_en' => ['nullable', 'string', 'max:5000'],
            'example.translation_en_source' => ['nullable', 'string', 'max:255'],
        ];
    }

    public function attributes(): array
    {
        return [
            'example.surah_number' => 'surah number',
            'example.ayah_number' => 'ayah number',
            'example.word_form' => 'word form in ayah',
            'example.ayah_arabic' => 'ayah Arabic text',
        ];
    }

    protected function prepareForValidation(): void
    {
        $this->merge(['is_published' => $this->boolean('is_published')]);
    }

    /** Word fields only. */
    public function wordData(): array
    {
        return collect($this->validated())->except('example')->all();
    }

    /** Example fields, or null when the example block was left empty. */
    public function exampleData(): ?array
    {
        $example = $this->validated()['example'] ?? [];

        return filled($example['surah_number'] ?? null) ? $example : null;
    }
}
