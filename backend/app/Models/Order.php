<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    // Nama status HARUS sama dengan yang dipakai Margareth (F11/F12)
    const WAITING_PAYMENT = 'Menunggu Pembayaran';
    const WAITING_VERIFY  = 'Menunggu Verifikasi';
    const PROCESSING      = 'Diproses';
    const SHIPPED         = 'Dikirim';
    const DONE            = 'Selesai';
    const CANCELLED       = 'Dibatalkan';

    // Tarif tetap (flat) per kurir. Konfirmasi ke dosen.
    const COURIERS = ['JNE' => 15000, 'J&T' => 18000, 'SiCepat' => 16000];

    protected $fillable = [
        'user_id', 'shipping_address', 'courier', 'subtotal',
        'shipping_cost', 'total', 'status', 'pay_before', 'tracking_number',
    ];

    protected $casts = ['pay_before' => 'datetime'];

    public function user() { return $this->belongsTo(User::class); }
    public function items() { return $this->hasMany(OrderItem::class); }
    public function payments() { return $this->hasMany(Payment::class); }
    public function statusHistories() { return $this->hasMany(OrderStatusHistory::class)->oldest(); }
}
