<?php

use App\Http\Controllers\Api\Invoice\InvoiceController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| F15 - Unduh Invoice PDF Routes
| Pemilik: Margareth Chintia Sipahutar (feat/pesanan-laporan)
| Role: Pelanggan
|--------------------------------------------------------------------------
*/

Route::middleware('auth:sanctum')->prefix('invoices')->group(function () {
    Route::get('/{orderId}', [InvoiceController::class, 'show']);
});