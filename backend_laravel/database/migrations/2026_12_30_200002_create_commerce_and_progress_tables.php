<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        if (! Schema::hasTable('carts')) {
            Schema::create('carts', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->unique()->constrained('users')->cascadeOnDelete();
                $table->timestamps();
            });
        }

        if (! Schema::hasTable('cart_items')) {
            Schema::create('cart_items', function (Blueprint $table) {
                $table->id();
                $table->foreignId('cart_id')->constrained('carts')->cascadeOnDelete();
                $table->foreignId('course_id')->constrained('courses')->cascadeOnDelete();
                $table->timestamps();

                $table->unique(['cart_id', 'course_id']);
            });
        }

        if (! Schema::hasTable('orders')) {
            Schema::create('orders', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->string('order_code', 40)->unique();
                $table->decimal('total_amount', 12, 2);
                $table->string('status', 30)->default('pending')->index();
                $table->text('notes')->nullable();
                $table->timestamps();
            });
        }

        if (! Schema::hasTable('order_items')) {
            Schema::create('order_items', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
                $table->foreignId('course_id')->constrained('courses')->cascadeOnDelete();
                $table->string('course_title', 200);
                $table->decimal('price', 12, 2);
                $table->timestamps();
            });
        }

        if (! Schema::hasTable('shipments')) {
            Schema::create('shipments', function (Blueprint $table) {
                $table->id();
                $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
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

        Schema::table('enrollments', function (Blueprint $table) {
            if (! Schema::hasColumn('enrollments', 'order_id')) {
                $table->foreignId('order_id')
                    ->nullable()
                    ->after('student_id')
                    ->constrained('orders')
                    ->nullOnDelete();
            }
        });

        Schema::table('payments', function (Blueprint $table) {
            if (Schema::hasColumn('payments', 'transaction_id')) {
                $table->unsignedBigInteger('transaction_id')->nullable()->change();
            }
            if (! Schema::hasColumn('payments', 'order_id')) {
                $table->foreignId('order_id')->nullable()->after('transaction_id')->constrained('orders')->cascadeOnDelete();
            }
            if (! Schema::hasColumn('payments', 'user_id')) {
                $table->foreignId('user_id')->nullable()->after('order_id')->constrained('users')->cascadeOnDelete();
            }
            if (! Schema::hasColumn('payments', 'payment_reference')) {
                $table->string('payment_reference', 100)->nullable()->unique()->after('user_id');
            }
            if (! Schema::hasColumn('payments', 'amount')) {
                $table->decimal('amount', 12, 2)->default(0.00)->after('payment_method');
            }
            if (! Schema::hasColumn('payments', 'status')) {
                $table->string('status', 30)->default('pending')->index()->after('amount');
            }
            if (! Schema::hasColumn('payments', 'payload')) {
                $table->json('payload')->nullable()->after('paid_at');
            }
        });

        if (! Schema::hasTable('learning_progress')) {
            Schema::create('learning_progress', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->foreignId('enrollment_id')->constrained('enrollments')->cascadeOnDelete();
                $table->foreignId('course_module_id')->constrained('course_modules')->cascadeOnDelete();
                $table->boolean('is_completed')->default(false);
                $table->unsignedInteger('last_watched_second')->default(0);
                $table->timestamp('completed_at')->nullable();
                $table->timestamps();

                $table->unique(['user_id', 'course_module_id']);
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('learning_progress');

        Schema::table('payments', function (Blueprint $table) {
            foreach (['order_id', 'user_id'] as $fkCol) {
                if (Schema::hasColumn('payments', $fkCol)) {
                    $table->dropConstrainedForeignId($fkCol);
                }
            }
            $cols = array_filter(['payment_reference', 'amount', 'status', 'payload'], fn ($c) => Schema::hasColumn('payments', $c));
            if ($cols !== []) {
                $table->dropColumn($cols);
            }
        });

        Schema::table('enrollments', function (Blueprint $table) {
            if (Schema::hasColumn('enrollments', 'order_id')) {
                $table->dropConstrainedForeignId('order_id');
            }
        });

        Schema::dropIfExists('shipments');
        Schema::dropIfExists('order_items');
        Schema::dropIfExists('orders');
        Schema::dropIfExists('cart_items');
        Schema::dropIfExists('carts');
    }
};
