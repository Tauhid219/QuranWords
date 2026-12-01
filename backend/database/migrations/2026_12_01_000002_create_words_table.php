<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('words', function (Blueprint $table) {
            $table->id();
            // A word belongs to at most one group; position is its order inside that group.
            $table->foreignId('word_group_id')->nullable()->constrained()->nullOnDelete();
            $table->unsignedInteger('position')->default(0);

            $table->string('arabic');                 // lemma with harakat, e.g. اسْم
            $table->string('arabic_plain')->index();  // auto-generated, harakat stripped (for search)
            $table->string('root')->nullable()->index(); // e.g. س م و
            $table->string('part_of_speech', 20)->nullable(); // noun | verb | particle

            $table->string('transliteration_bn');
            $table->string('transliteration_en');
            $table->string('meaning_bn');
            $table->string('meaning_en');

            $table->unsignedInteger('quran_frequency')->nullable();
            $table->string('audio_path')->nullable();
            $table->boolean('is_published')->default(false)->index();
            $table->text('notes')->nullable(); // internal only, never sent to the app

            $table->timestamps();

            $table->index(['word_group_id', 'position']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('words');
    }
};
