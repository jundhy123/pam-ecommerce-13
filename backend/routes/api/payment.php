<?php

use App\Http\Controllers\Admin\PaymentController as AdminPaymentController;
use App\Http\Controllers\PaymentController;
use Illuminate\Support\Facades\Route;

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/orders/{id}/payments', [PaymentController::class, 'store']); // F09

    Route::middleware('role:admin')->prefix('admin')->group(function () {
        Route::get('/payments', [AdminPaymentController::class, 'index']);         // F10
        Route::patch('/payments/{id}', [AdminPaymentController::class, 'update']); // F10
    });
});
