<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\ContentVersion;
use App\Models\Word;
use App\Services\ContentPublisher;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;
use RuntimeException;

class PublishController extends Controller
{
    public function index(ContentPublisher $publisher): View
    {
        return view('admin.publish.index', [
            'latest' => ContentVersion::latestVersion(),
            'history' => ContentVersion::with('publisher')->orderByDesc('version')->limit(30)->get(),
            'hasChanges' => $publisher->hasUnpublishedChanges(),
            'publishedWordCount' => Word::where('is_published', true)->count(),
            'draftWordCount' => Word::where('is_published', false)->count(),
        ]);
    }

    public function store(Request $request, ContentPublisher $publisher): RedirectResponse
    {
        $notes = $request->validate(['notes' => ['nullable', 'string', 'max:255']])['notes'] ?? null;

        try {
            $version = $publisher->publish($request->user(), $notes);
        } catch (RuntimeException $e) {
            return back()->with('error', $e->getMessage());
        }

        return back()->with('success', "Version {$version->version} published with {$version->word_count} words. Apps will download it on their next sync.");
    }
}
