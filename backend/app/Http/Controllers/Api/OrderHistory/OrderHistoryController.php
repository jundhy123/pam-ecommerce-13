<?php

namespace App\Http\Controllers\Api\OrderHistory;

use App\Http\Controllers\Controller;
use App\Models\Order;
use Illuminate\Http\Request;

class OrderHistoryController extends Controller
{
    public function index(Request $request)
    {
        return Order::where('user_id', $request->user()->id)
            ->with(['items', 'payments', 'statusHistories'])
            ->latest()->paginate(15);
    }

    public function show(Request $request, int $order)
    {
        return Order::where('user_id', $request->user()->id)
            ->with(['items', 'payments', 'statusHistories'])->findOrFail($order);
    }

    public function confirmReceived(Request $request, int $order)
    {
        $order = Order::where('user_id', $request->user()->id)->findOrFail($order);
        abort_unless($order->status === Order::SHIPPED, 422, 'Pesanan belum dikirim.');
        $order->update(['status' => Order::DONE]);
        $order->statusHistories()->create(['status' => Order::DONE, 'note' => 'Dikonfirmasi diterima pelanggan']);

        return response()->json($order->load('statusHistories'));
    }
}
