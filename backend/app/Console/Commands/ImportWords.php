<?php

namespace App\Console\Commands;

use App\Enums\PartOfSpeech;
use App\Models\Word;
use App\Models\WordGroup;
use App\Support\Arabic;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;
use PhpOffice\PhpSpreadsheet\IOFactory;

/**
 * Imports words from an Excel/CSV sheet.
 *
 * Row 1 holds the headers; each header names its field in parentheses, e.g.
 * "আরবি (arabic)". Columns without a known key are ignored, so a sheet may keep
 * reference columns (like the original document line) next to the data.
 *
 * Words are imported as drafts (not published) unless --publish is given.
 * A row whose Arabic + Bangla meaning already exists is skipped, so the same
 * sheet can be imported again after adding rows.
 */
class ImportWords extends Command
{
    protected $signature = 'words:import
        {file : .xlsx or .csv file}
        {--sheet= : Sheet name (default: first sheet)}
        {--publish : Mark imported words as published}
        {--dry-run : Validate and show what would happen, without saving}';

    protected $description = 'Import words (with optional group and example) from an Excel/CSV sheet';

    public const KEYS = [
        'group', 'arabic', 'transliteration_bn', 'transliteration_en', 'meaning_bn', 'meaning_en',
        'root', 'part_of_speech', 'quran_frequency', 'notes',
        'example_surah', 'example_ayah', 'example_word_form', 'example_ayah_arabic',
        'example_translation_bn', 'example_translation_bn_source',
        'example_translation_en', 'example_translation_en_source',
    ];

    public function handle(): int
    {
        $file = $this->argument('file');
        if (! is_file($file)) {
            $this->error("File not found: {$file}");

            return self::FAILURE;
        }

        $book = IOFactory::load($file);
        $sheet = $this->option('sheet') ? $book->getSheetByName($this->option('sheet')) : $book->getSheet(0);
        if (! $sheet) {
            $this->error('Sheet not found: '.$this->option('sheet'));

            return self::FAILURE;
        }

        $rows = $sheet->toArray(null, true, false, false);
        $columns = $this->mapHeaders(array_shift($rows) ?? []);

        foreach (['arabic', 'meaning_bn'] as $required) {
            if (! in_array($required, $columns, true)) {
                $this->error("Missing required column \"({$required})\" in the header row.");

                return self::FAILURE;
            }
        }

        // Parse + validate everything first; save nothing if any row is invalid.
        $records = [];
        $errors = [];
        foreach ($rows as $i => $row) {
            $rowNumber = $i + 2;
            $data = [];
            foreach ($columns as $index => $key) {
                if ($key !== null) {
                    $data[$key] = $this->clean($row[$index] ?? null);
                }
            }
            if (collect($data)->filter(fn ($v) => $v !== null)->isEmpty()) {
                continue; // blank row
            }

            $validator = Validator::make($data, $this->rules());
            if ($validator->fails()) {
                foreach ($validator->errors()->all() as $message) {
                    $errors[] = "Row {$rowNumber}: {$message}";
                }

                continue;
            }
            $records[] = ['row' => $rowNumber, 'data' => $data];
        }

        if ($errors) {
            $this->error('Nothing was imported. Fix these rows first:');
            foreach ($errors as $e) {
                $this->line("  • {$e}");
            }

            return self::FAILURE;
        }

        $dryRun = (bool) $this->option('dry-run');
        $created = 0;
        $skipped = [];
        $newGroups = [];

        $run = function () use ($records, &$created, &$skipped, &$newGroups, $dryRun) {
            foreach ($records as ['row' => $rowNumber, 'data' => $d]) {
                $exists = Word::where('arabic_plain', Arabic::plain($d['arabic']))
                    ->where('meaning_bn', $d['meaning_bn'])
                    ->exists();
                if ($exists) {
                    $skipped[] = "Row {$rowNumber}: {$d['arabic']} ({$d['meaning_bn']}) already exists";

                    continue;
                }

                $groupId = null;
                if (filled($d['group'] ?? null)) {
                    $group = WordGroup::where('title_bn', $d['group'])->first();
                    if (! $group) {
                        $newGroups[$d['group']] = true;
                        $group = $dryRun ? null : WordGroup::create(['title_bn' => $d['group']]);
                    }
                    $groupId = $group?->id;
                }

                $created++;
                if ($dryRun) {
                    continue;
                }

                $word = Word::create([
                    'word_group_id' => $groupId,
                    'arabic' => $d['arabic'],
                    'root' => $d['root'] ?? null,
                    'part_of_speech' => $d['part_of_speech'] ?? null,
                    'transliteration_bn' => $d['transliteration_bn'],
                    'transliteration_en' => $d['transliteration_en'],
                    'meaning_bn' => $d['meaning_bn'],
                    'meaning_en' => $d['meaning_en'],
                    'quran_frequency' => $d['quran_frequency'] ?? null,
                    'notes' => $d['notes'] ?? null,
                    'is_published' => (bool) $this->option('publish'),
                ]);

                if (filled($d['example_surah'] ?? null)) {
                    $word->examples()->create([
                        'surah_number' => $d['example_surah'],
                        'ayah_number' => $d['example_ayah'],
                        'word_form' => $d['example_word_form'],
                        'ayah_arabic' => $d['example_ayah_arabic'],
                        'translation_bn' => $d['example_translation_bn'] ?? null,
                        'translation_bn_source' => $d['example_translation_bn_source'] ?? null,
                        'translation_en' => $d['example_translation_en'] ?? null,
                        'translation_en_source' => $d['example_translation_en_source'] ?? null,
                    ]);
                }
            }
        };

        $dryRun ? $run() : DB::transaction($run);

        $verb = $dryRun ? 'Would import' : 'Imported';
        $this->info("{$verb} {$created} word(s)".($this->option('publish') ? ' as published' : ' as drafts').'.');
        if ($newGroups) {
            $this->line(($dryRun ? 'Would create' : 'Created').' '.count($newGroups).' group(s): '.implode(', ', array_keys($newGroups)));
        }
        foreach ($skipped as $s) {
            $this->warn("Skipped — {$s}");
        }

        return self::SUCCESS;
    }

