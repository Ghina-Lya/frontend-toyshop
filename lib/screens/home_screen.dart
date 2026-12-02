import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Category> _cats = [];
  List<Product> _products = [];
  Category? _selectedCategory;
  bool _load = true;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _checkAdmin();
  }

  Future<void> _checkAdmin() async {
    final user = await ApiService.getSavedUser();
    setState(() => _isAdmin = user?.isAdmin ?? false);
  }

  Future<void> _fetchCategories() async {
    setState(() => _load = true);
    try {
      _cats = await ApiService.getCategories();
    } catch (_) {}
    setState(() => _load = false);
  }

  Future<void> _fetchProducts(int categoryId) async {
    setState(() => _load = true);
    try {
      _products = await ApiService.getProducts(categoryId: categoryId);
    } catch (_) {}
    setState(() => _load = false);
  }

  void _onCategoryTap(Category cat) {
    setState(() => _selectedCategory = cat);
    _fetchProducts(cat.id);
  }

  void _backToCategories() {
    setState(() {
      _selectedCategory = null;
      _products = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedCategory == null ? 'Toy Vibez' : _selectedCategory!.nama),
        centerTitle: true,
        backgroundColor: const Color(0xFF7E22CE),
        foregroundColor: Colors.white,
        leading: _selectedCategory != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _backToCategories,
              )
            : null,
      ),
      floatingActionButton: _isAdmin && _selectedCategory != null
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFFF6B35),
              onPressed: () async {
                final ok = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductFormScreen(categoryId: _selectedCategory!.id),
                  ),
                );
                if (ok == true) _fetchProducts(_selectedCategory!.id);
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: _load
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF7E22CE)))
          : _selectedCategory == null
              ? _buildCategoryGrid()
              : _buildProductGrid(),
    );
  }

  Widget _buildCategoryGrid() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF7E22CE),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Find Your Child Favorite Toy! 🎁',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Choose a category below to start shopping.',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Kategori Mainan',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _cats.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemBuilder: (_, i) {
            final c = _cats[i];
            return GestureDetector(
              onTap: () => _onCategoryTap(c),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: const Color(0xFF7E22CE).withValues(alpha: 0.12),
                      child: const Icon(Icons.toys, color: Color(0xFFFF9F43), size: 28),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      c.nama,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildProductGrid() {
    if (_products.isEmpty) {
      return const Center(child: Text('Belum ada produk di kategori ini'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (_, i) {
        final p = _products[i];
        return GestureDetector(
          onTap: () async {
            final ok = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
            );
            if (ok == true && _selectedCategory != null) {
              _fetchProducts(_selectedCategory!.id);
            }
          },
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // GAMBAR PRODUK
                Expanded(
                  child: p.gambar != null && p.gambar!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: p.gambar!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.toys, size: 40, color: Colors.grey),
                          ),
                        )
                      : Container(
                          width: double.infinity,
                          color: Colors.grey[200],
                          child: const Icon(Icons.toys, size: 40, color: Colors.grey),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rp ${p.harga.toStringAsFixed(0)}',
                        style: 
                        const TextStyle(
                          color: Color(0xFFFF6B35),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}