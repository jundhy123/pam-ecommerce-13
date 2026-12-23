<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('orders', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->text('shipping_address');
            $t->string('courier');
            $t->unsignedBigInteger('subtotal');
            $t->unsignedBigInteger('shipping_cost');
            $t->unsignedBigInteger('total');
            $t->string('status')->default('Menunggu Pembayaran');
            $t->dateTime('pay_before');
            $t->string('tracking_number')->nullable(); // diisi Margareth (F11)
            $t->timestamps();
        });

        Schema::create('order_items', function (Blueprint $t) {
            $t->id();
            $t->foreignId('order_id')->constrained()->cascadeOnDelete();
            $t->unsignedBigInteger('product_id');
            $t->string('product_name');
            $t->unsignedBigInteger('price');
            $t->unsignedInteger('qty');
            $t->timestamps();
        });

        Schema::create('payments', function (Blueprint $t) {
            $t->id();
            $t->foreignId('order_id')->constrained()->cascadeOnDelete();
            $t->string('bank_name');
            $t->string('sender_name');
            $t->string('proof_path');
            $t->string('status')->default('pending'); // pending|approved|rejected
            $t->string('note')->nullable();
            $t->unsignedBigInteger('verified_by')->nullable();
            $t->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payments');
        Schema::dropIfExists('order_items');
        Schema::dropIfExists('orders');
    }
};