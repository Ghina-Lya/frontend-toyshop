import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  final int? categoryId;

  const ProductFormScreen({super.key, this.product, this.categoryId});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _deskripsi = TextEditingController();
  final _harga = TextEditingController();
  final _stok = TextEditingController();
  List<Category> _cats = [];
  int? _catId;
  File? _gambar;
  bool _load = false;

  static const Color primaryPurple = Color(0xFF7E22CE);
  static const Color accentOrange = Color(0xFFFF9F43);

  bool get isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    _loadCats();
    final p = widget.product;
    if (p != null) {
      _nama.text = p.nama;
      _deskripsi.text = p.deskripsi ?? '';
      _harga.text = p.harga.toStringAsFixed(0);
      _stok.text = p.stok.toString();
      _catId = p.categoryId;
    } else {
      _catId = widget.categoryId;
    }
  }

  Future<void> _loadCats() async {
    try {
      final list = await ApiService.getCategories();
      if (mounted) setState(() => _cats = list);
    } catch (_) {}
  }

  Future<void> _selectPicture() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: primaryPurple),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: accentOrange),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final f = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 60,
    );
    if (f != null && mounted) setState(() => _gambar = File(f.path));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_catId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    final price = double.tryParse(_harga.text.trim());
    if (price == null || price <= 0 || price > 999999999) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid price (max 999,999,999)')),
      );
      return;
    }

    setState(() => _load = true);
    try {
      if (isEdit) {
        await ApiService.updateProduct(
          id: widget.product!.id,
          nama: _nama.text.trim(),
          deskripsi: _deskripsi.text.trim(),
          harga: price,
          stok: int.parse(_stok.text.trim()),
          categoryId: _catId!,
          gambar: _gambar,
        );
      } else {
        await ApiService.createProduct(
          nama: _nama.text.trim(),
          deskripsi: _deskripsi.text.trim(),
          harga: price,
          stok: int.parse(_stok.text.trim()),
          categoryId: _catId!,
          gambar: _gambar,
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'.replaceAll('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _load = false);
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _deskripsi.dispose();
    _harga.dispose();
    _stok.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Product' : 'Add Product'),
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            children: [
              GestureDetector(
                onTap: _selectPicture,
                child: Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _gambar != null
                      ? Image.file(_gambar!, fit: BoxFit.cover)
                      : (isEdit &&
                              widget.product?.gambar != null &&
                              widget.product!.gambar!.isNotEmpty)
                          ? Image.network(
                              widget.product!.gambar!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Center(
                                child: Icon(Icons.broken_image, size: 40),
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo,
                                    size: 40, color: primaryPurple),
                                SizedBox(height: 8),
                                Text('Tap to choose image (Gallery / Camera)'),
                              ],
                            ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deskripsi,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _harga,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Price',
                  border: OutlineInputBorder(),
                  helperText: 'Max 999,999,999',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  final n = double.tryParse(v);
                  if (n == null || n <= 0) return 'Invalid price';
                  if (n > 999999999) return 'Max 999,999,999';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stok,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stock',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _catId,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _cats
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.nama),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _catId = v),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _load ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _load
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEdit ? 'Save' : 'Add Product'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}