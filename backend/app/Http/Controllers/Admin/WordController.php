<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\Admin\WordRequest;
use App\Models\Word;
use App\Models\WordGroup;
use App\Support\Arabic;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;

class WordController extends Controller
{
    public function index(Request $request): View
    {
        $search = trim((string) $request->query('q'));
        $groupFilter = $request->query('group'); // '' = all, 'none' = ungrouped, id = that group

        $words = Word::query()
            ->with(['group', 'example'])
            ->when($search !== '', function ($query) use ($search) {
                $plain = Arabic::plain($search);
                $query->where(function ($q) use ($search, $plain) {
                    $q->where('arabic_plain', 'like', "%{$plain}%")
                        ->orWhere('meaning_bn', 'like', "%{$search}%")
                        ->orWhere('meaning_en', 'like', "%{$search}%")
                        ->orWhere('transliteration_bn', 'like', "%{$search}%")
                        ->orWhere('transliteration_en', 'like', "%{$search}%")
                        ->orWhere('root', 'like', "%{$search}%");
                });
            })
            ->when($groupFilter === 'none', fn ($q) => $q->whereNull('word_group_id'))
            ->when(is_numeric($groupFilter), fn ($q) => $q->where('word_group_id', $groupFilter))
            ->latest('id')
            ->paginate(50)
            ->withQueryString();

        $groups = WordGroup::orderBy('sort_order')->get();

        return view('admin.words.index', compact('words', 'groups', 'search', 'groupFilter'));
    }

    public function create(Request $request): View
    {
        $word = new Word(['word_group_id' => $request->query('group'), 'is_published' => true]);

        return view('admin.words.form', $this->formData($word));
    }

    public function store(WordRequest $request): RedirectResponse
    {
        $word = DB::transaction(function () use ($request) {
            $word = Word::create($request->wordData());

            if ($example = $request->exampleData()) {
                $word->examples()->create($example);
            }

            return $word;
        });

        $redirect = $request->boolean('add_another')
            ? redirect()->route('admin.words.create', ['group' => $word->word_group_id])
            : redirect()->route('admin.words.index');

        return $redirect->with('success', "Word \"{$word->arabic}\" saved.");
    }

    public function edit(Word $word): View
    {
        return view('admin.words.form', $this->formData($word->load('example')));
    }

    public function update(WordRequest $request, Word $word): RedirectResponse
    {
        DB::transaction(function () use ($request, $word) {
            $word->update($request->wordData());

            $example = $request->exampleData();
            $existing = $word->example;

            if ($example && $existing) {
                $existing->update($example);
            } elseif ($example) {
                $word->examples()->create($example);
            } elseif ($existing) {
                $existing->delete();
            }
        });

        return redirect()->route('admin.words.index')->with('success', "Word \"{$word->arabic}\" updated.");
    }

    public function destroy(Word $word): RedirectResponse
    {
        $word->delete();

        return back()->with('success', "Word \"{$word->arabic}\" deleted.");
    }

    private function formData(Word $word): array
    {
        return [
            'word' => $word,
            'example' => $word->example,
            'groups' => WordGroup::orderBy('sort_order')->get(),
        ];
    }
}
