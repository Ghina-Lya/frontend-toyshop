class User {
  final int id;
  final String nama;
  final String email;
  final String role;
  final String? fotoProfil;

  User({required this.id, required this.nama, required this.email, required this.role, this.fotoProfil});

  factory User.fromJson(Map<String, dynamic> j) => User(
    id: j['id'],
    nama: j['nama'] ?? j['name'] ?? '',
    email: j['email'] ?? '',
    role: j['role'] ?? 'customer',
    fotoProfil: j['foto_profil'],
  );

  bool get isAdmin => role.toLowerCase() == 'admin';
}