@extends('admin.layouts.app')

@section('title', 'Groups')
@section('page_title', 'Groups')
@section('breadcrumb')
    <li class="breadcrumb-item active">Groups</li>
@endsection

@section('content')
    <div class="card">
        <div class="card-header">
            <h3 class="card-title">Drag <i class="fas fa-grip-vertical"></i> to change the order of groups <span id="sort-status" class="ml-2" style="display:none"></span></h3>
            <div class="card-tools">
                <a href="{{ route('admin.groups.create') }}" class="btn btn-primary btn-sm"><i class="fas fa-plus"></i> New group</a>
            </div>
        </div>
        <div class="card-body p-0">
            <table class="table table-hover mb-0">
                <thead>
                    <tr>
                        <th style="width: 40px"></th>
                        <th style="width: 50px">#</th>
                        <th>Title (Bangla)</th>
                        <th>Title (English)</th>
                        <th style="width: 100px">Words</th>
                        <th style="width: 220px"></th>
                    </tr>
                </thead>
                <tbody data-sortable-url="{{ route('admin.groups.reorder') }}">
                    @forelse ($groups as $group)
                        <tr data-id="{{ $group->id }}">
                            <td><i class="fas fa-grip-vertical sortable-handle"></i></td>
                            <td class="row-number">{{ $loop->iteration }}</td>
                            <td class="bangla"><a href="{{ route('admin.groups.show', $group) }}">{{ $group->title_bn }}</a></td>
                            <td>{{ $group->title_en }}</td>
                            <td><span class="badge badge-info">{{ $group->words_count }}</span></td>
                            <td class="text-right">
                                <a href="{{ route('admin.groups.show', $group) }}" class="btn btn-default btn-xs"><i class="fas fa-sort"></i> Order words</a>
                                <a href="{{ route('admin.groups.edit', $group) }}" class="btn btn-default btn-xs"><i class="fas fa-edit"></i></a>
                                <form action="{{ route('admin.groups.destroy', $group) }}" method="POST" class="d-inline"
                                      onsubmit="return confirm('Delete this group? Its {{ $group->words_count }} words will NOT be deleted — they become ungrouped.')">
                                    @csrf @method('DELETE')
                                    <button class="btn btn-danger btn-xs"><i class="fas fa-trash"></i></button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="6" class="text-center text-muted p-4">No groups yet.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
        @if ($ungroupedCount)
            <div class="card-footer">
                <a href="{{ route('admin.words.index', ['group' => 'none']) }}">{{ $ungroupedCount }} word(s) have no group</a>
            </div>
        @endif
    </div>
@endsection

@push('scripts')
    @include('admin.partials.sortable-script')
@endpush
