# Middleware Directory

Folder ini berisi kelas Middleware kustom untuk REST API.

## Placeholder Middleware

1. `CheckRole.php`: Memverifikasi role pengguna (Admin vs Pelanggan).
2. `VerifyFirebaseToken.php`: Memverifikasi Firebase Bearer Token yang dikirimkan oleh Flutter Mobile.

## 📌 Pendaftaran Middleware di Laravel 13

Di Laravel 13, middleware **TIDAK DAFTARKAN** di `app/Http/Kernel.php` (file tersebut sudah tidak ada).
Pendaftaran alias middleware dilakukan di `bootstrap/app.php`:

```php
use App\Http\Middleware\CheckRole;
use App\Http\Middleware\VerifyFirebaseToken;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware) {
        $middleware->alias([
            'role' => CheckRole::class,
            'firebase.auth' => VerifyFirebaseToken::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions) {
        //
    })->create();
```
