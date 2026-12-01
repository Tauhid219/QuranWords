<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ContentVersion;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

/**
 * Public, read-only endpoints the mobile app uses to sync content.
 */
class ContentController extends Controller
{
    /** Cheap check: which version is the latest? (version 0 = nothing published yet) */
    public function version(): JsonResponse
    {
        $latest = ContentVersion::latestVersion();

        return response()->json([
            'version' => $latest?->version ?? 0,
            'published_at' => $latest?->created_at?->toIso8601String(),
            'word_count' => $latest?->word_count ?? 0,
            'group_count' => $latest?->group_count ?? 0,
        ]);
    }

    /** Full snapshot of the latest version. */
    public function show(): Response|JsonResponse
    {
        $latest = ContentVersion::latestVersion();

        if (! $latest) {
            return response()->json(['message' => 'No content has been published yet.'], 404);
        }

        return response($latest->payload, 200, [
            'Content-Type' => 'application/json; charset=utf-8',
            'ETag' => '"v'.$latest->version.'"',
        ]);
    }
}
