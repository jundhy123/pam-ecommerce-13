<?php

namespace App\Http\Controllers\Api\Review;

use App\Http\Controllers\Controller;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ReviewController extends Controller
{
    public function index(Product $product)
    {
        return response()->json($product->reviews()->with('user:id,name')->latest()->paginate(20));
    }

    public function store(Request $request, Product $product)
    {
        $userId = $request->user()?->id;
        if (!$userId) {
            return response()->json(['message' => 'Pengguna belum dikenali.'], 401);
        }

        $data = $request->validate([
            'rating' => 'required|integer|min:1|max:5',
            'comment' => 'required|string|max:3000',
        ]);

        $eligible = DB::table('order_items')
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->where('orders.user_id', $userId)
            ->where('orders.status', 'Selesai')
            ->where('order_items.product_id', $product->id)
            ->exists();

        if (!$eligible) {
            return response()->json(['message' => 'Ulasan tersedia setelah pesanan selesai.'], 422);
        }
        if ($product->reviews()->where('user_id', $userId)->exists()) {
            return response()->json(['message' => 'Produk ini sudah kamu ulas.'], 409);
        }

        $review = $product->reviews()->create($data + ['user_id' => $userId]);
        return response()->json($review->load('user:id,name'), 201);
    }
}
