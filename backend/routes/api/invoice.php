<?php

use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| F15 - Unduh Invoice PDF Routes
| Pemilik: Margareth Chintia Sipahutar (feat/pesanan-laporan)
| Role: Pelanggan
|--------------------------------------------------------------------------
*/

use App\Http\Controllers\Api\Invoice\InvoiceController;

Route::middleware('auth:sanctum')->get('/orders/{order}/invoice', [InvoiceController::class, 'downloadPdf']);
