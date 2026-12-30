<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('shipments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('order_id')
                ->constrained('orders')
                ->cascadeOnUpdate()
                ->restrictOnDelete();
            $table->string('recipient_name', 150);
            $table->text('address');
            $table->string('city_name', 120);
            $table->decimal('latitude', 10, 7)->nullable();
            $table->decimal('longitude', 10, 7)->nullable();
            $table->string('courier', 30);
            $table->string('service', 60);
            $table->decimal('shipping_cost', 12, 2)->default(0.00);
            $table->string('tracking_number', 100)->nullable();
            $table->enum('status', ['MENUNGGU', 'DIPROSES', 'DIKIRIM', 'SELESAI'])
                ->default('MENUNGGU')
                ->index();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('shipments');
    }
};
