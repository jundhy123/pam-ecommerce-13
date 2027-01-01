<?php

namespace App\Http\Controllers\Api\Dashboard;

use App\Http\Controllers\Controller;
use App\Models\Order;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function summary()
    {
        $bestSellers = DB::table('order_items')
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->whereIn('orders.status', [Order::PROCESSING, Order::SHIPPED, Order::DONE])
            ->select(
                'order_items.product_id',
                'order_items.product_name',
                DB::raw('sum(order_items.qty) as sold')
            )
            ->groupBy('order_items.product_id', 'order_items.product_name')
            ->orderByDesc('sold')
            ->limit(5)
            ->get()
            ->map(fn ($row) => [
                'product_id' => (int) $row->product_id,
                'product_name' => $row->product_name,
                'sold' => (int) $row->sold,
            ]);

        return response()->json([
            'orders_by_status' => Order::select('status', DB::raw('count(*) as total'))
                ->groupBy('status')
                ->pluck('total', 'status')
                ->map(fn ($total) => (int) $total),
            'revenue' => (int) Order::whereIn('status', [Order::PROCESSING, Order::SHIPPED, Order::DONE])->sum('total'),
            'orders_today' => (int) Order::whereDate('created_at', today())->count(),
            'best_sellers' => $bestSellers,
        ]);
    }

    public function salesReport()
    {
        $rows = Order::selectRaw('DATE(created_at) as date, count(*) as orders, sum(total) as revenue')
            ->whereIn('status', [Order::PROCESSING, Order::SHIPPED, Order::DONE])
            ->groupByRaw('DATE(created_at)')
            ->orderByDesc('date')
            ->limit(90)
            ->get()
            ->map(fn ($row) => [
                'date' => (string) $row->date,
                'orders' => (int) $row->orders,
                'revenue' => (int) $row->revenue,
            ]);

        return response()->json($rows);
    }
}
