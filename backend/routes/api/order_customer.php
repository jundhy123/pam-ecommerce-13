<?php

use App\Http\Controllers\Api\OrderHistory\OrderHistoryController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| F12 - Riwayat & Lacak Pesanan Routes
| Pemilik: Margareth Chintia Sipahutar (feat/pesanan-laporan)
| Role: Pelanggan
|--------------------------------------------------------------------------
*/

Route::middleware('auth:sanctum')->prefix('orders')->group(function () {
    Route::get('/', [OrderHistoryController::class, 'index']);
    Route::get('/{id}', [OrderHistoryController::class, 'show']);
    Route::post('/{id}/confirm', [OrderHistoryController::class, 'confirmReceived']);
});