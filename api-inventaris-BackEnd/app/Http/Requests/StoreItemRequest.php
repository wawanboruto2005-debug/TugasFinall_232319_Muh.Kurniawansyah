<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Contracts\Validation\Validator;
use Illuminate\Http\Exceptions\HttpResponseException;

class StoreItemRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'kode_barang' => 'required|string|unique:items,kode_barang|min:3',
            'nama_barang' => 'required|string|min:3',
            'merek'       => 'nullable|string',
            'jumlah'      => 'required|integer|min:0',
            'kondisi'     => 'required|in:Bagus,Rusak,Perbaikan',
        ];
    }

    // Mengubah respon error bawaan Laravel yang tadinya HTML redirect menjadi JSON murni
    protected function failedValidation(Validator $validator)
    {
        throw new HttpResponseException(response()->json([
            'success' => false,
            'message' => 'Validasi gagal, data tidak sesuai aturan',
            'errors'  => $validator->errors()
        ], 422));
    }
}