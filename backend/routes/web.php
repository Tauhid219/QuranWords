<?php

use App\Http\Controllers\Admin\AuthController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\PublishController;
use App\Http\Controllers\Admin\WordController;
use App\Http\Controllers\Admin\WordGroupController;
use Illuminate\Support\Facades\Route;

Route::redirect('/', '/admin');

Route::prefix('admin')->name('admin.')->group(function () {
    Route::middleware('guest')->group(function () {
        Route::get('login', [AuthController::class, 'showLogin'])->name('login');
        Route::post('login', [AuthController::class, 'login'])
            ->middleware('throttle:5,1')
            ->name('login.attempt');
    });

    Route::middleware('auth')->group(function () {
        Route::get('/', DashboardController::class)->name('dashboard');
        Route::post('logout', [AuthController::class, 'logout'])->name('logout');

        Route::post('groups/reorder', [WordGroupController::class, 'reorder'])->name('groups.reorder');
        Route::post('groups/{group}/words/reorder', [WordGroupController::class, 'reorderWords'])->name('groups.words.reorder');
        Route::resource('groups', WordGroupController::class);

        Route::resource('words', WordController::class)->except('show');

        Route::get('publish', [PublishController::class, 'index'])->name('publish.index');
        Route::post('publish', [PublishController::class, 'store'])->name('publish.store');
    });
});
