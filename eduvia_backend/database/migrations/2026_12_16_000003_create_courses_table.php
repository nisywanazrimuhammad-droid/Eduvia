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
        Schema::create('courses', function (Blueprint $table) {
            $table->id();
            $table->foreignId('category_id')
                ->constrained('categories')
                ->cascadeOnUpdate()
                ->restrictOnDelete();
            $table->string('title', 200)->index();
            $table->string('slug', 220)->unique();
            $table->string('instructor', 150);
            $table->text('summary')->nullable();
            $table->text('description');
            $table->decimal('price', 12, 2)->default(0.00);
            $table->decimal('original_price', 12, 2)->nullable();
            $table->decimal('rating', 3, 2)->default(4.50);
            $table->unsignedInteger('review_count')->default(0);
            $table->unsignedInteger('student_count')->default(0);
            $table->string('thumbnail', 255)->nullable();
            $table->string('tag', 50)->nullable();
            $table->string('updated_label', 100)->nullable();
            $table->boolean('is_popular')->default(false)->index();
            $table->boolean('is_available')->default(true)->index();
            $table->timestamps();
            $table->softDeletes();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('courses');
    }
};
