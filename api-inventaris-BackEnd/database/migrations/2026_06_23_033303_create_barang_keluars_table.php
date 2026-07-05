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
    Schema::create('barang_keluars', function (Blueprint $table) {
        $table->id();
        // Menghubungkan ke ID di tabel barangs
        $table->foreignId('barang_id')->constrained('barangs')->onDelete('cascade');
        $table->string('nama_penerima');
        $table->integer('jumlah_keluar');
        $table->date('tanggal_keluar');
        $table->string('keperluan');
        $table->string('kondisi_saat_keluar');
        $table->timestamps();
    });
}

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('barang_keluars');
    }
};
