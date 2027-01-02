<?php

namespace App\Services\Invoice;

use App\Models\Order;
use App\Models\User;
use Illuminate\Validation\ValidationException;

class InvoiceService
{
    /** Invoice hanya tersedia setelah pembayaran diverifikasi. */
    private const INVOICE_STATUSES = ['Diproses', 'Dikirim', 'Selesai'];

    public function build(User $user, int $orderId): array
    {
        $order = Order::with(['items', 'payments'])
            ->where('user_id', $user->id)
            ->findOrFail($orderId);

        if (! in_array($order->status, self::INVOICE_STATUSES, true)) {
            throw ValidationException::withMessages([
                'status' => 'Invoice hanya tersedia setelah pembayaran diverifikasi.',
            ]);
        }

        $payment = $order->payments->sortByDesc('id')->first();

        return [
            'invoice_number' => 'INV-' . $order->created_at->format('Ymd') . '-' . str_pad((string) $order->id, 5, '0', STR_PAD_LEFT),
            'order_id' => $order->id,
            'order_date' => $order->created_at->toDateTimeString(),
            'status' => $order->status,
            'customer' => [
                'name' => $user->name,
                'email' => $user->email,
            ],
            'shipping' => [
                'address' => $order->shipping_address,
                'courier' => $order->courier,
                'tracking_number' => $order->tracking_number,
            ],
            'items' => $order->items->map(fn ($item) => [
                'product_name' => $item->product_name,
                'quantity' => $item->qty,
                'price' => $item->price,
                'subtotal' => $item->price * $item->qty,
            ])->values()->all(),
            'subtotal' => $order->subtotal,
            'shipping_cost' => $order->shipping_cost,
            'total' => $order->total,
            'payment' => $payment ? [
                'bank_name' => $payment->bank_name,
                'sender_name' => $payment->sender_name,
                'status' => $payment->status,
            ] : null,
        ];
    }
}