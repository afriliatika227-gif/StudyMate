
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import 'mata_kuliah_screen.dart';
import 'tugas_screen.dart';
import 'jadwal_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  int jumlahMataKuliah = 0;
  int jumlahTugasAktif = 0;
  int jumlahDeadline = 0;
  bool sedangMemuat = true;

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get plum => Theme.of(context).colorScheme.primary;
  Color get darkPlum => Theme.of(context).colorScheme.onSurface;
  Color get muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get background => Theme.of(context).scaffoldBackgroundColor;
  Color get surface => Theme.of(context).colorScheme.surface;
  Color get border => Theme.of(context).colorScheme.outlineVariant;

  Color get lavender => isDark
      ? const Color(0xFF352A49)
      : const Color(0xFFF0EAFE);

  Color get pink => isDark
      ? const Color(0xFF422D3B)
      : const Color(0xFFFCEBF2);

  Color get peach => isDark
      ? const Color(0xFF443729)
      : const Color(0xFFFFF1E2);

  Color get bannerStart => isDark
      ? const Color(0xFF49385F)
      : const Color(0xFFE7DDFB);

  Color get bannerEnd => isDark
      ? const Color(0xFF3D304B)
      : const Color(0xFFF6EAF5);

  Color get cardPurple => isDark
      ? const Color(0xFF352A49)
      : const Color(0xFFE7DDFB);

  Color get cardBorder => isDark
      ? const Color(0xFF514263)
      : const Color(0xFFDCD0F0);

  @override
  void initState() {
    super.initState();
    _muatRingkasan();
  }

  Future<void> _muatRingkasan() async {
    try {
      final hasilMataKuliah = await _db.getCourses();
      final hasilTugas = await _db.getTasks();
      final sekarang = DateTime.now();

      int tugasAktif = 0;
      int deadline = 0;

      for (final item in hasilTugas) {
        final status = '${item['status'] ?? ''}';

        if (status == 'Selesai') continue;

        tugasAktif++;

        final tanggal = _parseDeadline(
          '${item['deadline'] ?? ''}',
          '${item['deadline_time'] ?? '23:59'}',
        );

        if (tanggal != null && !tanggal.isBefore(sekarang)) {
          deadline++;
        }
      }

      if (!mounted) return;

      setState(() {
        jumlahMataKuliah = hasilMataKuliah.length;
        jumlahTugasAktif = tugasAktif;
        jumlahDeadline = deadline;
        sedangMemuat = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat ringkasan dashboard: $e');

      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Gagal memuat ringkasan akademik.'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  DateTime? _parseDeadline(String tanggal, String waktu) {
    try {
      final bagian = tanggal.split(' ');
      if (bagian.length != 3) return null;

      final hari = int.parse(bagian[0]);
      final tahun = int.parse(bagian[2]);

      const bulanIndonesia = {
        'Januari': 1,
        'Februari': 2,
        'Maret': 3,
        'April': 4,
        'Mei': 5,
        'Juni': 6,
        'Juli': 7,
        'Agustus': 8,
        'September': 9,
        'Oktober': 10,
        'November': 11,
        'Desember': 12,
      };

      final bulan = bulanIndonesia[bagian[1]];
      if (bulan == null) return null;

      final bagianWaktu = waktu.split(':');
      if (bagianWaktu.length != 2) return null;

      final jam = int.parse(bagianWaktu[0]);
      final menit = int.parse(bagianWaktu[1]);

      if (jam < 0 || jam > 23 || menit < 0 || menit > 59) {
        return null;
      }

      final hasil = DateTime(tahun, bulan, hari, jam, menit);

      if (hasil.year != tahun ||
          hasil.month != bulan ||
          hasil.day != hari) {
        return null;
      }

      return hasil;
    } catch (_) {
      return null;
    }
  }

  Future<void> _bukaHalaman(Widget halaman) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => halaman),
    );

    if (!mounted) return;
    await _muatRingkasan();
  }

  String _tanggalHariIni() {
    const hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final now = DateTime.now();

    return '${hari[now.weekday - 1]}, ${now.day} ${bulan[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: RefreshIndicator(
          color: plum,
          onRefresh: _muatRingkasan,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: lavender,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        Icons.school_rounded,
                        color: plum,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'StudyMate',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: darkPlum,
                              letterSpacing: -0.6,
                            ),
                          ),
                          Text(
                            'Your Academic Companion',
                            style: TextStyle(
                              fontSize: 11,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _headerButton(
                      Icons.notifications_none_rounded,
                      () => _bukaHalaman(const TugasScreen()),
                    ),
                  ],
                ),

                const SizedBox(height: 27),

                // SAPAAN
                Text(
                  'Halo, Tika Afrilia!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: darkPlum,
                    letterSpacing: -0.7,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  'Semangat terus untuk hari ini!',
                  style: TextStyle(
                    fontSize: 14,
                    color: muted,
                  ),
                ),

                const SizedBox(height: 20),

                // BANNER MOTIVASI
                Container(
                  width: double.infinity,
                  height: 174,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? const [
                              Color(0xFF49365F),
                              Color(0xFF30263F),
                              Color(0xFF292235),
                            ]
                          : const [
                              Color(0xFFE8DDFB),
                              Color(0xFFF2E9FA),
                              Color(0xFFFCEBF2),
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF59466E)
                          : const Color(0xFFE4D7F2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: plum.withValues(
                          alpha: isDark ? 0.15 : 0.10,
                        ),
                        blurRadius: 18,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: Stack(
                      children: [
                        // ORNAMEN DEKORATIF
                        Positioned(
                          right: 65,
                          top: -65,
                          child: Container(
                            width: 145,
                            height: 145,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(
                                alpha: isDark ? 0.035 : 0.25,
                              ),
                            ),
                          ),
                        ),

                        Positioned(
                          right: -35,
                          bottom: -75,
                          child: Container(
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(
                                alpha: isDark ? 0.035 : 0.22,
                              ),
                            ),
                          ),
                        ),

                        // KONTEN BANNER
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            19, 17, 13, 17,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 6,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    // LABEL
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.white.withValues(
                                                alpha: 0.10,
                                              )
                                            : Colors.white.withValues(
                                                alpha: 0.65,
                                              ),
                                        borderRadius:
                                            BorderRadius.circular(30),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.auto_awesome_rounded,
                                            size: 12,
                                            color: isDark
                                                ? const Color(0xFFE4C9FF)
                                                : const Color(0xFF7955A6),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            'INSPIRASI HARI INI',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.7,
                                              color: isDark
                                                  ? const Color(0xFFE8D5FF)
                                                  : const Color(0xFF7552A6),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Text(
                                      'Belajar hari ini,',
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.6,
                                        color: isDark
                                            ? const Color(0xFFF7F0FF)
                                            : const Color(0xFF49365F),
                                      ),
                                    ),

                                    const SizedBox(height: 3),

                                    Text(
                                      'untuk masa depan yang lebih baik.',
                                      style: TextStyle(
                                        fontSize: 11,
                                        height: 1.5,
                                        fontWeight: FontWeight.w500,
                                        color: isDark
                                            ? const Color(0xFFD9CBEA)
                                            : const Color(0xFF695778),
                                      ),
                                    ),

                                    const SizedBox(height: 11),

                                    Row(
                                      children: [
                                        Icon(
                                          Icons.favorite_rounded,
                                          size: 12,
                                          color: isDark
                                              ? const Color(0xFFFFB9D2)
                                              : const Color(0xFFD7799E),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          'Satu langkah setiap hari',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? const Color(0xFFE9D8F8)
                                                : const Color(0xFF795E8D),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),

                              // GAMBAR BUKU
                              Expanded(
                                flex: 4,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      width: 116,
                                      height: 126,
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF59466E)
                                            : Colors.white.withValues(
                                                alpha: 0.65,
                                              ),
                                        borderRadius:
                                            BorderRadius.circular(23),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: isDark ? 0.15 : 0.08,
                                            ),
                                            blurRadius: 13,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                    ),

                                    ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(19),
                                      child: SizedBox(
                                        width: 105,
                                        height: 115,
                                        child: Image.network(
                                          'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?w=600',
                                          fit: BoxFit.cover,
                                          loadingBuilder:
                                              (context, child, progress) {
                                            if (progress == null) {
                                              return child;
                                            }

                                            return Container(
                                              color: lavender,
                                              child: Center(
                                                child:
                                                    CircularProgressIndicator(
                                                  color: plum,
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                            );
                                          },
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return Container(
                                              color: lavender,
                                              child: Icon(
                                                Icons.menu_book_rounded,
                                                color: plum,
                                                size: 42,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),

                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: Container(
                                        width: 29,
                                        height: 29,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFFD5B8F5)
                                              : const Color(0xFF7552A6),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isDark
                                                ? const Color(0xFF49365F)
                                                : const Color(0xFFF0E7FA),
                                            width: 2,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.auto_stories_rounded,
                                          size: 15,
                                          color: isDark
                                              ? const Color(0xFF352544)
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 27),

                // RINGKASAN AKADEMIK
                _sectionTitle('Ringkasan Akademik'),

                const SizedBox(height: 5),

                Text(
                  'Pantau aktivitas perkuliahanmu.',
                  style: TextStyle(
                    fontSize: 12,
                    color: muted,
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        number: sedangMemuat
                            ? '...'
                            : '$jumlahMataKuliah',
                        title: 'Mata Kuliah',
                        imageUrl:
                            'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?w=300',
                        color: lavender,
                        fallbackIcon: Icons.menu_book_rounded,
                        onTap: () => _bukaHalaman(
                          const MataKuliahScreen(),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: _summaryCard(
                        number: sedangMemuat
                            ? '...'
                            : '$jumlahTugasAktif',
                        title: 'Tugas Aktif',
                        imageUrl:
                            'https://images.unsplash.com/photo-1455390582262-044cdead277a?w=300',
                        color: pink,
                        fallbackIcon: Icons.assignment_rounded,
                        onTap: () => _bukaHalaman(
                          const TugasScreen(),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: _summaryCard(
                        number: sedangMemuat
                            ? '...'
                            : '$jumlahDeadline',
                        title: 'Deadline',
                        imageUrl:
                            'https://images.unsplash.com/photo-1506784983877-45594efa4cbe?w=300',
                        color: peach,
                        fallbackIcon: Icons.calendar_month_rounded,
                        onTap: () => _bukaHalaman(
                          const TugasScreen(),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // AKSES CEPAT
                Row(
                  children: [
                    Expanded(
                      child: _sectionTitle('Akses Cepat'),
                    ),
                    TextButton(
                      onPressed: () => _bukaHalaman(
                        const JadwalScreen(),
                      ),
                      child: Text(
                        'Lihat Jadwal',
                        style: TextStyle(
                          color: plum,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // FOTO MATA KULIAH
                _photoCard(
                  imageUrl:
                      'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?w=1000',
                  title: 'Mata Kuliah',
                  subtitle: 'Kelola daftar perkuliahanmu',
                  label: 'AKADEMIK',
                  onTap: () => _bukaHalaman(
                    const MataKuliahScreen(),
                  ),
                ),

                const SizedBox(height: 15),

                // FOTO TUGAS
                _photoCard(
                  imageUrl:
                      'https://images.unsplash.com/photo-1455390582262-044cdead277a?w=1000',
                  title: 'Tugas Kuliah',
                  subtitle: 'Pantau tugas dan tenggat waktumu',
                  label: 'PRODUKTIVITAS',
                  onTap: () => _bukaHalaman(
                    const TugasScreen(),
                  ),
                ),

                const SizedBox(height: 27),

                // AGENDA AKADEMIK
                _sectionTitle('Agenda Akademik'),

                const SizedBox(height: 6),

                Text(
                  _tanggalHariIni(),
                  style: TextStyle(
                    fontSize: 12,
                    color: muted,
                  ),
                ),

                const SizedBox(height: 13),

                Material(
                  color: surface,
                  borderRadius: BorderRadius.circular(17),
                  child: InkWell(
                    onTap: () => _bukaHalaman(
                      const JadwalScreen(),
                    ),
                    borderRadius: BorderRadius.circular(17),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 43,
                            height: 43,
                            decoration: BoxDecoration(
                              color: lavender,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              Icons.calendar_today_rounded,
                              color: plum,
                              size: 21,
                            ),
                          ),

                          const SizedBox(width: 13),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Periksa jadwal kuliah',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: darkPlum,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  'Pastikan agenda akademikmu tetap teratur.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: muted,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Icon(
                            Icons.chevron_right_rounded,
                            color: muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Center(
                  child: Text(
                    'StudyMate  •  Kelola aktivitas akademikmu',
                    style: TextStyle(
                      color: muted,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // JUDUL BAGIAN
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: darkPlum,
        letterSpacing: -0.4,
      ),
    );
  }

  // TOMBOL HEADER
  Widget _headerButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Icon(
            icon,
            color: darkPlum,
            size: 23,
          ),
        ),
      ),
    );
  }

  // KARTU RINGKASAN
  Widget _summaryCard({
    required String number,
    required String title,
    required String imageUrl,
    required Color color,
    required IconData fallbackIcon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: cardPurple,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 11,
            horizontal: 9,
          ),
          decoration: BoxDecoration(
            color: cardPurple,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: SizedBox(
                      width: 34,
                      height: 34,
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;

                          return Container(
                            color: color,
                            child: Center(
                              child: SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  color: plum,
                                  strokeWidth: 1.7,
                                ),
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: color,
                            child: Icon(
                              fallbackIcon,
                              color: plum,
                              size: 19,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        number,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: darkPlum,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: darkPlum,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // KARTU FOTO
  Widget _photoCard({
    required String imageUrl,
    required String title,
    required String subtitle,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 165,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;

                        return Container(
                          color: lavender,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: plum,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: lavender,
                          child: Center(
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: plum,
                              size: 35,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  Positioned(
                    top: 13,
                    left: 13,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF292333).withValues(
                                alpha: 0.94,
                              )
                            : Colors.white.withValues(alpha: 0.93),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? const Color(0xFFD5B8FF)
                              : const Color(0xFF7552A6),
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: darkPlum,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 11,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      width: 37,
                      height: 37,
                      decoration: BoxDecoration(
                        color: lavender,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: plum,
                        size: 19,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
