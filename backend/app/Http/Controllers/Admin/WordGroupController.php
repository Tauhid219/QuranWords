<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\Admin\WordGroupRequest;
use App\Models\Word;
use App\Models\WordGroup;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;

class WordGroupController extends Controller
{
    public function index(): View
    {
        $groups = WordGroup::withCount('words')->orderBy('sort_order')->get();
        $ungroupedCount = Word::whereNull('word_group_id')->count();

        return view('admin.groups.index', compact('groups', 'ungroupedCount'));
    }

    public function create(): View
    {
        return view('admin.groups.form', ['group' => new WordGroup]);
    }

    public function store(WordGroupRequest $request): RedirectResponse
    {
        $group = WordGroup::create($request->validated());

        return redirect()->route('admin.groups.show', $group)->with('success', 'Group created.');
    }

    /** Words of a group, in order — drag to reorder. */
    public function show(WordGroup $group): View
    {
        $group->load('words');

        return view('admin.groups.show', compact('group'));
    }

    public function edit(WordGroup $group): View
    {
        return view('admin.groups.form', compact('group'));
    }

    public function update(WordGroupRequest $request, WordGroup $group): RedirectResponse
    {
        $group->update($request->validated());

        return redirect()->route('admin.groups.index')->with('success', 'Group updated.');
    }

    /** Deleting a group never deletes words; they just become "ungrouped". */
    public function destroy(WordGroup $group): RedirectResponse
    {
        $group->delete();

        return redirect()->route('admin.groups.index')->with('success', 'Group deleted. Its words are now ungrouped.');
    }

    public function reorder(Request $request): JsonResponse
    {
        $ids = $request->validate(['ids' => ['required', 'array'], 'ids.*' => ['integer']])['ids'];

        DB::transaction(function () use ($ids) {
            foreach ($ids as $index => $id) {
                WordGroup::whereKey($id)->update(['sort_order' => $index + 1]);
            }
        });

        return response()->json(['ok' => true]);
    }

    public function reorderWords(Request $request, WordGroup $group): JsonResponse
    {
        $ids = $request->validate(['ids' => ['required', 'array'], 'ids.*' => ['integer']])['ids'];

        DB::transaction(function () use ($ids, $group) {
            foreach ($ids as $index => $id) {
                // Scoped to this group so a stray id cannot move another group's word.
                Word::whereKey($id)->where('word_group_id', $group->id)->update(['position' => $index + 1]);
            }
        });

        return response()->json(['ok' => true]);
    }
}
