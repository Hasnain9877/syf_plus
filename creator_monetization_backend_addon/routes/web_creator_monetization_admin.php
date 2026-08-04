<?php
use App\Http\Controllers\Admin\CreatorMonetizationApplicationController;
use Illuminate\Support\Facades\Route;
Route::middleware(['web','auth'])->prefix('admin/creator-monetization')->name('admin.creator-monetization.')->group(function(){
 Route::get('/applications',[CreatorMonetizationApplicationController::class,'index'])->name('applications');
 Route::patch('/applications/{id}',[CreatorMonetizationApplicationController::class,'update'])->name('applications.update');
});
