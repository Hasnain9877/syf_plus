<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('creator_monetization_applications')) {
            Schema::create('creator_monetization_applications', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('creator_id')->unique();
                $table->unsignedBigInteger('followers_count')->default(0);
                $table->unsignedBigInteger('total_likes')->default(0);
                $table->string('legal_name')->nullable();
                $table->string('country', 100)->nullable();
                $table->text('message')->nullable();
                $table->enum('status', ['pending', 'approved', 'rejected', 'suspended'])->default('pending')->index();
                $table->text('admin_note')->nullable();
                $table->unsignedBigInteger('reviewed_by')->nullable();
                $table->timestamp('applied_at')->nullable();
                $table->timestamp('reviewed_at')->nullable();
                $table->timestamps();
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('creator_monetization_applications');
    }
};
