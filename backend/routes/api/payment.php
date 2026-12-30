
<?php

use App\Http\Controllers\Admin\PaymentController as AdminPaymentController;
use App\Http\Controllers\PaymentController;
use Illuminate\Support\Facades\Route;

Route::middleware('auth:sanctum')->group(function () {

    // F09 - Upload bukti pembayaran pelanggan
    Route::post('/orders/{id}/payments', [PaymentController::class, 'store']);

    // F10 - Verifikasi pembayaran oleh admin
    Route::middleware('role:admin')->prefix('admin')->group(function () {
        Route::get('/payments', [AdminPaymentController::class, 'index']);
        Route::patch('/payments/{id}', [AdminPaymentController::class, 'update']);
    });

});
