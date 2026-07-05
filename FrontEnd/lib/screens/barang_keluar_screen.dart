import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BarangKeluarScreen extends StatefulWidget {
  const BarangKeluarScreen({super.key});

  @override
  State<BarangKeluarScreen> createState() => _BarangKeluarScreenState();
}

class _BarangKeluarScreenState extends State<BarangKeluarScreen> {
  final storage = const FlutterSecureStorage();
  List logKeluar = [];
  List dropdownItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLogs();
    fetchMasterBarang();
  }

  void fetchLogs() async {
    try {
      String? token = await storage.read(key: "jwt_token");
      final res = await http.get(
        Uri.parse("http://127.0.0.1:8000/api/barang-keluar"), 
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"}
      );
      if (res.statusCode == 200) {
        setState(() {
          logKeluar = json.decode(res.body)['data'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetchLogs: $e");
      setState(() => isLoading = false);
    }
  }

  void fetchMasterBarang() async {
    try {
      String? token = await storage.read(key: "jwt_token");
      final res = await http.get(
        Uri.parse("http://127.0.0.1:8000/api/barang"), 
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"}
      );
      if (res.statusCode == 200) {
        setState(() {
          dropdownItems = json.decode(res.body)['data'];
        });
      }
    } catch (e) {
      debugPrint("Error fetchMasterBarang: $e");
    }
  }

  void openTransactionSheet() {
    String? selectedBarangId;
    final penerimaCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    String keperluanSelected = 'Distribusi Rutin';
    String kondisiSelected = 'Bagus';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 24, left: 24, right: 24, top: 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Input Logistik Keluar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      hint: const Text("Pilih Item Master"),
                      items: dropdownItems.map((item) => DropdownMenuItem<String>(
                        value: item['id'].toString(), 
                        child: Text("${item['nama_barang']} (Sisa: ${item['stok']})")
                      )).toList(),
                      onChanged: (v) => setModalState(() => selectedBarangId = v),
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(controller: penerimaCtrl, decoration: const InputDecoration(labelText: "Nama Penerima / Divisi", border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Kuantitas Keluar", border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: keperluanSelected,
                      items: ['Distribusi Rutin', 'Peminjaman Sementara', 'Dijual / Dibuang'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                      onChanged: (v) => setModalState(() => keperluanSelected = v!),
                      decoration: const InputDecoration(labelText: "Keperluan", border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: kondisiSelected,
                      items: ['Bagus', 'Rusak Ringan'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                      onChanged: (v) => setModalState(() => kondisiSelected = v!),
                      decoration: const InputDecoration(labelText: "Kondisi Aktual Keluar", border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50)),
                      onPressed: () async {
                        if (selectedBarangId == null || penerimaCtrl.text.isEmpty || qtyCtrl.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Semua kolom transaksi wajib diisi!"), backgroundColor: Colors.redAccent)
                          );
                          return;
                        }

                        try {
                          String? token = await storage.read(key: "jwt_token");
                          final res = await http.post(
                            Uri.parse("http://127.0.0.1:8000/api/barang-keluar"),
                            headers: {
                              "Content-Type": "application/json", 
                              "Accept": "application/json", 
                              "Authorization": "Bearer $token"
                            },
                            body: json.encode({
                              "barang_id": selectedBarangId, 
                              "nama_penerima": penerimaCtrl.text, 
                              "jumlah_keluar": int.parse(qtyCtrl.text), 
                              "tanggal_keluar": DateTime.now().toIso8601String().substring(0, 10), 
                              "keperluan": keperluanSelected, 
                              "kondisi_saat_keluar": kondisiSelected
                            }),
                          );
                          
                          if (res.statusCode == 201) {
                            fetchLogs();
                            fetchMasterBarang(); // Refresh info sisa stok di dropdown
                            if (context.mounted) Navigator.pop(context);
                          } else {
                            final errMsg = json.decode(res.body)['message'] ?? "Gagal mengeluarkan barang.";
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errMsg), backgroundColor: Colors.red));
                            }
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Terjadi kesalahan jaringan server"), backgroundColor: Colors.redAccent)
                            );
                          }
                        }
                      },
                      child: const Text("PROSES KELUAR GUDANG"),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Barang Keluar (Outbound)")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : logKeluar.isEmpty
              ? const Center(child: Text("Belum ada riwayat transaksi barang keluar."))
              : RefreshIndicator(
                  onRefresh: () async {
                    fetchLogs();
                    fetchMasterBarang();
                  },
                  child: ListView.builder(
                    itemCount: logKeluar.length,
                    itemBuilder: (context, idx) {
                      final log = logKeluar[idx];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        color: Colors.red.shade50,
                        child: ListTile(
                          leading: const Icon(Icons.outbox, color: Colors.red),
                          title: Text(
                            log['barang'] != null ? log['barang']['nama_barang'] : "Barang Terhapus", 
                            style: const TextStyle(fontWeight: FontWeight.bold)
                          ),
                          subtitle: Text("Penerima: ${log['nama_penerima']} \nTujuan: ${log['keperluan']}"),
                          trailing: Text("-${log['jumlah_keluar']} Pcs", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: openTransactionSheet,
        backgroundColor: Colors.redAccent,
        child: const Icon(Icons.upload, color: Colors.white),
      ),
    );
  }
}