<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Role;
use App\Models\User;
use Firebase\JWT\JWK;
use Firebase\JWT\JWT;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

class AuthController extends Controller
{
    public function firebaseLogin(Request $request): JsonResponse
    {
        $request->validate(['id_token' => 'required|string']);

        try {
            $claims = $this->verifyFirebaseToken($request->id_token);
        } catch (\Throwable $e) {
            return response()->json(['message' => 'Token Firebase tidak valid'], 401);
        }

        $email = strtolower(trim($claims->email ?? ''));
        $adminEmails = array_filter(array_map(
            static fn (string $value): string => strtolower(trim($value)),
            explode(',', (string) config('pam.admin_emails', ''))
        ));
        $isConfiguredAdmin = $email !== ''
            && ($claims->email_verified ?? false) === true
            && in_array($email, $adminEmails, true);
        $role = Role::firstOrCreate([
            'name' => $isConfiguredAdmin ? 'admin' : 'customer',
        ]);

        $user = User::where('firebase_uid', $claims->sub)->first()
            ?? User::where('email', $claims->email ?? null)->first();

        if (! $user) {
            $user = User::create([
                'role_id' => $role->id,
                'firebase_uid' => $claims->sub,
                'name' => $claims->name ?? explode('@', $claims->email ?? 'user')[0],
                'email' => $email !== '' ? $email : null,
                'photo_url' => $claims->picture ?? null,
            ]);
        } elseif (! $user->firebase_uid) {
            $user->update(['firebase_uid' => $claims->sub]);
        }

        if ($isConfiguredAdmin && $user->role_id !== $role->id) {
            $user->update(['role_id' => $role->id]);
        }

        return response()->json([
            'token' => $user->createToken('mobile')->plainTextToken,
            'user' => $user->load('role'),
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Berhasil logout']);
    }

    private function verifyFirebaseToken(string $idToken): object
    {
        $projectId = config('firebase.project_id');

        $jwks = Cache::remember('firebase_jwks', 3600, fn () => Http::get(
            'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com'
        )->json());

        $claims = JWT::decode($idToken, JWK::parseKeySet($jwks));

        if ($claims->aud !== $projectId
            || $claims->iss !== 'https://securetoken.google.com/'.$projectId
            || empty($claims->sub)) {
            throw new \Exception('Klaim token tidak cocok');
        }

        return $claims;
    }
}
