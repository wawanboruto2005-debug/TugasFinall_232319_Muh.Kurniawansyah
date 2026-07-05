<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class BarangMasuk extends Model
{
    use HasFactory;

    protected $fillable = [
        'barang_id', 'nama_supplier', 'jumlah_masuk', 'tanggal_masuk', 'nomor_surat_jalan', 'catatan'
    ];

    // Relasi balik ke model Barang
    public function barang()
    {
        return $this->belongsTo(Barang::class);
    }
}