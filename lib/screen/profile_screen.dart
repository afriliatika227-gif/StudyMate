
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data_diri_screen.dart';
import 'pengaturan_screen.dart';

const Color _plum = Color(0xFF66527F);
const Color _darkPlum = Color(0xFF423650);
const Color _pink = Color(0xFFD7799E);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String nama = 'Tika Afrilia';
  Uint8List? fotoProfil;
  bool isLoading = true;

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get background =>
      Theme.of(context).scaffoldBackgroundColor;

  Color get cardColor =>
      Theme.of(context).cardColor;

  Color get textColor =>
      Theme.of(context).colorScheme.onSurface;

  Color get mutedColor => isDark
      ? const Color(0xFFB7AFC5)
      : const Color(0xFF8B8494);

  Color get lineColor => isDark
      ? const Color(0xFF3B344B)
      : const Color(0xFFEAE5EF);

  Color get softLavender => isDark
      ? const Color(0xFF352B45)
      : const Color(0xFFF0EBF7);

  Color get softPink => isDark
      ? const Color(0xFF422D3A)
      : const Color(0xFFFFF0F5);

  Color get softMint => isDark
      ? const Color(0xFF263D35)
      : const Color(0xFFE8F5EF);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final namaTersimpan = prefs.getString('profile_nama');
      final fotoBase64 = prefs.getString('profile_foto');

      Uint8List? foto;

      if (fotoBase64 != null && fotoBase64.isNotEmpty) {
        try {
          foto = base64Decode(fotoBase64);
        } catch (_) {
          foto = null;
        }
      }

      if (!mounted) return;

      setState(() {
        nama = namaTersimpan ?? 'Tika Afrilia';
        fotoProfil = foto;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat data profil.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: background,
        body: const Center(
          child: CircularProgressIndicator(color: _plum),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          'Profile Saya',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: lineColor,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
        children: [
          _buildProfileHeader(),

          const SizedBox(height: 27),

          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: _pink,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(width: 9),
              Text(
                'Akun Saya',
                style: TextStyle(
                  color: textColor,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          _profileMenu(
            icon: Icons.person_outline_rounded,
            title: 'Data Diri',
            subtitle: 'Lihat dan ubah informasi diri',
            color: softLavender,
            iconColor: isDark
                ? const Color(0xFFC6A9F0)
                : _plum,
            onTap: _openDataDiri,
          ),

          const SizedBox(height: 11),

          _profileMenu(
            icon: Icons.settings_outlined,
            title: 'Pengaturan',
            subtitle: 'Atur preferensi aplikasi',
            color: softPink,
            iconColor: _pink,
            onTap: _openSettings,
          ),

          const SizedBox(height: 11),

          _profileMenu(
            icon: Icons.auto_awesome_outlined,
            title: 'Tentang StudyMate',
            subtitle: 'Kenali aplikasi StudyMate',
            color: softMint,
            iconColor: const Color(0xFF36A875),
            onTap: () {
              _showInfo(
                'Tentang StudyMate',
                'StudyMate adalah aplikasi untuk membantu '
                    'mahasiswa mengelola aktivitas akademik, '
                    'jadwal, tugas, dan deadline.',
              );
            },
          ),

          const SizedBox(height: 25),

          _buildMotivationCard(),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [
                  Color(0xFF352B45),
                  Color(0xFF3D2938),
                ]
              : const [
                  Color(0xFFF0EBF7),
                  Color(0xFFFFF5F8),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: lineColor,
        ),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: cardColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _plum.withValues(alpha: 0.12),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 49,
                  backgroundColor: softLavender,
                  backgroundImage: fotoProfil != null
                      ? MemoryImage(fotoProfil!)
                      : null,
                  child: fotoProfil == null
                      ? Icon(
                          Icons.person_rounded,
                          size: 53,
                          color: isDark
                              ? const Color(0xFFC6A9F0)
                              : _plum,
                        )
                      : null,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _plum,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: cardColor,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: 15,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          Text(
            nama,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 9),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.school_rounded,
                  color: isDark
                      ? const Color(0xFFC6A9F0)
                      : _plum,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  'Mahasiswa',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFC6A9F0)
                        : _plum,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Text(
            'Terus bertumbuh, satu langkah setiap hari.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileMenu({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: lineColor),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 23,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,
                size: 23,
                color: mutedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMotivationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: lineColor),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.favorite_rounded,
            color: _pink,
            size: 23,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Pelan-pelan tidak apa-apa, yang penting tetap melangkah.',
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openDataDiri() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const DataDiriScreen(),
      ),
    );

    if (!mounted) return;
    await _loadProfile();
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PengaturanScreen(),
      ),
    );
  }

  void _showInfo(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          style: TextStyle(
            color: mutedColor,
            height: 1.6,
            fontSize: 13,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Tutup',
              style: TextStyle(
                color: isDark
                    ? const Color(0xFFC6A9F0)
                    : _plum,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
