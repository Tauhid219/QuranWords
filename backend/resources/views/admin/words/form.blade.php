@extends('admin.layouts.app')

@php
    $editing = $word->exists;
@endphp

@section('title', $editing ? 'Edit word' : 'New word')
@section('page_title', $editing ? 'Edit word' : 'New word')
@section('breadcrumb')
    <li class="breadcrumb-item"><a href="{{ route('admin.words.index') }}">Words</a></li>
    <li class="breadcrumb-item active">{{ $editing ? 'Edit' : 'New' }}</li>
@endsection

@section('content')
    <form method="POST" action="{{ $editing ? route('admin.words.update', $word) : route('admin.words.store') }}">
        @csrf
        @if ($editing) @method('PUT') @endif

        <div class="row">
            {{-- Word --}}
            <div class="col-lg-6">
                <div class="card card-primary card-outline">
                    <div class="card-header"><h3 class="card-title">Word</h3></div>
                    <div class="card-body">
                        <div class="form-row">
                            <div class="form-group col-md-7">
                                <label for="arabic">Arabic (lemma, with harakat) <span class="text-danger">*</span></label>
                                <input type="text" id="arabic" name="arabic" dir="rtl" class="form-control form-control-lg arabic-input @error('arabic') is-invalid @enderror"
                                       value="{{ old('arabic', $word->arabic) }}" placeholder="اسْم" required autofocus>
                                @error('arabic') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                            <div class="form-group col-md-5">
                                <label for="root">Root</label>
                                <input type="text" id="root" name="root" dir="rtl" class="form-control form-control-lg arabic-input @error('root') is-invalid @enderror"
                                       value="{{ old('root', $word->root) }}" placeholder="س م و">
                                @error('root') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group col-md-6">
                                <label for="meaning_bn">Meaning (Bangla) <span class="text-danger">*</span></label>
                                <input type="text" id="meaning_bn" name="meaning_bn" class="form-control bangla @error('meaning_bn') is-invalid @enderror"
                                       value="{{ old('meaning_bn', $word->meaning_bn) }}" placeholder="নাম" required>
                                @error('meaning_bn') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                            <div class="form-group col-md-6">
                                <label for="meaning_en">Meaning (English) <span class="text-danger">*</span></label>
                                <input type="text" id="meaning_en" name="meaning_en" class="form-control @error('meaning_en') is-invalid @enderror"
                                       value="{{ old('meaning_en', $word->meaning_en) }}" placeholder="name" required>
                                @error('meaning_en') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group col-md-6">
                                <label for="transliteration_bn">Transliteration (Bangla) <span class="text-danger">*</span></label>
                                <input type="text" id="transliteration_bn" name="transliteration_bn" class="form-control bangla @error('transliteration_bn') is-invalid @enderror"
                                       value="{{ old('transliteration_bn', $word->transliteration_bn) }}" placeholder="ইসম" required>
                                @error('transliteration_bn') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                            <div class="form-group col-md-6">
                                <label for="transliteration_en">Transliteration (English) <span class="text-danger">*</span></label>
                                <input type="text" id="transliteration_en" name="transliteration_en" class="form-control @error('transliteration_en') is-invalid @enderror"
                                       value="{{ old('transliteration_en', $word->transliteration_en) }}" placeholder="ism" required>
                                @error('transliteration_en') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group col-md-4">
                                <label for="part_of_speech">Type</label>
                                <select id="part_of_speech" name="part_of_speech" class="form-control @error('part_of_speech') is-invalid @enderror">
                                    <option value="">—</option>
                                    @foreach (\App\Enums\PartOfSpeech::cases() as $pos)
                                        <option value="{{ $pos->value }}" @selected(old('part_of_speech', $word->part_of_speech?->value) === $pos->value)>
                                            {{ $pos->labelBn() }} ({{ $pos->labelEn() }})
                                        </option>
                                    @endforeach
                                </select>
                                @error('part_of_speech') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                            <div class="form-group col-md-4">
                                <label for="quran_frequency">Times in Quran</label>
                                <input type="number" min="0" id="quran_frequency" name="quran_frequency" class="form-control @error('quran_frequency') is-invalid @enderror"
                                       value="{{ old('quran_frequency', $word->quran_frequency) }}">
                                @error('quran_frequency') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                            <div class="form-group col-md-4">
                                <label for="word_group_id">Group</label>
                                <select id="word_group_id" name="word_group_id" class="form-control bangla @error('word_group_id') is-invalid @enderror">
                                    <option value="">— No group —</option>
                                    @foreach ($groups as $g)
                                        <option value="{{ $g->id }}" @selected((string) old('word_group_id', $word->word_group_id) === (string) $g->id)>{{ $g->title_bn }}</option>
                                    @endforeach
                                </select>
                                @error('word_group_id') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                        </div>

                        <div class="form-group">
                            <label for="notes">Internal notes <small class="text-muted">(not shown in the app)</small></label>
                            <textarea id="notes" name="notes" rows="2" class="form-control bangla">{{ old('notes', $word->notes) }}</textarea>
                        </div>

                        <div class="custom-control custom-switch">
                            <input type="hidden" name="is_published" value="0">
                            <input type="checkbox" class="custom-control-input" id="is_published" name="is_published" value="1"
                                   @checked(old('is_published', $word->is_published))>
                            <label class="custom-control-label" for="is_published">Published (will be sent to the app)</label>
                        </div>
                    </div>
                </div>
            </div>

            {{-- Example ayah --}}
            <div class="col-lg-6">
                <div class="card card-success card-outline">
                    <div class="card-header"><h3 class="card-title">Example ayah <small class="text-muted">(optional)</small></h3></div>
                    <div class="card-body">
                        <div class="form-row">
                            <div class="form-group col-4">
                                <label for="ex_surah">Surah</label>
                                <input type="number" min="1" max="114" id="ex_surah" name="example[surah_number]" class="form-control @error('example.surah_number') is-invalid @enderror"
                                       value="{{ old('example.surah_number', $example?->surah_number) }}">
                                @error('example.surah_number') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                            <div class="form-group col-4">
                                <label for="ex_ayah">Ayah</label>
                                <input type="number" min="1" max="286" id="ex_ayah" name="example[ayah_number]" class="form-control @error('example.ayah_number') is-invalid @enderror"
                                       value="{{ old('example.ayah_number', $example?->ayah_number) }}">
                                @error('example.ayah_number') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                            <div class="form-group col-4">
                                <label for="ex_form">Form in ayah</label>
                                <input type="text" id="ex_form" name="example[word_form]" dir="rtl" class="form-control arabic-input @error('example.word_form') is-invalid @enderror"
                                       value="{{ old('example.word_form', $example?->word_form) }}" placeholder="بِسْمِ">
                                @error('example.word_form') <span class="invalid-feedback">{{ $message }}</span> @enderror
                            </div>
                        </div>

                        <div class="form-group">
                            <label for="ex_arabic">Ayah (Arabic)</label>
                            <textarea id="ex_arabic" name="example[ayah_arabic]" rows="3" dir="rtl" class="form-control arabic-input @error('example.ayah_arabic') is-invalid @enderror">{{ old('example.ayah_arabic', $example?->ayah_arabic) }}</textarea>
                            @error('example.ayah_arabic') <span class="invalid-feedback">{{ $message }}</span> @enderror
                        </div>

                        <div class="form-group">
                            <label for="ex_bn">Translation (Bangla)</label>
                            <textarea id="ex_bn" name="example[translation_bn]" rows="2" class="form-control bangla">{{ old('example.translation_bn', $example?->translation_bn) }}</textarea>
                            <input type="text" name="example[translation_bn_source]" class="form-control form-control-sm mt-1"
                                   value="{{ old('example.translation_bn_source', $example?->translation_bn_source) }}" placeholder="Source of Bangla translation">
                        </div>

                        <div class="form-group mb-0">
                            <label for="ex_en">Translation (English)</label>
                            <textarea id="ex_en" name="example[translation_en]" rows="2" class="form-control">{{ old('example.translation_en', $example?->translation_en) }}</textarea>
                            <input type="text" name="example[translation_en_source]" class="form-control form-control-sm mt-1"
                                   value="{{ old('example.translation_en_source', $example?->translation_en_source) }}" placeholder="Source of English translation">
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="mb-4">
            <button type="submit" class="btn btn-primary"><i class="fas fa-save"></i> Save</button>
            @unless ($editing)
                <button type="submit" name="add_another" value="1" class="btn btn-success"><i class="fas fa-plus"></i> Save &amp; add another</button>
            @endunless
            <a href="{{ route('admin.words.index') }}" class="btn btn-default">Cancel</a>
        </div>
    </form>
@endsection
