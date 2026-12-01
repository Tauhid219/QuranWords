@extends('admin.layouts.app')

@section('title', $group->title_bn)
@section('page_title')
    <span class="bangla">{{ $group->title_bn }}</span>
    @if ($group->title_en) <small class="text-muted">{{ $group->title_en }}</small> @endif
@endsection
@section('breadcrumb')
    <li class="breadcrumb-item"><a href="{{ route('admin.groups.index') }}">Groups</a></li>
    <li class="breadcrumb-item active">{{ $group->title_bn }}</li>
@endsection

@section('content')
    <div class="card">
        <div class="card-header">
            <h3 class="card-title">{{ $group->words->count() }} words — drag <i class="fas fa-grip-vertical"></i> to reorder <span id="sort-status" class="ml-2" style="display:none"></span></h3>
            <div class="card-tools">
                <a href="{{ route('admin.words.create', ['group' => $group->id]) }}" class="btn btn-primary btn-sm"><i class="fas fa-plus"></i> Add word to this group</a>
                <a href="{{ route('admin.groups.edit', $group) }}" class="btn btn-default btn-sm"><i class="fas fa-edit"></i> Edit group</a>
            </div>
        </div>
        <div class="card-body p-0">
            <table class="table table-hover mb-0">
                <thead>
                    <tr>
                        <th style="width: 40px"></th>
                        <th style="width: 50px">#</th>
                        <th>Word</th>
                        <th>Meaning</th>
                        <th>Transliteration</th>
                        <th style="width: 90px">Status</th>
                        <th style="width: 60px"></th>
                    </tr>
                </thead>
                <tbody data-sortable-url="{{ route('admin.groups.words.reorder', $group) }}">
                    @forelse ($group->words as $word)
                        <tr data-id="{{ $word->id }}">
                            <td class="align-middle"><i class="fas fa-grip-vertical sortable-handle"></i></td>
                            <td class="align-middle row-number">{{ $loop->iteration }}</td>
                            <td class="arabic align-middle" style="font-size: 1.4rem">{{ $word->arabic }}</td>
                            <td class="align-middle"><span class="bangla">{{ $word->meaning_bn }}</span><br><small class="text-muted">{{ $word->meaning_en }}</small></td>
                            <td class="align-middle"><span class="bangla">{{ $word->transliteration_bn }}</span> / {{ $word->transliteration_en }}</td>
                            <td class="align-middle">
                                @if ($word->is_published)
                                    <span class="badge badge-success">Published</span>
                                @else
                                    <span class="badge badge-secondary">Draft</span>
                                @endif
                            </td>
                            <td class="align-middle text-right">
                                <a href="{{ route('admin.words.edit', $word) }}" class="btn btn-default btn-xs"><i class="fas fa-edit"></i></a>
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="7" class="text-center text-muted p-4">No words in this group yet.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
@endsection

@push('scripts')
    @include('admin.partials.sortable-script')
@endpush
