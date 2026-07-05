import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BarangMasukScreen extends StatefulWidget {
  const BarangMasukScreen({super.key});

  @override
  State<BarangMasukScreen> createState() => _BarangMasukScreenState();
}

class _BarangMasukScreenState extends State<BarangMasukScreen> {
  final storage = const FlutterSecureStorage();
  List logMasuk = [];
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
      // PERBAIKAN: IP diubah dari 10.100.13.169 menjadi 10.100.15.3
      final res = await http.get(
        Uri.parse("http://127.0.0.1:8000/api/barang-masuk"), 
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"}
      );
      
      if (res.statusCode == 200) {
        setState(() {
          logMasuk = json.decode(res.body)['data'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetchLogs: $e");
      setState(() => isLoading = false); // Hentikan loading jika koneksi gagal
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
    final supplierCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final docCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 24, left: 24, right: 24, top: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Input Logistik Masuk", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    hint: const Text("Pilih Item Master"),
                    items: dropdownItems.map((item) => DropdownMenuItem<String>(
                      value: item['id'].toString(), 
                      child: Text(item['nama_barang'])
                    )).toList(),
                    onChanged: (v) => setModalState(() => selectedBarangId = v),
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: supplierCtrl, decoration: const InputDecoration(labelText: "Nama Supplier / Vendor", border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Kuantitas Masuk", border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  TextField(controller: docCtrl, decoration: const InputDecoration(labelText: "No Surat Jalan / Invoice", border: OutlineInputBorder())),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50)),
                    onPressed: () async {
                      if (selectedBarangId == null || supplierCtrl.text.isEmpty || qtyCtrl.text.isEmpty || docCtrl.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Semua data transaksi wajib diisi!"), backgroundColor: Colors.redAccent)
                        );
                        return;
                      }

                      try {
                        String? token = await storage.read(key: "jwt_token");
                        // PERBAIKAN: IP diubah dari 10.100.13.169 menjadi 10.100.15.3
                        final response = await http.post(
                          Uri.parse("http://127.0.0.1:8000/api/barang-masuk"),
                          headers: {
                            "Content-Type": "application/json", 
                            "Accept": "application/json",
                            "Authorization": "Bearer $token"
                          },
                          body: json.encode({
                            "barang_id": selectedBarangId, 
                            "nama_supplier": supplierCtrl.text, 
                            "jumlah_masuk": int.parse(qtyCtrl.text), 
                            "tanggal_masuk": DateTime.now().toIso8601String().substring(0, 10), 
                            "nomor_surat_jalan": docCtrl.text
                          }),
                        );

                        if (response.statusCode == 201) {
                          fetchLogs(); // Reload data list logistik masuk
                          if (context.mounted) Navigator.pop(context); // Tutup bottom sheet
                        } else {
                          final errorData = json.decode(response.body);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(errorData['message'] ?? "Gagal memproses transaksi"), backgroundColor: Colors.redAccent)
                            );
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
                    child: const Text("PROSES MASUK GUDANG"),
                  )
                ],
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
      appBar: AppBar(title: const Text("Barang Masuk (Inbound)")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : logMasuk.isEmpty
              ? const Center(child: Text("Belum ada riwayat transaksi barang masuk."))
              : RefreshIndicator(
                  onRefresh: () async {
                    fetchLogs();
                    fetchMasterBarang();
                  },
                  child: ListView.builder(
                    itemCount: logMasuk.length,
                    itemBuilder: (context, idx) {
                      final log = logMasuk[idx];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        color: Colors.green.shade50,
                        child: ListTile(
                          leading: const Icon(Icons.add_box, color: Colors.green),
                          title: Text(
                            log['barang'] != null ? log['barang']['nama_barang'] : "Barang Terhapus", 
                            style: const TextStyle(fontWeight: FontWeight.bold)
                          ),
                          subtitle: Text("Supplier: ${log['nama_supplier']} \nSurat: ${log['nomor_surat_jalan']}"),
                          trailing: Text("+${log['jumlah_masuk']} Pcs", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: openTransactionSheet,
        backgroundColor: Colors.green,
        child: const Icon(Icons.download, color: Colors.white),
      ),
    );
  }
}