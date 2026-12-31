<?php

use App\Http\Controllers\Api\OrderManagement\OrderManagementController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| F11 - Kelola Status Pesanan Routes
| Pemilik: Margareth Chintia Sipahutar (feat/pesanan-laporan)
| Role: Admin
|--------------------------------------------------------------------------
*/

Route::middleware(['auth:sanctum', 'role:admin'])->prefix('admin')->group(function () {
    Route::get('/orders', [OrderManagementController::class, 'index']);
    Route::get('/orders/{id}', [OrderManagementController::class, 'show']);
    Route::put('/orders/{id}/status', [OrderManagementController::class, 'updateStatus']);
});