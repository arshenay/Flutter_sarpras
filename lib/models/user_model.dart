class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String role; // 'admin' | 'user'
  final String status; // 'active' | 'suspended'

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.status = 'active',
  });

  bool get isAdmin => role == 'admin';
  bool get isSuspended => status == 'suspended';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      role: json['role'] ?? 'user',
      status: json['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'status': status,
      };
}