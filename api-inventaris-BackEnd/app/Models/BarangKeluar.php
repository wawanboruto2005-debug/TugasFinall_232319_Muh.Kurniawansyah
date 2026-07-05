<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class BarangKeluar extends Model
{
    use HasFactory;

    protected $fillable = [
        'barang_id', 'nama_penerima', 'jumlah_keluar', 'tanggal_keluar', 'keperluan', 'kondisi_saat_keluar'
    ];

    // Relasi balik ke model Barang
    public function barang()
    {
        return $this->belongsTo(Barang::class);
    }
}