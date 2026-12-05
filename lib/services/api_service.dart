import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/category.dart';
import '../models/product.dart';

class ApiService {
  static const baseUrl = 'https://backend-toyshop.vercel.app/api';

  static Future<String?> getToken() async =>
      (await SharedPreferences.getInstance()).getString('token');

  static Future<void> saveToken(String t) async =>
      (await SharedPreferences.getInstance()).setString('token', t);

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('token');
    await p.remove('user');
  }

  static Future<Map<String, String>> _jsonHeaders({bool auth = false}) async {
    final h = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final t = await getToken();
      if (t != null) h['Authorization'] = 'Bearer $t';
    }
    return h;
  }

  static Map<String, dynamic> _decode(http.Response r) {
    final body = r.body.trim();
    if (body.isEmpty) throw Exception('Empty response (${r.statusCode})');
    if (body.startsWith('<!') || body.startsWith('<html')) {
      throw Exception('Server error (${r.statusCode}). Check API URL.');
    }
    final d = jsonDecode(body);
    if (d is Map<String, dynamic>) return d;
    if (d is Map) return Map<String, dynamic>.from(d);
    throw Exception('Unexpected response');
  }

  static Future login(String email, String pass) async {
    final r = await http
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: await _jsonHeaders(),
          body: jsonEncode({'email': email, 'password': pass}),
        )
        .timeout(const Duration(seconds: 20));
    final d = _decode(r);
    if (r.statusCode == 200) {
      await saveToken(d['token']);
      await (await SharedPreferences.getInstance())
          .setString('user', jsonEncode(d['user']));
      return d;
    }
    throw Exception(d['message'] ?? 'Login failed');
  }

  static Future register({
    required String nama,
    required String email,
    required String password,
    File? foto,
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/auth/register'));
    req.fields['nama'] = nama;
    req.fields['email'] = email;
    req.fields['password'] = password;
    if (foto != null) {
      req.files.add(await http.MultipartFile.fromPath('foto_profil', foto.path));
    }
    final streamed = await req.send().timeout(const Duration(seconds: 40));
    final r = await http.Response.fromStream(streamed);
    final d = _decode(r);
    if (r.statusCode == 200 || r.statusCode == 201) {
      if (d['token'] != null) {
        await saveToken(d['token']);
        await (await SharedPreferences.getInstance())
            .setString('user', jsonEncode(d['user']));
      }
      return d;
    }
    throw Exception(d['message'] ?? 'Registration failed');
  }

  static Future<User> getMe() async {
    final r = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: await _jsonHeaders(auth: true),
    );
    final d = _decode(r);
    if (r.statusCode == 200) {
      final map = d['user'] != null ? Map<String, dynamic>.from(d['user']) : d;
      return User.fromJson(map);
    }
    throw Exception(d['message'] ?? 'Failed to load profile');
  }

  static Future<User?> getSavedUser() async {
    final s = (await SharedPreferences.getInstance()).getString('user');
    if (s == null) return null;
    return User.fromJson(jsonDecode(s));
  }

  static Future<User> updateProfile({String? nama, File? foto}) async {
    final req = http.MultipartRequest('PUT', Uri.parse('$baseUrl/auth/profile'));
    final t = await getToken();
    if (t != null) req.headers['Authorization'] = 'Bearer $t';
    if (nama != null && nama.isNotEmpty) req.fields['nama'] = nama;
    if (foto != null) {
      req.files.add(await http.MultipartFile.fromPath('foto_profil', foto.path));
    }
    final streamed = await req.send().timeout(const Duration(seconds: 40));
    final r = await http.Response.fromStream(streamed);
    final d = _decode(r);
    if (r.statusCode == 200) {
      final userJson = d['user'] ?? d;
      await (await SharedPreferences.getInstance())
          .setString('user', jsonEncode(userJson));
      return User.fromJson(Map<String, dynamic>.from(userJson));
    }
    throw Exception(d['message'] ?? 'Failed to update profile');
  }

  static Future<List<Category>> getCategories() async {
    final r = await http.get(Uri.parse('$baseUrl/categories'));
    final body = r.body.trim();
    if (body.startsWith('<!')) throw Exception('Server error loading categories');
    final d = jsonDecode(body);
    final list = d is List ? d : (d['data'] ?? []);
    return list
        .map<Category>((e) => Category.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<List<Product>> getProducts({int? categoryId}) async {
    var url = '$baseUrl/products';
    if (categoryId != null) url += '?category_id=$categoryId';
    final r = await http.get(Uri.parse(url));
    final body = r.body.trim();
    if (body.startsWith('<!')) throw Exception('Server error loading products');
    final d = jsonDecode(body);
    final list = d is List ? d : (d['data'] ?? []);
    return list
        .map<Product>((e) => Product.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future createProduct({
    required String nama,
    required String deskripsi,
    required double harga,
    required int stok,
    required int categoryId,
    File? gambar,
  }) async {
    if (harga <= 0 || harga > 999999999) {
      throw Exception('Invalid price (max 999,999,999)');
    }
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/products'));
    final t = await getToken();
    if (t != null) req.headers['Authorization'] = 'Bearer $t';
    req.fields.addAll({
      'nama': nama,
      'deskripsi': deskripsi,
      'harga': harga.toString(),
      'stok': stok.toString(),
      'category_id': categoryId.toString(),
    });
    if (gambar != null) {
      req.files.add(await http.MultipartFile.fromPath('gambar', gambar.path));
    }
    final streamed = await req.send().timeout(const Duration(seconds: 40));
    final r = await http.Response.fromStream(streamed);
    final d = _decode(r);
    if (r.statusCode != 200 && r.statusCode != 201) {
      throw Exception(d['message'] ?? 'Failed to create product');
    }
  }

  static Future updateProduct({
    required int id,
    required String nama,
    required String deskripsi,
    required double harga,
    required int stok,
    required int categoryId,
    File? gambar,
  }) async {
    if (harga <= 0 || harga > 999999999) {
      throw Exception('Invalid price (max 999,999,999)');
    }
    final req = http.MultipartRequest('PUT', Uri.parse('$baseUrl/products/$id'));
    final t = await getToken();
    if (t != null) req.headers['Authorization'] = 'Bearer $t';
    req.fields.addAll({
      'nama': nama,
      'deskripsi': deskripsi,
      'harga': harga.toString(),
      'stok': stok.toString(),
      'category_id': categoryId.toString(),
    });
    if (gambar != null) {
      req.files.add(await http.MultipartFile.fromPath('gambar', gambar.path));
    }
    final streamed = await req.send().timeout(const Duration(seconds: 40));
    final r = await http.Response.fromStream(streamed);
    final d = _decode(r);
    if (r.statusCode != 200) {
      throw Exception(d['message'] ?? 'Failed to update product');
    }
  }

  static Future deleteProduct(int id) async {
    final r = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: await _jsonHeaders(auth: true),
    );
    if (r.statusCode != 200 && r.statusCode != 204) {
      final d = _decode(r);
      throw Exception(d['message'] ?? 'Failed to delete');
    }
  }

  static Future createOrder(int productId, int qty) async {
    final r = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: await _jsonHeaders(auth: true),
      body: jsonEncode({'product_id': productId, 'quantity': qty}),
    );
    final d = _decode(r);
    if (r.statusCode != 200 && r.statusCode != 201) {
      throw Exception(d['message'] ?? 'Checkout failed');
    }
    return d;
  }

  static Future<List> getOrders() async {
    final r = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: await _jsonHeaders(auth: true),
    );
    if (r.statusCode == 401) {
      throw Exception('Session expired. Please login again.');
    }
    final body = r.body.trim();
    if (body.startsWith('<!')) throw Exception('Server error loading orders');
    final d = jsonDecode(body);
    if (r.statusCode == 200) {
      if (d is List) return d;
      if (d is Map && d['data'] != null) return List.from(d['data']);
      return [];
    }
    throw Exception((d is Map ? d['message'] : null) ?? 'Failed to load orders');
  }
}