<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Item;
use App\Http\Requests\StoreItemRequest;
use Illuminate\Http\Request; // Tambahkan ini di atas

class ItemController extends Controller
{
    public function index()
    {
        return response()->json([
            'success' => true,
            'message' => 'Berhasil mengambil data inventaris',
            'data'    => Item::latest()->get()
        ], 200);
    }

    public function store(StoreItemRequest $request)
    {
        try {
            $item = Item::create($request->validated());
            return response()->json([
                'success' => true,
                'message' => 'Data inventaris berhasil ditambahkan',
                'data'    => $item
            ], 201);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan pada server',
                'error'   => $e->getMessage()
            ], 500);
        }
    }

    // === TAMBAHKAN FUNGSI UPDATE ===
    public function update(Request $request, $id)
    {
        try {
            $item = Item::find($id);
            if (!$item) {
                return response()->json(['success' => false, 'message' => 'Data tidak ditemukan'], 404);
            }

            // Validasi sederhana untuk update
            $request->validate([
                'nama_barang' => 'required|string|min:3',
                'merek'       => 'nullable|string',
                'jumlah'      => 'required|integer|min:0',
                'kondisi'     => 'required|in:Bagus,Rusak,Perbaikan',
            ]);

            $item->update($request->all());

            return response()->json([
                'success' => true,
                'message' => 'Data inventaris berhasil diubah',
                'data'    => $item
            ], 200);
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'error' => $e->getMessage()], 500);
        }
    }

    // === TAMBAHKAN FUNGSI DESTROY (HAPUS) ===
    public function destroy($id)
    {
        try {
            $item = Item::find($id);
            if (!$item) {
                return response()->json(['success' => false, 'message' => 'Data tidak ditemukan'], 404);
            }

            $item->delete();
            return response()->json([
                'success' => true,
                'message' => 'Data inventaris berhasil dihapus'
            ], 200);
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'error' => $e->getMessage()], 500);
        }
    }
}