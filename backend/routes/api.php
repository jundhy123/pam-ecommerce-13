<?php

use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    require __DIR__ . '/api/auth.php';
    require __DIR__ . '/api/profile.php';
    require __DIR__ . '/api/category.php';
    require __DIR__ . '/api/product.php';
    require __DIR__ . '/api/catalog.php';
    require __DIR__ . '/api/review.php';
    require __DIR__ . '/api/checkout.php';
    require __DIR__ . '/api/payment.php';
    require __DIR__ . '/api/order_admin.php';
    require __DIR__ . '/api/order_customer.php';
    require __DIR__ . '/api/invoice.php';
    require __DIR__ . '/api/dashboard.php';
    require __DIR__ . '/api/notification.php';
});