import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/category.dart';
import '../models/product.dart';

class ApiService {
  // static const baseUrl = 'http://localhost:4001/api';
  static const baseUrl = 'http://10.88.3.40:4001/api';

  static Future<String?> getToken() async =>
      (await SharedPreferences.getInstance()).getString('token');

  static Future<void> saveToken(String t) async =>
      (await SharedPreferences.getInstance()).setString('token', t);

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('token');
    await p.remove('user');
  }

  static Future<Map<String, String>> _header({bool auth = false}) async {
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

  static Future login(String email, String pass) async {
    final r = await http
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: await _header(),
          body: jsonEncode({'email': email, 'password': pass}),
        )
        .timeout(const Duration(seconds: 15));

    final d = jsonDecode(r.body);
    if (r.statusCode == 200) {
      await saveToken(d['token']);
      await (await SharedPreferences.getInstance())
          .setString('user', jsonEncode(d['user']));
      return d;
    }
    throw Exception(d['message'] ?? 'Login gagal');
  }

  static Future register({
    required String nama,
    required String email,
    required String password,
    File? foto,
  }) async {
    final req =
        http.MultipartRequest('POST', Uri.parse('$baseUrl/auth/register'));
    req.fields['nama'] = nama;
    req.fields['email'] = email;
    req.fields['password'] = password;
    if (foto != null) {
      req.files
          .add(await http.MultipartFile.fromPath('foto_profil', foto.path));
    }
    final streamed = await req.send().timeout(const Duration(seconds: 20));
    final r = await http.Response.fromStream(streamed);
    final d = jsonDecode(r.body);
    if (r.statusCode == 200 || r.statusCode == 201) {
      if (d['token'] != null) {
        await saveToken(d['token']);
        await (await SharedPreferences.getInstance())
            .setString('user', jsonEncode(d['user']));
      }
      return d;
    }
    throw Exception(d['message'] ?? 'Register gagal');
  }

  static Future<User> getMe() async {
    final r = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: await _header(auth: true),
    );
    final d = jsonDecode(r.body);
    if (r.statusCode == 200) {
      return User.fromJson(d is Map && d['user'] != null ? d['user'] : d);
    }
    throw Exception('Gagal ambil user');
  }

  static Future<User?> getSavedUser() async {
    final s = (await SharedPreferences.getInstance()).getString('user');
    return s == null ? null : User.fromJson(jsonDecode(s));
  }

  static Future<User> updateProfile({String? nama, File? foto}) async {
    final req =
        http.MultipartRequest('PUT', Uri.parse('$baseUrl/auth/profile'));
    final t = await getToken();
    if (t != null) req.headers['Authorization'] = 'Bearer $t';
    if (nama != null) req.fields['nama'] = nama;
    if (foto != null) {
      req.files
          .add(await http.MultipartFile.fromPath('foto_profil', foto.path));
    }
    final r = await http.Response.fromStream(await req.send());
    final d = jsonDecode(r.body);
    if (r.statusCode == 200) {
      final userJson = d['user'] ?? d;
      await (await SharedPreferences.getInstance())
          .setString('user', jsonEncode(userJson));
      return User.fromJson(userJson);
    }
    throw Exception(d['message'] ?? 'Gagal update profil');
  }

  static Future<List<Category>> getCategories() async {
    final r = await http.get(Uri.parse('$baseUrl/categories'));
    final d = jsonDecode(r.body);
    final list = d is List ? d : (d['data'] ?? []);
    return list.map<Category>((e) => Category.fromJson(e)).toList();
  }

  static Future<List<Product>> getProducts({int? categoryId}) async {
    var url = '$baseUrl/products';
    if (categoryId != null) url += '?category_id=$categoryId';
    final r = await http.get(Uri.parse(url));
    final d = jsonDecode(r.body);
    final list = d is List ? d : (d['data'] ?? []);
    return list.map<Product>((e) => Product.fromJson(e)).toList();
  }

  static Future createProduct({
    required String nama,
    required String deskripsi,
    required double harga,
    required int stok,
    required int categoryId,
    File? gambar,
  }) async {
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
    final r = await http.Response.fromStream(await req.send());
    final d = jsonDecode(r.body);
    if (r.statusCode != 200 && r.statusCode != 201) {
      throw Exception(d['message'] ?? 'Gagal menambah produk');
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
    final req =
        http.MultipartRequest('PUT', Uri.parse('$baseUrl/products/$id'));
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
    final r = await http.Response.fromStream(await req.send());
    final d = jsonDecode(r.body);
    if (r.statusCode != 200) {
      throw Exception(d['message'] ?? 'Gagal update produk');
    }
  }

  static Future deleteProduct(int id) async {
    final r = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: await _header(auth: true),
    );
    if (r.statusCode != 200 && r.statusCode != 204) {
      throw Exception('Gagal hapus');
    }
  }

  static Future createOrder(int productId, int qty) async {
    final r = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: await _header(auth: true),
      body: jsonEncode({'product_id': productId, 'quantity': qty}),
    );
    final d = jsonDecode(r.body);
    if (r.statusCode != 200 && r.statusCode != 201) {
      throw Exception(d['message'] ?? 'Gagal order');
    }
    return d;
  }

  static Future<List> getOrders() async {
    final r = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: await _header(auth: true),
    );
    if (r.statusCode == 401) {
      throw Exception('Sesi habis, silakan login ulang');
    }
    final d = jsonDecode(r.body);
    if (r.statusCode == 200) {
      if (d is List) return d;
      if (d is Map && d['data'] != null) return List.from(d['data']);
      return [];
    }
    throw Exception(d['message'] ?? 'Gagal mengambil pesanan');
  }
}