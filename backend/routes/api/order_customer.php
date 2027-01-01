<?php

use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| F12 - Riwayat & Lacak Pesanan Routes
| Pemilik: Margareth Chintia Sipahutar (feat/pesanan-laporan)
| Role: Pelanggan
|--------------------------------------------------------------------------
*/

use App\Http\Controllers\Api\OrderHistory\OrderHistoryController;

Route::middleware('auth:sanctum')->prefix('customer')->group(function () {
    Route::get('/orders', [OrderHistoryController::class, 'index']);
    Route::get('/orders/{order}', [OrderHistoryController::class, 'show']);
    Route::post('/orders/{order}/received', [OrderHistoryController::class, 'confirmReceived']);
});
