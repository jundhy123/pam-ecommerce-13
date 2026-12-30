
<?php

use App\Http\Controllers\Api\AuthController;
use Illuminate\Support\Facades\Route;

// Login menggunakan Firebase
Route::post('/auth/firebase-login', [AuthController::class, 'firebaseLogin']);

// Logout menggunakan token Sanctum
Route::post('/auth/logout', [AuthController::class, 'logout'])
    ->middleware('auth:sanctum');
