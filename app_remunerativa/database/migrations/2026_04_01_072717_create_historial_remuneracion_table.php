<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('historial_remuneracion', function (Blueprint $table) {
            $table->id();
            $table->string('dni');
            $table->string('cargo')->nullable();
            $table->year('anio');
            $table->string('mes');
            $table->decimal('remuneracion', 10, 2)->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('historial_remuneracion');
    }
};