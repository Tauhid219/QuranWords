<?php

use App\Http\Controllers\Api\ContentController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->middleware('throttle:60,1')->group(function () {
    Route::get('content/version', [ContentController::class, 'version']);
    Route::get('content', [ContentController::class, 'show']);
});
