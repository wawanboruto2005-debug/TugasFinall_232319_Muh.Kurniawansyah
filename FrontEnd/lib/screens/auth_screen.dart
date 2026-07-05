import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'main_navigation.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final String authUrl = "http://127.0.0.1:8000/api";
  final storage = const FlutterSecureStorage();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  
  bool isRegister = false;
  bool isLoading = false;
  bool obscurePassword = true;

  void handleAuth() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty || (isRegister && nameController.text.isEmpty)) {
      showSnackBar("Semua kolom wajib diisi!", Colors.redAccent);
      return;
    }

    setState(() => isLoading = true);
    String endpoint = isRegister ? "/register" : "/login";
    
    try {
      Map<String, String> bodyData = {
        "email": emailController.text,
        "password": passwordController.text,
      };
      if (isRegister) bodyData["name"] = nameController.text;

      final response = await http.post(
        Uri.parse("$authUrl$endpoint"),
        headers: {"Accept": "application/json", "Content-Type": "application/json"},
        body: json.encode(bodyData),
      );

      final result = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (isRegister) {
          // Logika Registrasi Berhasil
          showSnackBar(result['message'] ?? "Registrasi berhasil! Silakan masuk.", Colors.tealAccent);
          setState(() {
            isRegister = false; // Otomatis pindah ke form Login
            passwordController.clear(); // Bersihkan field password
          });
        } else {
          // Logika Login Berhasil
          await storage.write(key: "jwt_token", value: result['access_token']);
          showSnackBar(result['message'] ?? "Sukses masuk ke sistem!", Colors.tealAccent);
          if (mounted) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainNavigation()));
          }
        }
      } else {
        showSnackBar(result['message'] ?? "Terjadi kesalahan. Silakan coba lagi.", Colors.redAccent);
      }
    } catch (e) {
      showSnackBar("Gagal terhubung ke Server Gudang.", Colors.redAccent);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)), 
        backgroundColor: color.withOpacity(0.9), 
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData prefixIcon,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
        prefixIcon: Icon(prefixIcon, color: const Color(0xFF38BDF8)),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF38BDF8), width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withOpacity(0.15),
                    blurRadius: 120,
                    spreadRadius: 60,
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28.0),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(32.0),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B).withOpacity(0.7),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    )
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF38BDF8).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.warehouse_rounded, 
                          size: 48, 
                          color: Color(0xFF38BDF8)
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isRegister ? "CREATE STAFF ACCOUNT" : "WMS LOG IN",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22, 
                        fontWeight: FontWeight.w900, 
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Warehouse Management System v2.0",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12, 
                        color: Colors.white.withOpacity(0.4),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    if (isRegister) ...[
                      _buildTextField(
                        controller: nameController,
                        label: "Nama Lengkap",
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 18),
                    ],
                    _buildTextField(
                      controller: emailController,
                      label: "Email Gudang",
                      prefixIcon: Icons.alternate_email_rounded,
                    ),
                    const SizedBox(height: 18),
                    _buildTextField(
                      controller: passwordController,
                      label: "Password",
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: Colors.white.withOpacity(0.5),
                        ),
                        onPressed: () => setState(() => obscurePassword = !obscurePassword),
                      ),
                    ),
                    const SizedBox(height: 32),
                    isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF38BDF8)),
                            ),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF38BDF8), Color(0xFF2563EB)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF38BDF8).withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                )
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: handleAuth,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                minimumSize: const Size.fromHeight(56),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: Text(
                                isRegister ? "REGISTER SYSTEM" : "SECURE LOG IN",
                                style: const TextStyle(
                                  fontSize: 15, 
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2
                                ),
                              ),
                            ),
                          ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => setState(() => isRegister = !isRegister),
                      style: TextButton.styleFrom(foregroundColor: Colors.white.withOpacity(0.6)),
                      child: Text(
                        isRegister ? "Sudah punya akun staff? Login" : "Staff baru? Daftarkan Akun",
                        style: const TextStyle(fontSize: 13),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}