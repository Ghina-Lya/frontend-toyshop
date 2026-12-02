class Category {
  final int id;
  final String nama;
  Category({required this.id, required this.nama});
  factory Category.fromJson(Map<String, dynamic> j) => Category(id: j['id'], nama: j['nama'] ?? j['name'] ?? '');
}