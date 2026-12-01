<?php

namespace Tests\Feature;

use App\Models\Word;
use App\Models\WordGroup;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
use Tests\TestCase;

class ImportWordsTest extends TestCase
{
    use RefreshDatabase;

    private const HEADERS = [
        'ক্রম', 'গ্রুপ (group)', 'আরবি (arabic)', 'বাংলা উচ্চারণ (transliteration_bn)', 'ইংরেজি উচ্চারণ (transliteration_en)',
        'বাংলা অর্থ (meaning_bn)', 'ইংরেজি অর্থ (meaning_en)', 'মূল ধাতু (root)', 'শব্দের ধরন (part_of_speech)',
        'সূরা (example_surah)', 'আয়াত (example_ayah)', 'আয়াতে শব্দের রূপ (example_word_form)', 'আয়াতের আরবি (example_ayah_arabic)',
        'মূল লাইন', 'নোট (notes)',
    ];

    private function sheet(array $rows): string
    {
        $book = new Spreadsheet;
        $book->getActiveSheet()->fromArray([self::HEADERS, ...$rows], null, 'A1', true);
        $path = tempnam(sys_get_temp_dir(), 'qw').'.xlsx';
        (new Xlsx($book))->save($path);
        $this->beforeApplicationDestroyed(fn () => @unlink($path));

        return $path;
    }

    private function row(int $n, string $group, string $ar, string $bnMeaning, array $extra = []): array
    {
        return array_replace(
            [$n, $group, $ar, 'উচ্চারণ', 'translit', $bnMeaning, 'meaning', null, 'noun', null, null, null, null, 'original line', 'note'],
            $extra,
        );
    }

    public function test_imports_words_as_drafts_into_groups_in_row_order(): void
    {
        $file = $this->sheet([
            $this->row(1, 'দিন ১', 'هَذَا', 'এটা'),
            $this->row(2, 'দিন ১', 'ذَلِكَ', 'ওটা'),
            $this->row(3, 'দিন ২', 'رَبّ', 'রব', [9 => 1, 10 => 2, 11 => 'رَبِّ', 12 => 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ']),
            [null, null, null, null, null, null, null, null, null, null, null, null, null, null, null], // blank row
        ]);

        $this->artisan('words:import', ['file' => $file])->assertSuccessful();

        $this->assertSame(3, Word::count());
        $this->assertSame(0, Word::where('is_published', true)->count());
        $this->assertSame(['দিন ১', 'দিন ২'], WordGroup::orderBy('sort_order')->pluck('title_bn')->all());

        $day1 = WordGroup::where('title_bn', 'দিন ১')->first();
        $this->assertSame(['هَذَا', 'ذَلِكَ'], $day1->words->pluck('arabic')->all());
        $this->assertSame('note', Word::first()->notes);
        $this->assertSame('رَبِّ', Word::where('arabic', 'رَبّ')->first()->example->word_form);
    }

    public function test_reimporting_skips_existing_words_and_publish_flag_works(): void
    {
        $file = $this->sheet([$this->row(1, 'দিন ১', 'هَذَا', 'এটা')]);
        $this->artisan('words:import', ['file' => $file])->assertSuccessful();

        $file2 = $this->sheet([$this->row(1, 'দিন ১', 'هَذَا', 'এটা'), $this->row(2, 'দিন ১', 'تِلْكَ', 'ওটা')]);
        $this->artisan('words:import', ['file' => $file2, '--publish' => true])
            ->expectsOutputToContain('Skipped')
            ->assertSuccessful();

        $this->assertSame(2, Word::count());
        $this->assertSame(1, WordGroup::count());
        $this->assertTrue(Word::where('arabic', 'تِلْكَ')->first()->is_published);
    }

    public function test_invalid_row_aborts_whole_import(): void
    {
        $file = $this->sheet([
            $this->row(1, 'দিন ১', 'هَذَا', 'এটা'),
            $this->row(2, 'দিন ১', 'ﺑَﻌْدَ', 'পরে'),          // presentation-form letters
            $this->row(3, 'দিন ১', 'مِن', 'থেকে', [8 => 'adverb']), // bad part of speech
        ]);

        $this->artisan('words:import', ['file' => $file])
            ->expectsOutputToContain('Row 3')
            ->expectsOutputToContain('Row 4')
            ->assertFailed();

        $this->assertSame(0, Word::count());
        $this->assertSame(0, WordGroup::count());
    }

    public function test_dry_run_saves_nothing(): void
    {
        $file = $this->sheet([$this->row(1, 'দিন ১', 'هَذَا', 'এটা')]);

        $this->artisan('words:import', ['file' => $file, '--dry-run' => true])
            ->expectsOutputToContain('Would import 1')
            ->assertSuccessful();

        $this->assertSame(0, Word::count());
        $this->assertSame(0, WordGroup::count());
    }
}
