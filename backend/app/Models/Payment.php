<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Storage;

class Payment extends Model
{
    protected $fillable = [
        'order_id', 'bank_name', 'sender_name', 'proof_path',
        'status', 'note', 'verified_by',
    ];

    protected $appends = ['proof_url'];

    public function order() { return $this->belongsTo(Order::class); }

    public function getProofUrlAttribute(): string
    {
        return Storage::disk('public')->url($this->proof_path);
    }
}