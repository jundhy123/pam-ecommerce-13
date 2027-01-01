<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\Payment;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PaymentController extends Controller
{
    // F10 - daftar pembayaran yang menunggu verifikasi
    public function index()
    {
        return Payment::with('order.items')
            ->where('status', 'pending')
            ->oldest()->get();
    }

    // F10 - setujui / tolak
    public function update(Request $request, int $id)
    {
        $data = $request->validate([
            'status' => 'required|in:approved,rejected',
            'note' => 'required_if:status,rejected|nullable|string|max:255',
        ]);

        DB::transaction(function () use ($id, $data, $request) {
            $payment = Payment::lockForUpdate()->findOrFail($id);
            abort_unless($payment->status === 'pending', 422,
                'Pembayaran ini sudah diverifikasi.');

            $payment->update([
                'status' => $data['status'],
                'note' => $data['note'] ?? null,
                'verified_by' => $request->user()->id,
            ]);

            if ($data['status'] === 'approved') {
                $payment->order->update(['status' => Order::PROCESSING]);
                $payment->order->statusHistories()->create(['status' => Order::PROCESSING, 'note' => 'Pembayaran disetujui']);
            } else {
                $payment->order->update([
                    'status' => Order::WAITING_PAYMENT,
                    'pay_before' => now()->addDay(),
                ]);
                $payment->order->statusHistories()->create(['status' => Order::WAITING_PAYMENT, 'note' => $data['note'] ?? 'Pembayaran ditolak']);
            }
        });

        return response()->json(['message' => 'Pembayaran diperbarui.']);
    }
}
