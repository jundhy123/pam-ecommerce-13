<?php

namespace App\Http\Resources\OrderHistory;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderHistoryResource extends JsonResource
{
    /** Urutan tahap pesanan dari awal sampai selesai. */
    private const STEPS = [
        'Menunggu Pembayaran',
        'Menunggu Verifikasi',
        'Diproses',
        'Dikirim',
        'Selesai',
    ];

    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'status' => $this->status,
            'courier' => $this->courier,
            'shipping_address' => $this->shipping_address,
            'subtotal' => $this->subtotal,
            'shipping_cost' => $this->shipping_cost,
            'total' => $this->total,
            'tracking_number' => $this->tracking_number,
            'pay_before' => $this->pay_before,
            'created_at' => $this->created_at,
            'can_confirm' => $this->status === 'Dikirim',
            'timeline' => $this->timeline(),
            'items' => $this->whenLoaded('items', fn () => $this->items->map(fn ($item) => [
                'product_id' => $item->product_id,
                'product_name' => $item->product_name,
                'quantity' => $item->qty,
                'price' => $item->price,
                'subtotal' => $item->price * $item->qty,
            ])),
            'payment' => $this->whenLoaded('payments', function () {
                $payment = $this->payments->sortByDesc('id')->first();

                return $payment ? [
                    'bank_name' => $payment->bank_name,
                    'sender_name' => $payment->sender_name,
                    'status' => $payment->status,
                    'note' => $payment->note,
                ] : null;
            }),
        ];
    }

    /** Linimasa: tahap yang sudah dilewati dan tahap yang sedang berjalan. */
    private function timeline(): array
    {
        if ($this->status === 'Dibatalkan') {
            return [['status' => 'Dibatalkan', 'done' => true, 'current' => true]];
        }

        $currentIndex = array_search($this->status, self::STEPS, true);

        return collect(self::STEPS)->map(fn ($step, $index) => [
            'status' => $step,
            'done' => $currentIndex !== false && $index <= $currentIndex,
            'current' => $index === $currentIndex,
        ])->all();
    }
}