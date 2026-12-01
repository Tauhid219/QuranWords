<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('word_examples', function (Blueprint $table) {
            $table->id();
            $table->foreignId('word_id')->constrained()->cascadeOnDelete();

            $table->unsignedTinyInteger('surah_number');   // 1–114
            $table->unsignedSmallInteger('ayah_number');   // 1–286
            $table->string('word_form');                   // form as it appears in the ayah, e.g. بِسْمِ

            $table->text('ayah_arabic');
            $table->text('translation_bn')->nullable();
            $table->string('translation_bn_source')->nullable();
            $table->text('translation_en')->nullable();
            $table->string('translation_en_source')->nullable();

            $table->unsignedInteger('sort_order')->default(0);
            $table->timestamps();

            $table->index(['surah_number', 'ayah_number']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('word_examples');
    }
};
