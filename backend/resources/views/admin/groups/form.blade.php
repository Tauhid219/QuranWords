@extends('admin.layouts.app')

@php
    $editing = $group->exists;
@endphp

@section('title', $editing ? 'Edit group' : 'New group')
@section('page_title', $editing ? 'Edit group' : 'New group')
@section('breadcrumb')
    <li class="breadcrumb-item"><a href="{{ route('admin.groups.index') }}">Groups</a></li>
    <li class="breadcrumb-item active">{{ $editing ? 'Edit' : 'New' }}</li>
@endsection

@section('content')
    <div class="row">
        <div class="col-lg-6">
            <form method="POST" action="{{ $editing ? route('admin.groups.update', $group) : route('admin.groups.store') }}" class="card card-primary card-outline">
                @csrf
                @if ($editing) @method('PUT') @endif

                <div class="card-body">
                    <div class="form-group">
                        <label for="title_bn">Title (Bangla) <span class="text-danger">*</span></label>
                        <input type="text" id="title_bn" name="title_bn" class="form-control bangla @error('title_bn') is-invalid @enderror"
                               value="{{ old('title_bn', $group->title_bn) }}" placeholder="যেমন: ধাপ ১" required autofocus>
                        @error('title_bn') <span class="invalid-feedback">{{ $message }}</span> @enderror
                    </div>
                    <div class="form-group">
                        <label for="title_en">Title (English)</label>
                        <input type="text" id="title_en" name="title_en" class="form-control @error('title_en') is-invalid @enderror"
                               value="{{ old('title_en', $group->title_en) }}" placeholder="e.g. Step 1">
                        @error('title_en') <span class="invalid-feedback">{{ $message }}</span> @enderror
                    </div>
                    <div class="form-group">
                        <label for="description">Description</label>
                        <textarea id="description" name="description" rows="3" class="form-control bangla @error('description') is-invalid @enderror">{{ old('description', $group->description) }}</textarea>
                        @error('description') <span class="invalid-feedback">{{ $message }}</span> @enderror
                    </div>
                </div>
                <div class="card-footer">
                    <button type="submit" class="btn btn-primary">Save</button>
                    <a href="{{ route('admin.groups.index') }}" class="btn btn-default">Cancel</a>
                </div>
            </form>
        </div>
    </div>
@endsection
