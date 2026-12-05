class User {
  final int id;
  final String nama;
  final String email;
  final String role;
  final String? fotoProfil;

  User({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.fotoProfil,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  factory User.fromJson(Map<String, dynamic> j) {
    return User(
      id: j['id'] is int ? j['id'] : int.tryParse('${j['id']}') ?? 0,
      nama: j['nama']?.toString() ?? '',
      email: j['email']?.toString() ?? '',
      role: j['role']?.toString() ?? 'customer',
      fotoProfil: j['foto_profil']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'email': email,
        'role': role,
        'foto_profil': fotoProfil,
      };
}