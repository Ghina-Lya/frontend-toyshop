// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../utils/permission_helper.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;
  bool _load = true;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _load = true);
    try {
      _user = await ApiService.getMe();
    } catch (_) {
      _user = await ApiService.getSavedUser();
    }
    if (mounted) setState(() => _load = false);
  }

  Future<void> _changePhoto() async {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF7E22CE)),
              title: const Text('Dari Galeri'),
              onTap: () async {
                Navigator.pop(ctx);
                if (!await PermissionHelper.photos(context)) return;
                final f = await _picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 70,
                );
                if (f != null) await _upload(File(f.path));
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFFFF9F43)),
              title: const Text('Dari Kamera'),
              onTap: () async {
                Navigator.pop(ctx);
                if (!await PermissionHelper.camera(context)) return;
                final f = await _picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 70,
                );
                if (f != null) await _upload(File(f.path));
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _upload(File file) async {
    try {
      final u = await ApiService.updateProfile(foto: file);
      if (mounted) {
        setState(() => _user = u);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto berhasil diubah')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'.replaceAll('Exception: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFF7E22CE),
        foregroundColor: Colors.white,
      ),
      body: _load
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF7E22CE)))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor: Colors.grey[200],
                        backgroundImage: _user?.fotoProfil != null && _user!.fotoProfil!.isNotEmpty
                            ? CachedNetworkImageProvider(_user!.fotoProfil!)
                            : null,
                        child: (_user?.fotoProfil == null || _user!.fotoProfil!.isEmpty)
                            ? const Icon(Icons.person, size: 50, color: Colors.grey)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _changePhoto,
                          child: const CircleAvatar(
                            radius: 18,
                            backgroundColor: Color(0xFFFF9F43),
                            child: Icon(Icons.camera_alt, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _tile(Icons.person, 'Nama', _user?.nama ?? '-'),
                _tile(Icons.email, 'Email', _user?.email ?? '-'),
                _tile(Icons.badge, 'Role', (_user?.role ?? '-').toUpperCase()),
                const SizedBox(height: 32),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ApiService.logout();
                    if (mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (_) => false,
                      );
                    }
                  },
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Logout', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _tile(IconData icon, String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF7E22CE)),
        title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
      ),
    );
  }
}