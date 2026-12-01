<?php

namespace App\Console\Commands;

use App\Models\ContentVersion;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\File;

/**
 * Writes the latest published snapshot into the Flutter app's assets, so a fresh
 * install has content even before its first sync (fully offline first launch).
 */
class ExportContent extends Command
{
    protected $signature = 'content:export {path? : Target file (default: ../flutter_app/assets/content/content.json)}';

    protected $description = 'Export the latest published content version as the app\'s bundled content.json';

    public function handle(): int
    {
        $latest = ContentVersion::latestVersion();

        if (! $latest) {
            $this->error('Nothing has been published yet. Publish from the admin panel first.');

            return self::FAILURE;
        }

        $path = $this->argument('path') ?? base_path('../flutter_app/assets/content/content.json');

        File::ensureDirectoryExists(dirname($path));
        File::put($path, $latest->payload);

        $this->info("Exported v{$latest->version} ({$latest->word_count} words) to {$path}");

        return self::SUCCESS;
    }
}
