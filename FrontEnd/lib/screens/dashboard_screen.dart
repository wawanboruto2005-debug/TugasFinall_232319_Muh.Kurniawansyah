import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'auth_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final storage = const FlutterSecureStorage();
  int totalKategori = 0;
  int totalStok = 0;
  int totalAset = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMetrics();
  }

  void fetchMetrics() async {
    try {
      String? token = await storage.read(key: "jwt_token");
      final response = await http.get(
        Uri.parse("http://127.0.0.1:8000/api/barang"),
        headers: {"Accept": "application/json", "Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        List items = result['data'];

        int currentStok = 0;
        int currentAset = 0;
        Set<String> kategoris = {};

        for (var item in items) {
          int stk = int.parse(item['stok'].toString());
          int harga = int.parse(item['harga_satuan'].toString());
          currentStok += stk;
          currentAset += (stk * harga);
          kategoris.add(item['kategori'].toString());
        }

        setState(() {
          totalKategori = kategoris.length;
          totalStok = currentStok;
          totalAset = currentAset;
          isLoading = false;
        });
      }
    } catch (_) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Dark Slate Background mewah
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "WMS DASHBOARD",
          style: TextStyle(
            fontWeight: FontWeight.w900, 
            color: Colors.white,
            letterSpacing: 1.5,
            fontSize: 18,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 22),
              tooltip: "Keluar Sistem",
              onPressed: () async {
                await storage.delete(key: "jwt_token");
                if (mounted) {
                  Navigator.pushReplacement(
                    context, 
                    MaterialPageRoute(builder: (context) => const AuthScreen())
                  );
                }
              },
            ),
          )
        ],
      ),
      body: Stack(
        children: [
          // Background Glow Ambient Light (Kiri Bawah & Kanan Atas)
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF38BDF8).withOpacity(0.12),
                    blurRadius: 100,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ),
          ),
          
          isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFF38BDF8),
                  backgroundColor: const Color(0xFF1E293B),
                  onRefresh: () async => fetchMetrics(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                    children: [
                      // Welcome / Header Section
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Ringkasan Fisik & Finansial",
                                style: TextStyle(
                                  fontSize: 16, 
                                  fontWeight: FontWeight.bold, 
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Data real-time inventory gudang Anda",
                                style: TextStyle(
                                  fontSize: 12, 
                                  color: Colors.white.withOpacity(0.4),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Card Utama Full-width (Total Nilai Aset)
                      buildMetricCard(
                        "Total Nilai Aset Gudang", 
                        "Rp ${totalAset.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}", 
                        Icons.monetization_on_outlined, 
                        const Color(0xFF34D399), // Emerald Green
                      ),
                      const SizedBox(height: 16),
                      
                      // Grid Row Dua Card di Bawahnya
                      Row(
                        children: [
                          Expanded(
                            child: buildMetricCard(
                              "Total Stok", 
                              "$totalStok Pcs", 
                              Icons.inventory_2_outlined, 
                              const Color(0xFFFB923C), // Orange Modern
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: buildMetricCard(
                              "Kategori", 
                              "$totalKategori Jenis", 
                              Icons.category_outlined, 
                              const Color(0xFF38BDF8), // Electric Cyan
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  // Refactored Premium Glassmorphism Metric Card
  Widget buildMetricCard(String title, String value, IconData icon, Color accentColor) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.75), // Card Slate Dark Semi-transparan
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.07)), // Garis tepi tipis premium
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              // Lingkaran Icon Bergaya Glow
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: accentColor, size: 26),
              ),
              const SizedBox(width: 16),
              
              // Teks Informasi
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title.toUpperCase(), 
                      style: TextStyle(
                        fontSize: 10, 
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withOpacity(0.4),
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value, 
                      style: const TextStyle(
                        fontSize: 18, 
                        fontWeight: FontWeight.w900, 
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}