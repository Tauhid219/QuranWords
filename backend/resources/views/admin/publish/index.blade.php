@extends('admin.layouts.app')

@section('title', 'Publish')
@section('page_title', 'Publish to app')
@section('breadcrumb')
    <li class="breadcrumb-item active">Publish</li>
@endsection

@section('content')
    <div class="row">
        <div class="col-lg-5">
            <div class="card {{ $hasChanges ? 'card-warning' : 'card-success' }} card-outline">
                <div class="card-header"><h3 class="card-title">Current status</h3></div>
                <div class="card-body">
                    <p class="mb-2">
                        Live version in the app:
                        <strong>{{ $latest ? 'v'.$latest->version : 'nothing published yet' }}</strong>
                        @if ($latest)
                            <small class="text-muted">({{ $latest->word_count }} words, {{ $latest->created_at->format('d M Y, h:i A') }})</small>
                        @endif
                    </p>
                    <p class="mb-3">
                        Words marked published now: <strong>{{ $publishedWordCount }}</strong>
                        @if ($draftWordCount)
                            <small class="text-muted">· {{ $draftWordCount }} draft(s) will not be sent</small>
                        @endif
                    </p>

                    @if ($hasChanges)
                        <div class="alert alert-warning py-2"><i class="fas fa-exclamation-circle"></i> There are changes the app does not have yet.</div>
                    @else
                        <div class="alert alert-success py-2"><i class="fas fa-check-circle"></i> The app is up to date.</div>
                    @endif

                    <form method="POST" action="{{ route('admin.publish.store') }}">
                        @csrf
                        <div class="form-group">
                            <label for="notes">Note for this version <small class="text-muted">(optional, internal)</small></label>
                            <input type="text" id="notes" name="notes" maxlength="255" class="form-control bangla" placeholder="e.g. ধাপ ১-এর ২০টি শব্দ যোগ">
                        </div>
                        <button type="submit" class="btn btn-primary" @disabled(! $hasChanges)
                                onclick="return confirm('Publish a new version to the app?')">
                            <i class="fas fa-cloud-upload-alt"></i> Publish new version
                        </button>
                    </form>
                </div>
            </div>
        </div>

        <div class="col-lg-7">
            <div class="card">
                <div class="card-header"><h3 class="card-title">History</h3></div>
                <div class="card-body p-0">
                    <table class="table table-sm mb-0">
                        <thead>
                            <tr><th>Version</th><th>Words</th><th>Groups</th><th>Published</th><th>By</th><th>Note</th></tr>
                        </thead>
                        <tbody>
                            @forelse ($history as $v)
                                <tr>
                                    <td><span class="badge badge-primary">v{{ $v->version }}</span></td>
                                    <td>{{ $v->word_count }}</td>
                                    <td>{{ $v->group_count }}</td>
                                    <td>{{ $v->created_at->format('d M Y, h:i A') }}</td>
                                    <td>{{ $v->publisher?->name ?? '—' }}</td>
                                    <td class="bangla">{{ $v->notes }}</td>
                                </tr>
                            @empty
                                <tr><td colspan="6" class="text-center text-muted p-3">Nothing published yet.</td></tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
@endsection
