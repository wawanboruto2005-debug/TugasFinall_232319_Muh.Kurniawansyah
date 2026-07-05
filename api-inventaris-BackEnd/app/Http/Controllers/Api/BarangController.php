<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Barang;
use Illuminate\Http\Request;

class BarangController extends Controller
{
    public function index()
    {
        return response()->json([
            'success' => true,
            'data' => Barang::latest()->get()
        ], 200);
    }

    public function store(Request $request)
    {
        $request->validate([
            'kode_barang' => 'required|unique:barangs',
            'nama_barang' => 'required',
            'kategori' => 'required',
            'merek' => 'required',
            'harga_satuan' => 'required|numeric',
            'lokasi_rak' => 'required',
            'stok' => 'nullable|numeric'
        ]);

        $barang = Barang::create($request->all());

        return response()->json(['success' => true, 'message' => 'Master barang berhasil didaftarkan!', 'data' => $barang], 201);
    }

    public function show($id)
    {
        $barang = Barang::find($id);
        if (!$barang) return response()->json(['success' => false, 'message' => 'Data tidak ditemukan'], 404);
        return response()->json(['success' => true, 'data' => $barang], 200);
    }

    public function update(Request $request, $id)
    {
        $barang = Barang::find($id);
        if (!$barang) return response()->json(['success' => false, 'message' => 'Data tidak ditemukan'], 404);

        $barang->update($request->except(['kode_barang', 'stok'])); // Kunci kode barang dan stok dari manipulasi manual

        return response()->json(['success' => true, 'message' => 'Master barang diperbarui!', 'data' => $barang], 200);
    }

    public function destroy($id)
    {
        $barang = Barang::find($id);
        if (!$barang) return response()->json(['success' => false, 'message' => 'Data tidak ditemukan'], 404);
        $barang->delete();
        return response()->json(['success' => true, 'message' => 'Master barang dihapus dari gudang'], 200);
    }
}