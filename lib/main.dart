import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/admin/dashboard_screen.dart';
import 'screens/user/home_screen.dart';
import 'models/user_model.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  
  final token = prefs.getString('token');
  final role = prefs.getString('user_role');
  final bool isLoggedIn = token != null && token.isNotEmpty;

  runApp(SchoolLoanApp(isLoggedIn: isLoggedIn));
}

class SchoolLoanApp extends StatelessWidget {
  final bool isLoggedIn;
  final String? role;

  const SchoolLoanApp({
    super.key, 
    required this.isLoggedIn,
    this.role
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peminjaman Barang & Ruangan Sekolah',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // PERBAIKAN 2: Gunakan fungsi pengecekan, bukan langsung hardcode
      home: _getInitialScreen(),
    );
  }

  // PERBAIKAN 3: Fungsi logika untuk memisahkan Admin dan User
  Widget _getInitialScreen() {
    if (isLoggedIn) {
      if (role == 'admin') {
        return const AdminDashboardScreen(); 
      } else if (role == 'user') {
        return const HomeScreen(); 
      }
    }
    // Jika belum login, ke halaman login
    return const LoginScreen();
  }
}
