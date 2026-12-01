@extends('admin.layouts.app')

@section('title', 'Words')
@section('page_title', 'Words')
@section('breadcrumb')
    <li class="breadcrumb-item active">Words</li>
@endsection

@section('content')
    <div class="card">
        <div class="card-header">
            <form method="GET" action="{{ route('admin.words.index') }}" class="form-inline">
                <input type="search" name="q" value="{{ $search }}" class="form-control form-control-sm mr-2 mb-1" style="min-width: 260px"
                       placeholder="Search Arabic, meaning, root…">
                <select name="group" class="form-control form-control-sm mr-2 mb-1" onchange="this.form.submit()">
                    <option value="">All groups</option>
                    <option value="none" @selected($groupFilter === 'none')>— No group —</option>
                    @foreach ($groups as $g)
                        <option value="{{ $g->id }}" @selected((string) $groupFilter === (string) $g->id)>{{ $g->title_bn }}</option>
                    @endforeach
                </select>
                <button class="btn btn-default btn-sm mb-1"><i class="fas fa-search"></i> Search</button>
                @if ($search !== '' || $groupFilter)
                    <a href="{{ route('admin.words.index') }}" class="btn btn-link btn-sm mb-1">Clear</a>
                @endif
            </form>
            <div class="card-tools">
                <a href="{{ route('admin.words.create') }}" class="btn btn-primary btn-sm"><i class="fas fa-plus"></i> New word</a>
            </div>
        </div>

        <div class="card-body p-0 table-responsive">
            <table class="table table-hover mb-0">
                <thead>
                    <tr>
                        <th>Word</th>
                        <th>Meaning</th>
                        <th>Transliteration</th>
                        <th>Root / Type</th>
                        <th>Example</th>
                        <th>Group</th>
                        <th>Status</th>
                        <th style="width: 90px"></th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($words as $word)
                        <tr>
                            <td class="arabic align-middle" style="font-size: 1.4rem">{{ $word->arabic }}</td>
                            <td class="align-middle"><span class="bangla">{{ $word->meaning_bn }}</span><br><small class="text-muted">{{ $word->meaning_en }}</small></td>
                            <td class="align-middle"><span class="bangla">{{ $word->transliteration_bn }}</span><br><small class="text-muted">{{ $word->transliteration_en }}</small></td>
                            <td class="align-middle">
                                <span class="arabic" style="font-size: 1.1rem; line-height: 1.5">{{ $word->root }}</span><br>
                                <small class="text-muted bangla">{{ $word->part_of_speech?->labelBn() }}</small>
                            </td>
                            <td class="align-middle">
                                @if ($word->example)
                                    <span class="badge badge-light">{{ $word->example->surah_number }}:{{ $word->example->ayah_number }}</span>
                                @else
                                    <span class="badge badge-warning">none</span>
                                @endif
                            </td>
                            <td class="align-middle bangla">
                                @if ($word->group)
                                    <a href="{{ route('admin.groups.show', $word->group) }}">{{ $word->group->title_bn }}</a>
                                @else
                                    <span class="text-muted">—</span>
                                @endif
                            </td>
                            <td class="align-middle">
                                @if ($word->is_published)
                                    <span class="badge badge-success">Published</span>
                                @else
                                    <span class="badge badge-secondary">Draft</span>
                                @endif
                            </td>
                            <td class="align-middle text-right">
                                <a href="{{ route('admin.words.edit', $word) }}" class="btn btn-default btn-xs"><i class="fas fa-edit"></i></a>
                                <form action="{{ route('admin.words.destroy', $word) }}" method="POST" class="d-inline"
                                      onsubmit="return confirm('Delete this word and its example?')">
                                    @csrf @method('DELETE')
                                    <button class="btn btn-danger btn-xs"><i class="fas fa-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="8" class="text-center text-muted p-4">No words found.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>

        @if ($words->hasPages())
            <div class="card-footer clearfix">
                {{ $words->links('pagination::bootstrap-4') }}
            </div>
        @endif
    </div>
@endsection
