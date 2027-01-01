<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\Product; // milik Jundhy: butuh kolom id, name, price, stock
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class OrderController extends Controller
{
    // F08 - Checkout
    public function store(Request $request)
    {
        $data = $request->validate([
            'items' => 'required|array|min:1',
            'items.*.product_id' => 'required|integer|exists:products,id',
            'items.*.qty' => 'required|integer|min:1',
            'courier' => ['required', Rule::in(array_keys(Order::COURIERS))],
            'shipping_address' => 'required|string|max:500',
        ]);

        // gabungkan product_id yang dobel
        $wanted = collect($data['items'])
            ->groupBy('product_id')
            ->map(fn ($rows) => $rows->sum('qty'));

        $order = DB::transaction(function () use ($data, $wanted, $request) {
            // kunci baris produk (urut id agar tidak deadlock)
            $products = Product::whereIn('id', $wanted->keys()->sort()->values())
                ->lockForUpdate()->get()->keyBy('id');

            $subtotal = 0;
            foreach ($wanted as $id => $qty) {
                $p = $products[$id];
                if ($p->stock < $qty) {
                    throw ValidationException::withMessages([
                        'items' => "Stok {$p->name} tidak cukup (sisa {$p->stock}).",
                    ]);
                }
                $subtotal += $p->price * $qty; // harga dari server
            }

            $shipping = Order::COURIERS[$data['courier']];

            $order = Order::create([
                'user_id' => $request->user()->id,
                'shipping_address' => $data['shipping_address'],
                'courier' => $data['courier'],
                'subtotal' => $subtotal,
                'shipping_cost' => $shipping,
                'total' => $subtotal + $shipping,
                'status' => Order::WAITING_PAYMENT,
                'pay_before' => now()->addDay(),
            ]);
            $order->statusHistories()->create(['status' => Order::WAITING_PAYMENT, 'note' => 'Pesanan dibuat']);

            foreach ($wanted as $id => $qty) {
                $p = $products[$id];
                $order->items()->create([
                    'product_id' => $id,
                    'product_name' => $p->name,
                    'price' => $p->price,
                    'qty' => $qty,
                ]);
                $p->decrement('stock', $qty);
            }

            return $order;
        });

        return response()->json($order->load('items'), 201);
    }
}
