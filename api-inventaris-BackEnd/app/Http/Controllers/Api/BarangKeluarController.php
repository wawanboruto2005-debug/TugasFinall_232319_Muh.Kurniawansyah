<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\BarangKeluar;
use App\Models\Barang;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BarangKeluarController extends Controller
{
    public function index()
    {
        return response()->json([
            'success' => true,
            'data' => BarangKeluar::with('barang')->latest()->get()
        ], 200);
    }

    public function store(Request $request)
    {
        $request->validate([
            'barang_id' => 'required|exists:barangs,id',
            'nama_penerima' => 'required',
            'jumlah_keluar' => 'required|numeric|min:1',
            'tanggal_keluar' => 'required|date',
            'keperluan' => 'required',
            'kondisi_saat_keluar' => 'required'
        ]);

        $barang = Barang::find($request->barang_id);

        // VALIDASI UTAMA: Apakah stok di gudang mencukupi?
        if ($barang->stok < $request->jumlah_keluar) {
            return response()->json([
                'success' => false,
                'message' => "Transaksi Ditolak! Stok sisa {$barang->stok}, tidak cukup untuk mengeluarkan {$request->jumlah_keluar} unit."
            ], 422);
        }

        DB::beginTransaction();
        try {
            // 1. Simpan Log Transaksi Keluar
            $transaksiKeluar = BarangKeluar::create($request->all());

            // 2. Kurangi stok di Master Penyimpanan secara otomatis
            $barang->decrement('stok', $request->jumlah_keluar);

            DB::commit();
            return response()->json(['success' => true, 'message' => 'Barang berhasil didistribusikan keluar gudang!', 'data' => $transaksiKeluar], 201);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json(['success' => false, 'message' => 'Gagal memproses transaksi'], 500);
        }
    }
}