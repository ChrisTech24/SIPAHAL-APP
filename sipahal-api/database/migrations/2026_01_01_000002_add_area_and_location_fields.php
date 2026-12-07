<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('area_id')->nullable()->index();
        });

        Schema::table('reports', function (Blueprint $table) {
            $table->string('area_id')->nullable()->index();
            $table->string('city')->nullable();
            $table->string('district')->nullable();
            $table->string('street')->nullable();
            $table->text('landmark')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('reports', function (Blueprint $table) {
            $table->dropColumn([
                'area_id',
                'city',
                'district',
                'street',
                'landmark',
            ]);
        });

        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('area_id');
        });
    }
};
