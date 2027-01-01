<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\Review\ReviewController;

/*
|--------------------------------------------------------------------------
| F14 - Ulasan & Rating Produk Routes
| Pemilik: Jundhy (feat/produk-katalog)
| Role: Pelanggan
|--------------------------------------------------------------------------
*/

Route::get('products/{product}/reviews', [ReviewController::class, 'index']);
Route::middleware('auth:sanctum')->post('products/{product}/reviews', [ReviewController::class, 'store']);
