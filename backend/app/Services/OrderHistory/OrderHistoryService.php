<?php

namespace App\Services\OrderHistory;

use App\Models\Order;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class OrderHistoryService
{
    public function list(int $userId, ?string $status, int $perPage = 10): LengthAwarePaginator
    {
        return Order::with('items')
            ->where('user_id', $userId)
            ->when($status, fn ($query) => $query->where('status', $status))
            ->latest()
            ->paginate($perPage);
    }

    public function find(int $userId, int $id): Order
    {
        return Order::with(['items', 'payments'])
            ->where('user_id', $userId)
            ->findOrFail($id);
    }

    public function confirmReceived(int $userId, int $id): Order
    {
        return DB::transaction(function () use ($userId, $id) {
            $order = Order::where('user_id', $userId)
                ->lockForUpdate()
                ->findOrFail($id);

            if ($order->status !== 'Dikirim') {
                throw ValidationException::withMessages([
                    'status' => 'Pesanan hanya bisa dikonfirmasi saat statusnya Dikirim.',
                ]);
            }

            $order->status = 'Selesai';
            $order->save();

            return $order->load(['items', 'payments']);
        });
    }
}