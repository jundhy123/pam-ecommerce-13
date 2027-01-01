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

Route::get('products', [ProductController::class, 'index']);
Route::get('products/{product}', [ProductController::class, 'show']);
Route::middleware(['auth:sanctum', 'role:admin'])->apiResource('products', ProductController::class)
    ->except(['index', 'show']);
