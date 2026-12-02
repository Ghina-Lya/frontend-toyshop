import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/product.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

class ProductsScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  const ProductsScreen({super.key, required this.categoryId, required this.categoryName});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product> _list = [];
  User? _user;
  bool _load = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _load = true);
    _list = await ApiService.getProducts(categoryId: widget.categoryId);
    _user = await ApiService.getSavedUser();
    setState(() => _load = false);
  }

  @override
  Widget build(BuildContext context) {
    final admin = _user?.isAdmin ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryName)),
      floatingActionButton: admin
          ? FloatingActionButton(onPressed: () async {
              final ok = await Navigator.push(context, MaterialPageRoute(builder: (_) => ProductFormScreen(categoryId: widget.categoryId)));
              if (ok == true) _fetch();
            }, child: const Icon(Icons.add))
          : null,
      body: _load
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.72, crossAxisSpacing: 10, mainAxisSpacing: 10),
              itemCount: _list.length,
              itemBuilder: (_, i) {
                final p = _list[i];
                return GestureDetector(
                  onTap: () async {
                    final ok = await Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)));
                    if (ok == true) _fetch();
                  },
                  child: Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          child: p.gambar != null
                              ? CachedNetworkImage(imageUrl: p.gambar!, width: double.infinity, fit: BoxFit.cover)
                              : Container(color: Colors.grey[200], child: const Center(child: Icon(Icons.toys))),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.nama, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Text('Rp ${p.harga.toStringAsFixed(0)}', style: const TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    ]),
                  ),
                );
              },
            ),
    );
  }
}