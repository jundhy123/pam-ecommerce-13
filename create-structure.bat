@echo off
REM ==============================================================================
REM Script Pembuat Kerangka Folder Monorepo Tugas Besar PAM Kelompok 13
REM Studi Kasus I: Aplikasi E-Commerce (Flutter + REST API Laravel 13 + MySQL)
REM ==============================================================================

echo [1/5] Membuat struktur folder Backend (Laravel 13)...

md "backend\app\Http\Controllers\Api\Auth" 2>nul
md "backend\app\Http\Controllers\Api\Profile" 2>nul
md "backend\app\Http\Controllers\Api\Address" 2>nul
md "backend\app\Http\Controllers\Api\Category" 2>nul
md "backend\app\Http\Controllers\Api\Product" 2>nul
md "backend\app\Http\Controllers\Api\Catalog" 2>nul
md "backend\app\Http\Controllers\Api\Review" 2>nul
md "backend\app\Http\Controllers\Api\Cart" 2>nul
md "backend\app\Http\Controllers\Api\Checkout" 2>nul
md "backend\app\Http\Controllers\Api\Payment" 2>nul
md "backend\app\Http\Controllers\Api\PaymentVerification" 2>nul
md "backend\app\Http\Controllers\Api\OrderManagement" 2>nul
md "backend\app\Http\Controllers\Api\OrderHistory" 2>nul
md "backend\app\Http\Controllers\Api\Invoice" 2>nul
md "backend\app\Http\Controllers\Api\Dashboard" 2>nul
md "backend\app\Http\Controllers\Api\Notification" 2>nul

md "backend\app\Http\Requests\Auth" 2>nul
md "backend\app\Http\Requests\Profile" 2>nul
md "backend\app\Http\Requests\Address" 2>nul
md "backend\app\Http\Requests\Category" 2>nul
md "backend\app\Http\Requests\Product" 2>nul
md "backend\app\Http\Requests\Catalog" 2>nul
md "backend\app\Http\Requests\Review" 2>nul
md "backend\app\Http\Requests\Cart" 2>nul
md "backend\app\Http\Requests\Checkout" 2>nul
md "backend\app\Http\Requests\Payment" 2>nul
md "backend\app\Http\Requests\PaymentVerification" 2>nul
md "backend\app\Http\Requests\OrderManagement" 2>nul
md "backend\app\Http\Requests\OrderHistory" 2>nul
md "backend\app\Http\Requests\Invoice" 2>nul
md "backend\app\Http\Requests\Dashboard" 2>nul
md "backend\app\Http\Requests\Notification" 2>nul

md "backend\app\Http\Resources\Auth" 2>nul
md "backend\app\Http\Resources\Profile" 2>nul
md "backend\app\Http\Resources\Address" 2>nul
md "backend\app\Http\Resources\Category" 2>nul
md "backend\app\Http\Resources\Product" 2>nul
md "backend\app\Http\Resources\Catalog" 2>nul
md "backend\app\Http\Resources\Review" 2>nul
md "backend\app\Http\Resources\Cart" 2>nul
md "backend\app\Http\Resources\Checkout" 2>nul
md "backend\app\Http\Resources\Payment" 2>nul
md "backend\app\Http\Resources\PaymentVerification" 2>nul
md "backend\app\Http\Resources\OrderManagement" 2>nul
md "backend\app\Http\Resources\OrderHistory" 2>nul
md "backend\app\Http\Resources\Invoice" 2>nul
md "backend\app\Http\Resources\Dashboard" 2>nul
md "backend\app\Http\Resources\Notification" 2>nul

md "backend\app\Services\Auth" 2>nul
md "backend\app\Services\Profile" 2>nul
md "backend\app\Services\Address" 2>nul
md "backend\app\Services\Category" 2>nul
md "backend\app\Services\Product" 2>nul
md "backend\app\Services\Catalog" 2>nul
md "backend\app\Services\Review" 2>nul
md "backend\app\Services\Cart" 2>nul
md "backend\app\Services\Checkout" 2>nul
md "backend\app\Services\Payment" 2>nul
md "backend\app\Services\PaymentVerification" 2>nul
md "backend\app\Services\OrderManagement" 2>nul
md "backend\app\Services\OrderHistory" 2>nul
md "backend\app\Services\Invoice" 2>nul
md "backend\app\Services\Dashboard" 2>nul
md "backend\app\Services\Notification" 2>nul

md "backend\app\Models" 2>nul
md "backend\app\Http\Middleware" 2>nul
md "backend\bootstrap" 2>nul
md "backend\routes\api" 2>nul
md "backend\database\migrations" 2>nul
md "backend\database\seeders" 2>nul
md "backend\database\factories" 2>nul

echo [2/5] Membuat struktur folder Mobile (Flutter Feature-First)...

md "mobile\assets\images" 2>nul
md "mobile\assets\icons" 2>nul

md "mobile\lib\core\api" 2>nul
md "mobile\lib\core\config" 2>nul
md "mobile\lib\core\theme" 2>nul
md "mobile\lib\core\utils" 2>nul
md "mobile\lib\core\widgets" 2>nul
md "mobile\lib\core\storage" 2>nul
md "mobile\lib\core\router" 2>nul

md "mobile\lib\shared" 2>nul

for %%F in (auth profile_address category product catalog product_detail review cart checkout payment payment_verification order_management order_history invoice dashboard notification) do (
    md "mobile\lib\features\%%F\data\models" 2>nul
    md "mobile\lib\features\%%F\data\repositories" 2>nul
    md "mobile\lib\features\%%F\data\datasources" 2>nul
    md "mobile\lib\features\%%F\presentation\pages\admin" 2>nul
    md "mobile\lib\features\%%F\presentation\pages\customer" 2>nul
    md "mobile\lib\features\%%F\presentation\widgets" 2>nul
    md "mobile\test\features\%%F" 2>nul
)

echo [3/5] Membuat struktur folder Database & Docs...

md "database\schema" 2>nul
md "database\seed" 2>nul
md "database\export" 2>nul

md "docs\laporan" 2>nul
md "docs\api" 2>nul
md "docs\erd" 2>nul
md "docs\traceability" 2>nul
md "docs\screenshots" 2>nul

echo [4/5] Menambahkan penanda .gitkeep untuk folder kosong...

type nul > "mobile\assets\images\.gitkeep"
type nul > "mobile\assets\icons\.gitkeep"
type nul > "mobile\lib\core\api\.gitkeep"
type nul > "mobile\lib\core\config\.gitkeep"
type nul > "mobile\lib\core\theme\.gitkeep"
type nul > "mobile\lib\core\utils\.gitkeep"
type nul > "mobile\lib\core\widgets\.gitkeep"
type nul > "mobile\lib\core\storage\.gitkeep"
type nul > "mobile\lib\core\router\.gitkeep"
type nul > "mobile\lib\shared\.gitkeep"

type nul > "database\schema\.gitkeep"
type nul > "database\seed\.gitkeep"
type nul > "database\export\.gitkeep"

type nul > "docs\laporan\.gitkeep"
type nul > "docs\api\.gitkeep"
type nul > "docs\erd\.gitkeep"
type nul > "docs\screenshots\.gitkeep"

echo [5/5] Selesai! Kerangka folder monorepo PAM Kelompok 13 telah dibuat.
