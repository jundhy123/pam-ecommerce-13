<?php

use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| F16 - Dashboard Penjualan Routes
| Pemilik: Margareth Chintia Sipahutar (feat/pesanan-laporan)
| Role: Admin
|--------------------------------------------------------------------------
*/

use App\Http\Controllers\Api\Dashboard\DashboardController;

Route::middleware(['auth:sanctum', 'role:admin'])->prefix('admin/dashboard')->group(function () {
    Route::get('/summary', [DashboardController::class, 'summary']);
    Route::get('/sales-report', [DashboardController::class, 'salesReport']);
});
