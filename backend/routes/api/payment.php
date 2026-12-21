<?php

use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| F09 & F10 - Pembayaran & Verifikasi Pembayaran Routes
| Pemilik: Rouli Sibarani (feat/belanja-pembayaran)
| Role: Pelanggan (F09), Admin (F10)
|--------------------------------------------------------------------------
*/

// Route::middleware(['auth:sanctum'])->group(function () {
//     // F09: Upload bukti pembayaran oleh Pelanggan
//     Route::post('/orders/{id}/payments', [PaymentController::class, 'store']);
//
//     // F10: Verifikasi pembayaran oleh Admin
//     Route::middleware(['role:admin'])->group(function () {
//         Route::put('/payments/{id}/verify', [PaymentVerificationController::class, 'verify']);
//     });
// });
