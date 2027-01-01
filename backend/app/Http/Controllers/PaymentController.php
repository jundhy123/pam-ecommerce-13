<?php

namespace App\Http\Controllers;

use App\Models\Order;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PaymentController extends Controller
{
    // F09 - Pelanggan upload bukti transfer
    public function store(Request $request, int $id)
    {
        $order = Order::where('user_id', $request->user()->id)->findOrFail($id);

        abort_unless($order->status === Order::WAITING_PAYMENT, 422,
            'Pesanan ini tidak sedang menunggu pembayaran.');
        abort_if(now()->gt($order->pay_before), 422,
            'Batas waktu pembayaran sudah lewat.');

        $data = $request->validate([
            'bank_name' => 'required|string|max:100',
            'sender_name' => 'required|string|max:100',
            'proof' => 'required|image|max:4096',
        ]);

        $path = $request->file('proof')->store('payment-proofs', 'public');

        $payment = DB::transaction(function () use ($order, $data, $path) {
            $payment = $order->payments()->create([
                'bank_name' => $data['bank_name'],
                'sender_name' => $data['sender_name'],
                'proof_path' => $path,
            ]);
            $order->update(['status' => Order::WAITING_VERIFY]);
            $order->statusHistories()->create(['status' => Order::WAITING_VERIFY, 'note' => 'Bukti pembayaran dikirim']);
            return $payment;
        });

        return response()->json($payment, 201);
    }
}