    /** @return array<int, string|null> column index => field key */
    private function mapHeaders(array $headers): array
    {
        return array_map(function ($header) {
            $header = trim((string) $header);
            $key = preg_match('/\(([a-z_]+)\)\s*$/', $header, $m) ? $m[1] : $header;

            return in_array($key, self::KEYS, true) ? $key : null;
        }, $headers);
    }

    private function clean(mixed $value): mixed
    {
        if (is_string($value)) {
            $value = trim(preg_replace('/\s+/u', ' ', $value));

            return $value === '' ? null : $value;
        }

        return $value;
    }

    private function rules(): array
    {
        $example = 'required_with:example_surah';

        return [
            'group' => ['nullable', 'string', 'max:255'],
            'arabic' => ['required', 'string', 'max:100', function ($attr, $value, $fail) {
                // Presentation forms / Persian letters look right but break search and matching.
                if (preg_match('/[\x{FB50}-\x{FDFF}\x{FE70}-\x{FEFF}\x{06CC}\x{06A9}]/u', $value)) {
                    $fail('The arabic field contains non-standard Arabic letters (presentation forms or Persian ی/ک).');
                }
            }],
            'transliteration_bn' => ['required', 'string', 'max:100'],
            'transliteration_en' => ['required', 'string', 'max:100'],
            'meaning_bn' => ['required', 'string', 'max:255'],
            'meaning_en' => ['required', 'string', 'max:255'],
            'root' => ['nullable', 'string', 'max:50'],
            'part_of_speech' => ['nullable', Rule::enum(PartOfSpeech::class)],
            'quran_frequency' => ['nullable', 'integer', 'min:0'],
            'notes' => ['nullable', 'string', 'max:5000'],
            'example_surah' => ['nullable', 'integer', 'between:1,114'],
            'example_ayah' => ['nullable', $example, 'integer', 'between:1,286'],
            'example_word_form' => ['nullable', $example, 'string', 'max:100'],
            'example_ayah_arabic' => ['nullable', $example, 'string', 'max:5000'],
            'example_translation_bn' => ['nullable', 'string', 'max:5000'],
            'example_translation_bn_source' => ['nullable', 'string', 'max:255'],
            'example_translation_en' => ['nullable', 'string', 'max:5000'],
            'example_translation_en_source' => ['nullable', 'string', 'max:255'],
        ];
    }
}
