<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Word;
use App\Models\WordGroup;
use Illuminate\View\View;

class DashboardController extends Controller
{
    public function __invoke(): View
    {
        return view('admin.dashboard', [
            'wordCount' => Word::count(),
            'publishedCount' => Word::where('is_published', true)->count(),
            'ungroupedCount' => Word::whereNull('word_group_id')->count(),
            'groupCount' => WordGroup::count(),
        ]);
    }
}
