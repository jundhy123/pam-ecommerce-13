<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Address;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AddressController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        return response()->json(
            $request->user()->addresses()->orderByDesc('is_default')->get()
        );
    }

    public function store(Request $request): JsonResponse
    {
        $data = $this->validated($request);
        $user = $request->user();

        if (! empty($data['is_default']) || $user->addresses()->count() === 0) {
            $user->addresses()->update(['is_default' => false]);
            $data['is_default'] = true;
        }

        return response()->json($user->addresses()->create($data), 201);
    }

    public function show(Request $request, Address $address): JsonResponse
    {
        $this->authorizeOwner($request, $address);

        return response()->json($address);
    }

    public function update(Request $request, Address $address): JsonResponse
    {
        $this->authorizeOwner($request, $address);
        $data = $this->validated($request, true);

        if (! empty($data['is_default'])) {
            $request->user()->addresses()->update(['is_default' => false]);
        }

        $address->update($data);

        return response()->json($address->fresh());
    }

    public function destroy(Request $request, Address $address): JsonResponse
    {
        $this->authorizeOwner($request, $address);
        $address->delete();

        return response()->json(['message' => 'Alamat dihapus']);
    }

    private function authorizeOwner(Request $request, Address $address): void
    {
        abort_if($address->user_id !== $request->user()->id, 403, 'Bukan alamat Anda');
    }

    private function validated(Request $request, bool $partial = false): array
    {
        $required = $partial ? 'sometimes|required' : 'required';

        return $request->validate([
            'recipient_name' => "$required|string|max:255",
            'phone' => "$required|string|max:20",
            'full_address' => "$required|string",
            'latitude' => 'nullable|numeric|between:-90,90',
            'longitude' => 'nullable|numeric|between:-180,180',
            'is_default' => 'sometimes|boolean',
        ]);
    }
}