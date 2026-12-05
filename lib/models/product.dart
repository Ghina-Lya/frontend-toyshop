class Product {
  final int id;
  final int categoryId;
  final String nama;
  final String? deskripsi;
  final double harga;
  final int stok;
  final String? gambar;

  Product({
    required this.id,
    required this.categoryId,
    required this.nama,
    this.deskripsi,
    required this.harga,
    required this.stok,
    this.gambar,
  });

  factory Product.fromJson(Map<String, dynamic> j) {
    return Product(
      id: j['id'] is int ? j['id'] : int.tryParse('${j['id']}') ?? 0,
      categoryId: j['category_id'] is int
          ? j['category_id']
          : int.tryParse('${j['category_id']}') ?? 0,
      nama: j['nama']?.toString() ?? '',
      deskripsi: j['deskripsi']?.toString(),
      harga: double.tryParse('${j['harga']}') ?? 0,
      stok: int.tryParse('${j['stok']}') ?? 0,
      gambar: j['gambar']?.toString(),
    );
  }
}