<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Item extends Model
{
    use HasFactory;

    // Tambahkan baris tameng izin di bawah ini:
    protected $fillable = [
        'kode_barang',
        'nama_barang',
        'merek',
        'jumlah',
        'kondisi'
    ];
}