<?php

namespace App\Services\OrderManagement;

use App\Models\Order;
use App\Models\Product;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class OrderManagementService
{
    /** Perpindahan status yang diizinkan untuk Admin. */
    private const TRANSITIONS = [
        'Menunggu Pembayaran' => ['Dibatalkan'],
        'Menunggu Verifikasi' => ['Diproses', 'Dibatalkan'],
        'Diproses' => ['Dikirim', 'Dibatalkan'],
        'Dikirim' => ['Selesai'],
    ];

    public function list(?string $status, int $perPage = 15): LengthAwarePaginator
    {
        return Order::with(['user', 'items'])
            ->when($status, fn ($query) => $query->where('status', $status))
            ->latest()
            ->paginate($perPage);
    }

    public function find(int $id): Order
    {
        return Order::with(['user', 'items'])->findOrFail($id);
    }

    public function updateStatus(int $id, string $status, ?string $trackingNumber): Order
    {
        return DB::transaction(function () use ($id, $status, $trackingNumber) {
            $order = Order::with('items')->lockForUpdate()->findOrFail($id);

            $allowed = self::TRANSITIONS[$order->status] ?? [];
            if (! in_array($status, $allowed, true)) {
                throw ValidationException::withMessages([
                    'status' => "Status tidak bisa diubah dari {$order->status} ke {$status}.",
                ]);
            }

            if ($status === 'Dibatalkan') {
                foreach ($order->items as $item) {
                    Product::whereKey($item->product_id)->increment('stock', $item->qty);
                }
            }

            if ($status === 'Dikirim') {
                $order->tracking_number = $trackingNumber;
            }

            $order->status = $status;
            $order->save();
            $order->statusHistories()->create([
                'status' => $status,
                'note' => $status === 'Dikirim' ? 'Nomor resi: '.$trackingNumber : null,
            ]);

            return $order->load(['user', 'items']);
        });
    }
}
