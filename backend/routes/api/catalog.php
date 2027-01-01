<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\Catalog\CatalogController;

/*
|--------------------------------------------------------------------------
| F05 & F06 - Katalog, Pencarian & Detail Produk Routes
| Pemilik: Jundhy (feat/produk-katalog)
| Role: Pelanggan
|--------------------------------------------------------------------------
*/

Route::get('catalog/products', [CatalogController::class, 'index']);
Route::get('catalog/products/{product}', [CatalogController::class, 'show']);
