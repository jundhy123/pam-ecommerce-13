<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\Product\ProductController;

/*
|--------------------------------------------------------------------------
| F04 - Kelola Produk Routes
| Pemilik: Jundhy (feat/produk-katalog)
| Role: Admin
|--------------------------------------------------------------------------
*/

Route::apiResource('products', ProductController::class);
