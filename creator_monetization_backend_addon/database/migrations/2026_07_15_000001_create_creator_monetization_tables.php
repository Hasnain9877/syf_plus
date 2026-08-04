<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('creator_revenue_transactions', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('creator_id')->index();
            $table->unsignedBigInteger('supporter_id')->nullable()->index();
            $table->enum('type', ['tip', 'donation', 'premium_content', 'adjustment']);
            $table->decimal('gross_amount', 14, 2);
            $table->decimal('platform_fee', 14, 2)->default(0);
            $table->decimal('creator_amount', 14, 2);
            $table->string('currency', 10)->default('USD');
            $table->string('status', 30)->default('pending')->index();
            $table->string('payment_reference')->nullable()->unique();
            $table->text('message')->nullable();
            $table->json('metadata')->nullable();
            $table->timestamps();
        });

        Schema::create('creator_premium_contents', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('creator_id')->index();
            $table->string('content_type', 30);
            $table->unsignedBigInteger('content_id');
            $table->decimal('unlock_price', 14, 2)->default(0);
            $table->boolean('active')->default(true);
            $table->timestamps();
            $table->unique(['content_type', 'content_id']);
        });

        Schema::create('creator_content_unlocks', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->index();
            $table->foreignId('premium_content_id')->constrained('creator_premium_contents')->cascadeOnDelete();
            $table->foreignId('revenue_transaction_id')->nullable()->constrained('creator_revenue_transactions')->nullOnDelete();
            $table->timestamps();
            $table->unique(['user_id', 'premium_content_id']);
        });

        Schema::create('creator_withdrawal_requests', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('creator_id')->index();
            $table->decimal('amount', 14, 2);
            $table->string('currency', 10)->default('USD');
            $table->string('status', 30)->default('pending')->index();
            $table->text('admin_note')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('creator_withdrawal_requests');
        Schema::dropIfExists('creator_content_unlocks');
        Schema::dropIfExists('creator_premium_contents');
        Schema::dropIfExists('creator_revenue_transactions');
    }
};
