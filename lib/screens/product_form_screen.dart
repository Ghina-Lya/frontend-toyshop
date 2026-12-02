import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../utils/permission_helper.dart';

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
  final _picker = ImagePicker();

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
      _cats = await ApiService.getCategories();
      setState(() {});
    } catch (_) {}
  }

  Future<void> _selectPicture() async {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: primaryPurple),
              title: const Text('Dari Galeri'),
              onTap: () async {
                Navigator.pop(ctx);
                if (!await PermissionHelper.photos(context)) return;
                final f = await _picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 70,
                );
                if (f != null && mounted) setState(() => _gambar = File(f.path));
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: accentOrange),
              title: const Text('Dari Kamera'),
              onTap: () async {
                Navigator.pop(ctx);
                if (!await PermissionHelper.camera(context)) return;
                final f = await _picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 70,
                );
                if (f != null && mounted) setState(() => _gambar = File(f.path));
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_catId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori')),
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
          harga: double.parse(_harga.text),
          stok: int.parse(_stok.text),
          categoryId: _catId!,
          gambar: _gambar,
        );
      } else {
        await ApiService.createProduct(
          nama: _nama.text.trim(),
          deskripsi: _deskripsi.text.trim(),
          harga: double.parse(_harga.text),
          stok: int.parse(_stok.text),
          categoryId: _catId!,
          gambar: _gambar,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'.replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _load = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk'),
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
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, size: 40, color: primaryPurple),
                            SizedBox(height: 8),
                            Text('Pilih gambar (Galeri / Kamera)'),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(
                  labelText: 'Nama Produk',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deskripsi,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _harga,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stok,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _catId,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: _cats
                    .map((c) =>
                        DropdownMenuItem(value: c.id, child: Text(c.nama)))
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
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(isEdit ? 'Simpan' : 'Tambah'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}