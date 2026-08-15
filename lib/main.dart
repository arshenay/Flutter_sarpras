import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/admin/dashboard_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  // Wajib dipanggil karena kita menggunakan async di fungsi main()
  WidgetsFlutterBinding.ensureInitialized();

  // Cek apakah token sudah tersimpan di browser/HP
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');
  final bool isLoggedIn = token != null && token.isNotEmpty;

  runApp(SchoolLoanApp(isLoggedIn: isLoggedIn));
}

class SchoolLoanApp extends StatelessWidget {
  final bool isLoggedIn;

  const SchoolLoanApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peminjaman Barang & Ruangan Sekolah',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: isLoggedIn ? const AdminDashboardScreen() : const LoginScreen(),
    );
  }
}
