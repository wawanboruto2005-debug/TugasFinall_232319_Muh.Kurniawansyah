<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BarangController;
use App\Http\Controllers\Api\BarangMasukController;
use App\Http\Controllers\Api\BarangKeluarController;

// Route Publik
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Route Terproteksi Token JWT (Sanctum)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    
    // API Resources untuk Sistem Gudang Modern
    Route::apiResource('barang', BarangController::class);
    Route::apiResource('barang-masuk', BarangMasukController::class)->only(['index', 'store']);
    Route::apiResource('barang-keluar', BarangKeluarController::class)->only(['index', 'store']);
});