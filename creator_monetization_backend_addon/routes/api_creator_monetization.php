<?php

use App\Http\Controllers\Api\CreatorMonetizationController;
use Illuminate\Support\Facades\Route;

Route::prefix('creator-monetization')->group(function (): void {
    Route::get('/eligibility', [CreatorMonetizationController::class, 'eligibility']);
    Route::post('/apply', [CreatorMonetizationController::class, 'apply']);
    Route::get('/dashboard', [CreatorMonetizationController::class, 'dashboard']);
    Route::get('/transactions', [CreatorMonetizationController::class, 'transactions']);
    Route::post('/support', [CreatorMonetizationController::class, 'support']);
    Route::post('/premium-content', [CreatorMonetizationController::class, 'premiumContent']);
    Route::post('/withdrawals', [CreatorMonetizationController::class, 'withdrawal']);
});
