import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/user_model.dart';
import '../services/api_services.dart';
import '../theme/app_theme.dart';
import 'user/home_screen.dart';
import 'admin/dashboard_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _api = ApiService();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  Future<void> _login() async {
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Isi email dan password')));
      return;
    }

    setState(() => _loading = true);

    try {
      final res = await _api.login(_emailCtrl.text.trim(), _passCtrl.text);

      // --- INI KODE UNTUK MENGINTIP BALASAN LARAVEL ---
      print("====== CEK RESPONSE LARAVEL ======");
      print("STATUS CODE: ${res.statusCode}");
      print("TIPE DATA: ${res.data.runtimeType}");
      print("ISI DATA: ${res.data}");
      print("==================================");
      // ------------------------------------------------

      // Pengecekan aman supaya tidak muncul error 'String is not subtype of int'
      if (res.data is String) {
        print("WADUH, Laravel ngirim format Teks/HTML, bukan JSON!");
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Terjadi kesalahan di server Laravel (Bukan JSON)')));
        return; // Hentikan proses login supaya tidak error merah
      }

      final token = res.data['token'];
      final user = UserModel.fromJson(res.data['user']);
      await ApiService.saveToken(token);

      if (!mounted) return;
      if (user.isAdmin) {
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => AdminDashboardScreen(user: user)));
      } else {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => HomeScreen(user: user)));
      }
    } on DioException catch (e) {
      final msg = e.response?.data['message'] ??
          'Login gagal, periksa email/password Anda';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(msg.toString())));
    } catch (e) {
      print("ERROR ASLINYA: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error system: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 40),
                CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: const Icon(Icons.school,
                        size: 40, color: AppColors.primary)),
                const SizedBox(height: 12),
                const Text('Peminjaman Barang & Ruangan',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Text('SMKN 1',
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 32),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      hintText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined)),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _login,
                    child: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Login'),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Belum punya akun? "),
                    GestureDetector(
                      onTap: () {
                        // Pastikan kamu sudah buat file RegisterScreen 
                        // dan import di bagian atas file ini
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RegisterScreen()),
                        );
                      },
                      child: Text(
                        'Daftar di sini',
                        style: TextStyle(
                          color: AppColors.primary, // Sesuaikan dengan warna tema kamu
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
