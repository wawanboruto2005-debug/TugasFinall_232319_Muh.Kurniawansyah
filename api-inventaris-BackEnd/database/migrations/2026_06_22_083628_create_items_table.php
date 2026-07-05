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
    Schema::create('items', function (Blueprint $table) {
        $table->id();
        $table->string('kode_barang')->unique(); // Mencegah kode ganda
        $table->string('nama_barang');
        $table->string('merek')->nullable();
        $table->integer('jumlah')->default(0);
        $table->enum('kondisi', ['Bagus', 'Rusak', 'Perbaikan'])->default('Bagus');
        $table->timestamps();
    });
}

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('items');
    }
};
