import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PenyimpananScreen extends StatefulWidget {
  const PenyimpananScreen({super.key});

  @override
  State<PenyimpananScreen> createState() => _PenyimpananScreenState();
}

class _PenyimpananScreenState extends State<PenyimpananScreen> with SingleTickerProviderStateMixin {
  final storage = const FlutterSecureStorage();
  List allBarang = [];
  List filteredBarang = [];
  bool isLoading = true;

  final List<String> kategoriList = ['Semua', 'Elektronik', 'ATK', 'Pakaian', 'Lainnya'];
  late TabController _tabController;
  String currentKategori = 'Semua';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: kategoriList.length, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() {
        currentKategori = kategoriList[_tabController.index];
        filterBarangByKategori();
      });
    });
    fetchBarang();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void fetchBarang() async {
    try {
      String? token = await storage.read(key: "jwt_token");
      final res = await http.get(
        Uri.parse("http://127.0.0.1:8000/api/barang"),
        headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
      );

      if (res.statusCode == 200) {
        setState(() {
          allBarang = json.decode(res.body)['data'];
          filterBarangByKategori();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetchBarang: $e");
      setState(() => isLoading = false);
    }
  }

  void filterBarangByKategori() {
    if (currentKategori == 'Semua') {
      filteredBarang = allBarang;
    } else {
      filteredBarang = allBarang.where((item) {
        return item['kategori'].toString().toLowerCase() == currentKategori.toLowerCase();
      }).toList();
    }
  }

  void deleteBarang(int id) async {
    try {
      String? token = await storage.read(key: "jwt_token");
      final res = await http.delete(
        Uri.parse("http://127.0.0.1:8000/api/barang/$id"),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json"
        },
      );

      if (res.statusCode == 200) {
        final msg = json.decode(res.body)['message'] ?? "Barang berhasil dihapus";
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: Colors.green)
          );
        }
        fetchBarang();
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Gagal menghapus barang"), backgroundColor: Colors.red)
          );
        }
      }
    } catch (e) {
      debugPrint("Error deleteBarang: $e");
    }
  }

  void konfirmasiHapus(int id, String namaBarang) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Barang"),
        content: Text("Apakah Anda yakin ingin menghapus master barang '$namaBarang' dari gudang?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteBarang(id);
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void openAddMasterSheet() {
    final kodeCtrl = TextEditingController();
    final namaCtrl = TextEditingController();
    String kategoriSelected = 'Elektronik';
    final merekCtrl = TextEditingController();
    final hargaCtrl = TextEditingController();
    
    String rakSelected = 'Rak A-1'; 
    final List<String> daftarRak = ['Rak A-1', 'Rak A-2', 'Rak A-3', 'Rak B-1', 'Rak B-2', 'Rak B-3', 'Rak C-1'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 24, right: 24, top: 24
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Tambah Master Barang", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextField(controller: kodeCtrl, decoration: const InputDecoration(labelText: "Kode Barang (cth: BRG-01)", border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: "Nama Barang", border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: kategoriSelected,
                      items: ['Elektronik', 'ATK', 'Pakaian', 'Lainnya'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                      onChanged: (v) => setModalState(() => kategoriSelected = v!),
                      decoration: const InputDecoration(labelText: "Kategori", border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(controller: merekCtrl, decoration: const InputDecoration(labelText: "Merek / Vendor", border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    TextField(controller: hargaCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Harga Satuan (Rp)", border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: rakSelected,
                      items: daftarRak.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                      onChanged: (v) => setModalState(() => rakSelected = v!),
                      decoration: const InputDecoration(labelText: "Lokasi Penempatan Rak", border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50)),
                      onPressed: () async {
                        if (kodeCtrl.text.isEmpty || namaCtrl.text.isEmpty || hargaCtrl.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Semua kolom wajib diisi!"), backgroundColor: Colors.redAccent)
                          );
                          return;
                        }

                        final navigator = Navigator.of(context);

                        try {
                          String? token = await storage.read(key: "jwt_token");
                          final res = await http.post(
                            Uri.parse("http://127.0.0.1:8000/api/barang"),
                            headers: {"Content-Type": "application/json", "Authorization": "Bearer $token", "Accept": "application/json"},
                            body: json.encode({
                              "kode_barang": kodeCtrl.text,
                              "nama_barang": namaCtrl.text,
                              "kategori": kategoriSelected,
                              "merek": merekCtrl.text.isEmpty ? "-" : merekCtrl.text,
                              "harga_satuan": int.parse(hargaCtrl.text),
                              "lokasi_rak": rakSelected,
                            }),
                          );

                          if (res.statusCode == 201 || res.statusCode == 200) {
                            navigator.pop();
                            fetchBarang();
                          } else {
                            final msg = json.decode(res.body)['message'] ?? "Gagal menyimpan master data";
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
                          }
                        } catch (e) {
                          debugPrint("Error Simpan: $e");
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Terjadi kesalahan jaringan"), backgroundColor: Colors.redAccent)
                            );
                          }
                        }
                      },
                      child: const Text("SIMPAN MASTER DATA"),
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
      appBar: AppBar(
        title: const Text("Master Penyimpanan"),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          tabs: kategoriList.map((kat) => Tab(text: kat)).toList(),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : filteredBarang.isEmpty
              ? Center(child: Text("Tidak ada barang di kategori '$currentKategori'"))
              : RefreshIndicator(
                  onRefresh: () async => fetchBarang(),
                  child: ListView.builder(
                    itemCount: filteredBarang.length,
                    itemBuilder: (context, idx) {
                      final item = filteredBarang[idx];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        color: Colors.blue.shade50, // Perubahan: Warna kartu lembut (tinted) serasi dengan Barang Keluar
                        child: ListTile(
                          leading: const Icon(Icons.inventory_2, color: Colors.blue), // Perubahan: Ikon minimalis murni tanpa lingkaran tebal
                          title: Text(item['nama_barang'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("Kode: ${item['kode_barang']} | Rak: ${item['lokasi_rak']}\nKategori: ${item['kategori']}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "${item['stok'] ?? 0} Pcs", 
                                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16) // Perubahan: Teks indikator stok langsung sejajar & bersih
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                onPressed: () => konfirmasiHapus(item['id'], item['nama_barang']),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddMasterSheet,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}