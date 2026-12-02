import 'package:flutter/material.dart';
import '../services/api_service.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  List _orders = [];
  bool _load = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _load = true;
      _error = null;
    });
    try {
      final data = await ApiService.getOrders();
      if (!mounted) return;
      setState(() {
        _orders = data;
        _load = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _load = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
        backgroundColor: const Color(0xFF7E22CE),
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _fetch, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _load
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF7E22CE)))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _fetch,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : _orders.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('No orders yet', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetch,
                      color: const Color(0xFF7E22CE),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _orders.length,
                        itemBuilder: (_, i) {
                          final o = _orders[i];
                          final items = o['items'] as List? ?? [];
                          final total = o['total_harga'] ?? 0;
                          final tanggal = o['created_at'] != null
                              ? o['created_at'].toString().substring(0, 10)
                              : '';
                          final namaUser = o['nama_user'] ?? '';

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ExpansionTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFF7E22CE).withValues(alpha: 0.15),
                                child: const Icon(Icons.receipt, color: Color(0xFF7E22CE)),
                              ),
                              title: Text(
                                'Order #${o['id']} — Rp $total',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                namaUser.isNotEmpty ? '$namaUser • $tanggal' : tanggal,
                              ),
                              children: items.isEmpty
                                  ? const [ListTile(title: Text('Tidak ada item'))]
                                  : items.map<Widget>((item) {
                                      return ListTile(
                                        dense: true,
                                        title: Text(item['produk_nama'] ?? 'Produk #${item['product_id']}'),
                                        subtitle: Text(
                                          'Qty: ${item['jumlah']} × Rp ${item['harga_satuan']}',
                                        ),
                                      );
                                    }).toList(),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}