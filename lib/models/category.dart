class Category {
  final int id;
  final String nama;
  final String? deskripsi;

  Category({required this.id, required this.nama, this.deskripsi});

  factory Category.fromJson(Map<String, dynamic> j) {
    return Category(
      id: j['id'] is int ? j['id'] : int.tryParse('${j['id']}') ?? 0,
      nama: j['nama']?.toString() ?? '',
      deskripsi: j['deskripsi']?.toString(),
    );
  }
}