<?php

namespace App\Services\Dashboard;

use App\Models\Order;
use Illuminate\Support\Facades\DB;

class DashboardService
{
    private const ALL_STATUSES = [
        'Menunggu Pembayaran',
        'Menunggu Verifikasi',
        'Diproses',
        'Dikirim',
        'Selesai',
        'Dibatalkan',
    ];

    /** Pesanan dengan status ini dihitung sebagai penjualan (pembayaran sudah diverifikasi). */
    private const SALES_STATUSES = ['Diproses', 'Dikirim', 'Selesai'];

    public function summary(): array
    {
        return [
            'orders_per_status' => $this->ordersPerStatus(),
            'total_orders' => Order::count(),
            'total_revenue' => (int) Order::whereIn('status', self::SALES_STATUSES)->sum('total'),
            'best_sellers' => $this->bestSellers(),
        ];
    }

    private function ordersPerStatus(): array
    {
        $counts = Order::select('status', DB::raw('COUNT(*) as total'))
            ->groupBy('status')
            ->pluck('total', 'status');

        return collect(self::ALL_STATUSES)->map(fn ($status) => [
            'status' => $status,
            'count' => (int) ($counts[$status] ?? 0),
        ])->all();
    }

    private function bestSellers(int $limit = 5): array
    {
        return DB::table('order_items')
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->whereIn('orders.status', self::SALES_STATUSES)
            ->select(
                'order_items.product_id',
                'order_items.product_name',
                DB::raw('SUM(order_items.qty) as total_sold')
            )
            ->groupBy('order_items.product_id', 'order_items.product_name')
            ->orderByDesc('total_sold')
            ->limit($limit)
            ->get()
            ->map(fn ($row) => [
                'product_id' => $row->product_id,
                'product_name' => $row->product_name,
                'total_sold' => (int) $row->total_sold,
            ])
            ->all();
    }
}