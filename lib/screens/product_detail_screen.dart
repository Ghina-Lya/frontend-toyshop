// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/product.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  User? _user;
  int _qty = 1;
  bool _load = false;

  @override
  void initState() {
    super.initState();
    ApiService.getSavedUser().then((u) => setState(() => _user = u));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final admin = _user?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.nama),
        backgroundColor: const Color(0xFF7E22CE), // Ungu
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: p.gambar != null
                ? CachedNetworkImage(imageUrl: p.gambar!, fit: BoxFit.cover)
                : Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.toys, size: 80, color: Colors.grey),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.nama,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Rp ${p.harga.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFFFF6B35), // Orange
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('Stok: ${p.stok}'),
                const SizedBox(height: 12),
                Text(p.deskripsi ?? '-'),
                const SizedBox(height: 24),

                // ================= CUSTOMER =================
                if (!admin) ...[
                  Row(
                    children: [
                      const Text('Jumlah: '),
                      IconButton(
                        onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                        icon: const Icon(Icons.remove_circle_outline, color: Color(0xFFFF5252)),
                      ),
                      Text('$_qty', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      IconButton(
                        onPressed: _qty < p.stok ? () => setState(() => _qty++) : null,
                        icon: const Icon(Icons.add_circle_outline, color: Color(0xFFFF5252)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _load
                          ? null
                          : () async {
                              setState(() => _load = true);
                              try {
                                await ApiService.createOrder(p.id, _qty);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Berhasil checkout')),
                                  );
                                  Navigator.pop(context);
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(SnackBar(content: Text('$e')));
                                }
                              } finally {
                                if (mounted) setState(() => _load = false);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7E22CE), // Ungu
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _load
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Checkout'),
                    ),
                  ),
                ]

                // ================= ADMIN =================
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final ok = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductFormScreen(product: p),
                              ),
                            );
                            if (ok == true && mounted) Navigator.pop(context, true);
                          },
                          icon: const Icon(Icons.edit, color: Color(0xFF7E22CE)),
                          label: const Text('Edit', style: TextStyle(color: Color(0xFF7E22CE))),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF7E22CE)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await ApiService.deleteProduct(p.id);
                            if (mounted) Navigator.pop(context, true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE53935), // Merah
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.delete),
                          label: const Text('Delete'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}