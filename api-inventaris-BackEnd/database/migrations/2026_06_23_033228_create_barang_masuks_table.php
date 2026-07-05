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
    Schema::create('barang_masuks', function (Blueprint $table) {
        $table->id();
        // Menghubungkan ke ID di tabel barangs
        $table->foreignId('barang_id')->constrained('barangs')->onDelete('cascade');
        $table->string('nama_supplier');
        $table->integer('jumlah_masuk');
        $table->date('tanggal_masuk');
        $table->string('nomor_surat_jalan');
        $table->text('catatan')->nullable();
        $table->timestamps();
    });
}

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('barang_masuks');
    }
};
