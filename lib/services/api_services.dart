import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

const String baseUrl = 'http://127.0.0.1:8000/api';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio dio;

  ApiService._internal() {
    dio = Dio(BaseOptions(
        baseUrl: baseUrl, connectTimeout: const Duration(seconds: 15)));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        options.headers['Accept'] = 'application/json';
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        return handler.next(e);
      },
    ));
  }

  // --- MENGELOLA SHARED PREFERENCES ---
  static Future<void> saveAuthData(String token, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('user_role', role);
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_role');
  }

  static Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user_role');
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // ---------------- AUTH ----------------
  Future<Response> login(String email, String password) {
    return dio.post('/login', data: {
      'email': email, 
      'password': password
    });
  }

  Future<Response> register(
      String name, String email, String phone, String password) {
    return dio.post('/register', data: {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    });
  }

  Future<Response> logout() async {
    final response = await dio.post('/logout');
    await clearAuthData(); // Hapus token & role saat logout
    return response;
  }

  Future<Response> profile() => dio.get('/profile');

  // ---------------- ITEMS ADMIN ----------------
  Future<Response> getItems({String? search, String? type, String? category}) {
    return dio.get('/items', queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (type != null && type.isNotEmpty) 'type': type,
      if (category != null && category.isNotEmpty) 'category': category,
    });
  }

  Future<Response> createItem({
    required String name,
    String? code,
    required String type,
    String? category,
    required int stock,
    required String condition,
    String? description,
    XFile? imageFile,
  }) async {
    final Map<String, dynamic> data = {
      'name': name,
      if (code != null && code.isNotEmpty) 'code': code,
      'type': type,
      if (category != null) 'category': category,
      'stock': stock,
      'condition_status': condition,
      if (description != null) 'description': description,
    };

    if (imageFile != null) {
      final bytes = await imageFile.readAsBytes();
      data['image'] = MultipartFile.fromBytes(bytes, filename: imageFile.name);
    }

    final formData = FormData.fromMap(data);
    return dio.post('/items', data: formData);
  }

  Future<Response> updateItem({
    required int id,
    required String name,
    String? code,
    required String type,
    String? category,
    required int stock,
    required String condition,
    bool isActive = true,
    String? description,
    XFile? imageFile,
  }) async {
    final Map<String, dynamic> data = {
      '_method': 'PUT',
      'name': name,
      if (code != null) 'code': code,
      'type': type,
      if (category != null) 'category': category,
      'stock': stock,
      'condition_status': condition,
      'is_active': isActive ? 1 : 0,
      if (description != null) 'description': description,
    };

    if (imageFile != null) {
      final bytes = await imageFile.readAsBytes();
      data['image'] = MultipartFile.fromBytes(bytes, filename: imageFile.name);
    }

    final formData = FormData.fromMap(data);
    return dio.post('/items/$id', data: formData);
  }

  Future<Response> deleteItem(int id) {
    return dio.delete('/items/$id');
  }

  // ---------------- LOANS ----------------
  Future<Response> getActiveLoan() => dio.get('/loans/active');

  Future<Response> getLoans({String? status}) {
    return dio.get('/loans', queryParameters: {
      if (status != null) 'status': status,
    });
  }

  Future<Response> getLoanDetail(int id) => dio.get('/loans/$id');

  Future<Response> createLoan({
    required int itemId,
    required DateTime startTime,
    required DateTime endTime,
    required String purpose,
  }) {
    return dio.post('/loans', data: {
      'item_id': itemId,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'purpose': purpose,
    });
  }

  Future<Response> approveLoan(int loanId) =>
      dio.post('/loans/$loanId/approve');

  Future<Response> rejectLoan(int loanId, String reason) {
    return dio
        .post('/loans/$loanId/reject', data: {'rejection_reason': reason});
  }

  Future<Response> verifyQr(String token) {
    return dio.post('/loans/verify-qr', data: {'qr_code_token': token});
  }

  Future<Response> checkoutLoan(int loanId) =>
      dio.post('/loans/$loanId/checkout');

  Future<Response> returnLoan(int loanId, String condition, String? notes) {
    return dio.post('/loans/$loanId/return', data: {
      'return_condition': condition,
      'return_notes': notes,
    });
  }

  Future<Response> downloadPdf(int loanId) {
    return dio.get(
      '/loans/$loanId/pdf',
      options: Options(responseType: ResponseType.bytes),
    );
  }

  // ---------------- USERS (KHUSUS ADMIN) ----------------
  Future<Response> getUsers({String? role, String? status, String? search}) {
    return dio.get('/users', queryParameters: {
      if (role != null) 'role': role,
      if (status != null) 'status': status,
      if (search != null) 'search': search,
    });
  }

  Future<Response> createUser({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) {
    return dio.post('/users', data: {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'role': role,
    });
  }

  Future<Response> updateUser(int userId, Map<String, dynamic> data) {
    return dio.put('/users/$userId', data: data);
  }

  Future<Response> updateUserStatus(int userId, String status) {
    return dio.patch('/users/$userId/status', data: {'status': status});
  }

  Future<Response> resetUserPassword(int userId, String password) {
    return dio
        .post('/users/$userId/reset-password', data: {'password': password});
  }

  Future<Response> deleteUser(int userId) {
    return dio.delete('/users/$userId');
  }
}