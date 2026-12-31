<?php

namespace App\Services\OrderManagement;

use App\Models\Order;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class OrderManagementService
{
    /** Perpindahan status yang diizinkan untuk Admin. */
    private const TRANSITIONS = [
        'menunggu_pembayaran' => ['dibatalkan'],
        'menunggu_verifikasi' => ['diproses', 'dibatalkan'],
        'diproses' => ['dikirim', 'dibatalkan'],
        'dikirim' => ['selesai'],
    ];

    public function list(?string $status, int $perPage = 15): LengthAwarePaginator
    {
        return Order::with('user')
            ->when($status, fn ($query) => $query->where('status', $status))
            ->latest()
            ->paginate($perPage);
    }

    public function find(int $id): Order
    {
        return Order::with(['user', 'items.product'])->findOrFail($id);
    }

    public function updateStatus(int $id, string $status, ?string $trackingNumber): Order
    {
        return DB::transaction(function () use ($id, $status, $trackingNumber) {
            $order = Order::with('items.product')->lockForUpdate()->findOrFail($id);

            $allowed = self::TRANSITIONS[$order->status] ?? [];
            if (! in_array($status, $allowed, true)) {
                throw ValidationException::withMessages([
                    'status' => "Status tidak bisa diubah dari {$order->status} ke {$status}.",
                ]);
            }

            if ($status === 'dibatalkan') {
                foreach ($order->items as $item) {
                    $item->product?->increment('stock', $item->quantity);
                }
            }

            if ($status === 'dikirim') {
                $order->tracking_number = $trackingNumber;
            }

            $order->status = $status;
            $order->save();

            return $order->load(['user', 'items.product']);
        });
    }
}