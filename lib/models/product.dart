class Product {
  final int id;
  final String nama;
  final String? deskripsi;
  final double harga;
  final int stok;
  final String? gambar;
  final int categoryId;

  Product({
    required this.id,
    required this.nama,
    this.deskripsi,
    required this.harga,
    required this.stok,
    this.gambar,
    required this.categoryId,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'],
        nama: j['nama'] ?? j['name'] ?? '',
        deskripsi: j['deskripsi'],
        harga: double.tryParse(j['harga'].toString()) ?? 0,
        stok: j['stok'] ?? 0,
        gambar: j['gambar'], // penting!
        categoryId: j['category_id'] ?? 0,
      );
}