<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\Category\CategoryController;
/*
|--------------------------------------------------------------------------
| F03 - Kelola Kategori Produk Routes
| Pemilik: Jundhy (feat/produk-katalog)
| Role: Admin
|--------------------------------------------------------------------------
*/

// Placeholder rute REST API Kategori Produk
// Route::middleware(['auth:sanctum', 'role:admin'])->group(function () {
//     Route::apiResource('/categories', CategoryController::class);
// });
Route::apiResource('categories', CategoryController::class);
