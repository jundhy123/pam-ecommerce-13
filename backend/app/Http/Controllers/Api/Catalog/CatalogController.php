<?php

namespace App\Http\Controllers\Api\Catalog;

use App\Http\Controllers\Controller;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class CatalogController extends Controller
{
    public function index(Request $request)
    {
        $filters = $request->validate([
            'search' => 'nullable|string|max:150',
            'category_id' => 'nullable|integer|exists:categories,id',
            'min_price' => 'nullable|integer|min:0',
            'max_price' => 'nullable|integer|min:0',
            'size' => 'nullable|string|max:30',
            'color' => 'nullable|string|max:60',
            'sort' => 'nullable|in:latest,cheapest,bestselling',
        ]);

        $query = Product::with('category')->withAvg('reviews', 'rating');
        if (!empty($filters['search'])) {
            $query->where('name', 'like', '%' . $filters['search'] . '%');
        }
        foreach (['category_id', 'size', 'color'] as $field) {
            if (isset($filters[$field])) {
                $query->where($field, $filters[$field]);
            }
        }
        if (isset($filters['min_price'])) {
            $query->where('price', '>=', $filters['min_price']);
        }
        if (isset($filters['max_price'])) {
            $query->where('price', '<=', $filters['max_price']);
        }

        switch ($filters['sort'] ?? 'latest') {
            case 'cheapest':
                $query->orderBy('price')->orderByDesc('id');
                break;
            case 'bestselling':
                $query->select('products.*')->withAvg('reviews', 'rating')
                    ->selectSub(
                        DB::table('order_items')
                            ->join('orders', 'orders.id', '=', 'order_items.order_id')
                            ->whereColumn('order_items.product_id', 'products.id')
                            ->where('orders.status', 'Selesai')
                            ->selectRaw('COALESCE(SUM(order_items.qty), 0)'),
                        'units_sold'
                    )->orderByDesc('units_sold')->orderByDesc('id');
                break;
            default:
                $query->latest()->orderByDesc('id');
        }

        return response()->json($query->paginate(20)->withQueryString());
    }

    public function show(Product $product)
    {
        return response()->json(
            $product->load(['category', 'reviews'])->loadAvg('reviews', 'rating')
        );
    }
}
