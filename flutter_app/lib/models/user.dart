class AppUser {
  final int id;
  final String name;
  final String email;
  final String role;
  final int? branchId;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.branchId,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      branchId: json['branchId'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'branchId': branchId,
      };

  bool get isAdmin => role == 'admin';
}
