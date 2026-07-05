<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\BarangMasuk;
use App\Models\Barang;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BarangMasukController extends Controller
{
    public function index()
    {
        // Mengambil data barang masuk beserta informasi detail nama barangnya (Eager Loading)
        return response()->json([
            'success' => true,
            'data' => BarangMasuk::with('barang')->latest()->get()
        ], 200);
    }

    public function store(Request $request)
    {
        $request->validate([
            'barang_id' => 'required|exists:barangs,id',
            'nama_supplier' => 'required',
            'jumlah_masuk' => 'required|numeric|min:1',
            'tanggal_masuk' => 'required|date',
            'nomor_surat_jalan' => 'required'
        ]);

        // Menggunakan Database Transaction agar jika salah satu proses gagal, database di-rollback otomatis
        DB::beginTransaction();
        try {
            // 1. Simpan Log Transaksi Masuk
            $transaksiMasuk = BarangMasuk::create($request->all());

            // 2. Tambahkan jumlah stok secara otomatis ke Master Penyimpanan
            $barang = Barang::find($request->barang_id);
            $barang->increment('stok', $request->jumlah_masuk);

            DB::commit();
            return response()->json(['success' => true, 'message' => 'Stok gudang berhasil ditambahkan!', 'data' => $transaksiMasuk], 201);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json(['success' => false, 'message' => 'Gagal memproses: ' . $e->getMessage()], 500);
        }
    }
}