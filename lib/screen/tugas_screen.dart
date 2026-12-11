
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../services/notification_service.dart';
import 'tambah_tugas_screen.dart';
import 'daftar_tugas_status_screen.dart';

const Color _pink = Color(0xFFD7799E);
const Color _green = Color(0xFF36A875);
const Color _orange = Color(0xFFE6A34D);
const Color _red = Color(0xFFD65353);

class TugasScreen extends StatefulWidget {
  const TugasScreen({super.key});

  @override
  State<TugasScreen> createState() => _TugasScreenState();
}

class _TugasScreenState extends State<TugasScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Map<String, String>> tugas = [];

  bool _sedangMemuat = true;
  bool _sedangMenyimpan = false;

  String _filterStatus = 'Semua';
  String _kataKunci = '';

  // WARNA YANG MENGIKUTI TEMA STUDYMATE

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get background =>
      Theme.of(context).scaffoldBackgroundColor;

  Color get surface =>
      Theme.of(context).colorScheme.surface;

  Color get textColor =>
      Theme.of(context).colorScheme.onSurface;

  Color get muted =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  Color get line =>
      Theme.of(context).colorScheme.outlineVariant;

  Color get primary =>
      Theme.of(context).colorScheme.primary;

  Color get softBlue =>
      isDark ? const Color(0xFF352A49) : const Color(0xFFF0EBF7);

  Color get softPink =>
      isDark ? const Color(0xFF422D3B) : const Color(0xFFFFF0F5);

  Color get softMint =>
      isDark ? const Color(0xFF293D35) : const Color(0xFFE8F5EF);

  Color get softPeach =>
      isDark ? const Color(0xFF443729) : const Color(0xFFFFF1E5);

  Color get softRed =>
      isDark ? const Color(0xFF452D32) : const Color(0xFFFFF0F0);

  Color get darkBlue => textColor;

  @override
  void initState() {
    super.initState();
    _inisialisasi();
  }

  Future<void> _inisialisasi() async {
    try {
      await NotificationService.initialize();
    } catch (e) {
      debugPrint('Gagal menginisialisasi notifikasi: $e');
    }

    await _muatTugas();
  }

  Future<void> _muatTugas() async {
    try {
      final dataDatabase = await _db.getTasks();

      final dataTugas = dataDatabase.map((item) {
        return <String, String>{
          'id': '${item['task_id']}',
          'judul': '${item['title'] ?? ''}',
          'mataKuliah': '${item['course_name'] ?? ''}',
          'deadline': '${item['deadline'] ?? ''}',
          'waktuDeadline': '${item['deadline_time'] ?? '23:59'}',
          'deskripsi': '${item['description'] ?? ''}',
          'status': '${item['status'] ?? 'Belum Dikerjakan'}',
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        tugas = dataTugas;
        _sedangMemuat = false;
      });

      await _jadwalkanSemuaPengingat();
    } catch (e) {
      debugPrint('Gagal memuat daftar tugas: $e');

      if (!mounted) return;

      setState(() {
        _sedangMemuat = false;
      });

      _pesan('Gagal memuat tugas dari database.');
    }
  }

  Future<void> _jadwalkanSemuaPengingat() async {
    for (final item in tugas) {
      await _aturPengingat(item);
    }
  }

  DateTime? _tanggalDanWaktu(Map<String, String> item) {
    try {
      final bagian = (item['deadline'] ?? '').split(' ');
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

      final waktu = (item['waktuDeadline'] ?? '23:59').split(':');
      if (waktu.length != 2) return null;

      final jam = int.parse(waktu[0]);
      final menit = int.parse(waktu[1]);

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

  Map<String, String> _gabungkanData(
    Map<String, String> dataLama,
    dynamic hasil,
  ) {
    final dataBaru = Map<String, String>.from(dataLama);

    if (hasil is Map) {
      for (final key in [
        'judul',
        'mataKuliah',
        'deadline',
        'waktuDeadline',
        'deskripsi',
        'status',
      ]) {
        if (hasil[key] != null) {
          dataBaru[key] = hasil[key].toString();
        }
      }
    }

    return dataBaru;
  }

  Future<void> _aturPengingat(Map<String, String> item) async {
    try {
      final id = int.tryParse(item['id'] ?? '');
      if (id == null) return;

      await NotificationService.cancelTaskReminders(id);

      if (item['status'] == 'Selesai') return;

      final deadline = _tanggalDanWaktu(item);

      if (deadline == null || !deadline.isAfter(DateTime.now())) {
        return;
      }

      await NotificationService.scheduleTaskReminders(
        taskId: id,
        title: item['judul'] ?? 'Tugas StudyMate',
        deadline: deadline,
      );
    } catch (e) {
      debugPrint('Gagal mengatur pengingat: $e');
    }
  }

  Future<void> _tambahTugas() async {
    if (_sedangMenyimpan) return;

    final hasil = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (_) => const TambahTugasScreen(),
      ),
    );

    if (!mounted || hasil == null) return;

    final dataBaru = _gabungkanData(
      {
        'id': '',
        'judul': '',
        'mataKuliah': '',
        'deadline': '',
        'waktuDeadline': '23:59',
        'deskripsi': '',
        'status': 'Belum Dikerjakan',
      },
      hasil,
    );

    if (dataBaru['judul']!.trim().isEmpty ||
        dataBaru['mataKuliah']!.trim().isEmpty ||
        dataBaru['deadline']!.trim().isEmpty) {
      _pesan('Lengkapi judul, mata kuliah, dan deadline.');
      return;
    }

    setState(() {
      _sedangMenyimpan = true;
    });

    try {
      final daftarMataKuliah = await _db.getCourses();
      final namaMataKuliah = dataBaru['mataKuliah']!.trim();

      final mataKuliahAda = daftarMataKuliah.any(
        (item) => '${item['course_name']}'.trim() == namaMataKuliah,
      );

      if (!mataKuliahAda) {
        _pesan(
          'Mata kuliah "$namaMataKuliah" tidak ditemukan. '
          'Periksa daftar mata kuliah di database.',
        );
        return;
      }

      final id = await _db.insertTask(
        courseName: namaMataKuliah,
        title: dataBaru['judul']!.trim(),
        description: dataBaru['deskripsi'] ?? '',
        deadline: dataBaru['deadline']!,
        deadlineTime: dataBaru['waktuDeadline'] ?? '23:59',
        status: dataBaru['status']!,
      );

      dataBaru['id'] = id.toString();

      await _muatTugas();

      if (!mounted) return;

      await _aturPengingat(dataBaru);

      if (!mounted) return;

      _pesan('Tugas berhasil disimpan.');
    } catch (e) {
      debugPrint('Gagal menambahkan tugas: $e');

      if (mounted) {
        _pesan('Gagal menyimpan tugas: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _sedangMenyimpan = false;
        });
      }
    }
  }

  Future<void> _editTugas(int index) async {
    if (index < 0 || index >= tugas.length) return;

    final dataLama = Map<String, String>.from(tugas[index]);

    final hasil = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (_) => TambahTugasScreen(dataEdit: dataLama),
      ),
    );

    if (!mounted || hasil == null) return;

    final dataBaru = _gabungkanData(dataLama, hasil);
    final id = int.tryParse(dataLama['id'] ?? '');

    if (id == null) return;

    try {
      final daftarMataKuliah = await _db.getCourses();
      final namaMataKuliah = dataBaru['mataKuliah']!.trim();

      final mataKuliahAda = daftarMataKuliah.any(
        (item) => '${item['course_name']}'.trim() == namaMataKuliah,
      );

      if (!mataKuliahAda) {
        _pesan('Mata kuliah tidak ditemukan di database.');
        return;
      }

      await _db.updateTask(
        taskId: id,
        courseName: namaMataKuliah,
        title: dataBaru['judul']!.trim(),
        description: dataBaru['deskripsi'] ?? '',
        deadline: dataBaru['deadline']!,
        deadlineTime: dataBaru['waktuDeadline'] ?? '23:59',
        status: dataBaru['status']!,
      );

      await _muatTugas();

      if (!mounted) return;

      await _aturPengingat(dataBaru);

      if (!mounted) return;

      _pesan('Tugas berhasil diperbarui.');
    } catch (e) {
      debugPrint('Gagal memperbarui tugas: $e');

      if (mounted) {
        _pesan('Gagal memperbarui tugas: $e');
      }
    }
  }

  Future<void> _ubahStatus(int index) async {
    if (index < 0 || index >= tugas.length) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
        ),
        title: Text(
          'Ubah Status Tugas',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _statusOption(dialogContext, index, 'Belum Dikerjakan'),
            _statusOption(dialogContext, index, 'Sedang Dikerjakan'),
            _statusOption(dialogContext, index, 'Selesai'),
          ],
        ),
      ),
    );
  }

  Widget _statusOption(
    BuildContext dialogContext,
    int index,
    String statusBaru,
  ) {
    final warna = _warnaStatus(statusBaru);

    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      leading: Icon(
        Icons.circle,
        color: warna,
        size: 12,
      ),
      title: Text(
        statusBaru,
        style: TextStyle(
          fontSize: 13,
          color: textColor,
        ),
      ),
      onTap: () async {
        final item = Map<String, String>.from(tugas[index]);
        final id = int.tryParse(item['id'] ?? '');

        Navigator.pop(dialogContext);

        if (id == null) return;

        try {
          await _db.updateTaskStatus(id, statusBaru);
          await _muatTugas();

          if (!mounted) return;

          await _aturPengingat({
            ...item,
            'status': statusBaru,
          });

          if (!mounted) return;

          _pesan('Status diubah menjadi $statusBaru.');
        } catch (e) {
          debugPrint('Gagal mengubah status tugas: $e');

          if (mounted) {
            _pesan('Gagal mengubah status tugas: $e');
          }
        }
      },
    );
  }

  Future<void> _hapusTugas(int index) async {
    if (index < 0 || index >= tugas.length) return;

    final item = Map<String, String>.from(tugas[index]);

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
        ),
        title: Text(
          'Hapus Tugas?',
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Tugas "${item['judul']}" akan dihapus.',
          style: TextStyle(
            color: muted,
            fontSize: 13,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'Batal',
              style: TextStyle(color: muted),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _red,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    final id = int.tryParse(item['id'] ?? '');
    if (id == null) return;

    try {
      await _db.deleteTask(id);
      await NotificationService.cancelTaskReminders(id);
      await _muatTugas();

      if (!mounted) return;

      _pesan('Tugas berhasil dihapus.');
    } catch (e) {
      debugPrint('Gagal menghapus tugas: $e');

      if (mounted) {
        _pesan('Gagal menghapus tugas: $e');
      }
    }
  }

  void _pesan(String pesan) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isDark
              ? const Color(0xFF352A49)
              : const Color(0xFF423650),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Selesai':
        return _green;
      case 'Sedang Dikerjakan':
        return _orange;
      default:
        return _pink;
    }
  }

  Color _latarStatus(String status) {
    switch (status) {
      case 'Selesai':
        return softMint;
      case 'Sedang Dikerjakan':
        return softPeach;
      default:
        return softPink;
    }
  }

  List<Map<String, String>> get _tugasTerfilter {
    return tugas.where((item) {
      final statusSesuai =
          _filterStatus == 'Semua' || item['status'] == _filterStatus;

      final query = _kataKunci.trim().toLowerCase();
      final judul = (item['judul'] ?? '').toLowerCase();
      final matkul = (item['mataKuliah'] ?? '').toLowerCase();

      final kataSesuai =
          query.isEmpty || judul.contains(query) || matkul.contains(query);

      return statusSesuai && kataSesuai;
    }).toList();
  }

  int get _jumlahSelesai =>
      tugas.where((item) => item['status'] == 'Selesai').length;

  int get _jumlahProses =>
      tugas.where((item) => item['status'] == 'Sedang Dikerjakan').length;

  int get _jumlahBelum =>
      tugas.where((item) => item['status'] != 'Selesai').length;

  Future<void> _bukaDaftarStatus(String status) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DaftarTugasStatusScreen(status: status),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: textColor,
        title: Text(
          'Daftar Tugas',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
            fontSize: 19,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 18),
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: softBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.assignment_outlined,
              color: primary,
              size: 21,
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: line,
          ),
        ),
      ),
      body: _sedangMemuat
          ? Center(
              child: CircularProgressIndicator(color: primary),
            )
          : RefreshIndicator(
              color: primary,
              onRefresh: _muatTugas,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
                children: [
                  _headerTugas(),
                  const SizedBox(height: 22),
                  _ringkasanTugas(),
                  const SizedBox(height: 26),
                  Text(
                    'Tugas Kuliah',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 13),
                  _kolomPencarian(),
                  const SizedBox(height: 13),
                  _filterTugas(),
                  const SizedBox(height: 17),
                  if (_tugasTerfilter.isEmpty)
                    _tampilanKosong()
                  else
                    ..._tugasTerfilter.map((item) {
                      final index = tugas.indexOf(item);

                      return _tugasCard(
                        index: index,
                        judul: item['judul'] ?? '',
                        mataKuliah: item['mataKuliah'] ?? '',
                        deadline: item['deadline'] ?? '',
                        waktuDeadline: item['waktuDeadline'] ?? '',
                        status: item['status'] ?? 'Belum Dikerjakan',
                      );
                    }),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-tugas',
        onPressed: _sedangMenyimpan ? null : _tambahTugas,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: _sedangMenyimpan
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.add_rounded),
        label: Text(
          _sedangMenyimpan ? 'Menyimpan...' : 'Tambah Tugas',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // HEADER DENGAN FOTO
  Widget _headerTugas() {
    return Container(
      height: 190,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF806C9C),
            Color(0xFF423650),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1455390582262-044cdead277a?w=900',
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;

                return Container(
                  color: primary,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(color: primary);
              },
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF423650).withValues(alpha: 0.92),
                    const Color(0xFF423650).withValues(alpha: 0.40),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'STUDYMATE • MY TASKS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'Kelola Tugas Kuliah',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  tugas.isEmpty
                      ? 'Mulai catat tugas dan deadline kuliahmu.'
                      : 'Atur tugasmu dan selesaikan satu per satu.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 13),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    '${tugas.length} tugas tercatat',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ringkasanTugas() {
    return Row(
      children: [
        Expanded(
          child: _kartuRingkasan(
            label: 'Belum selesai',
            jumlah: _jumlahBelum,
            icon: Icons.pending_actions_outlined,
            warna: _orange,
            latar: softPeach,
            onTap: () => _bukaDaftarStatus('Belum Dikerjakan'),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _kartuRingkasan(
            label: 'Dikerjakan',
            jumlah: _jumlahProses,
            icon: Icons.autorenew_rounded,
            warna: primary,
            latar: softBlue,
            onTap: () => _bukaDaftarStatus('Sedang Dikerjakan'),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _kartuRingkasan(
            label: 'Selesai',
            jumlah: _jumlahSelesai,
            icon: Icons.check_circle_outline_rounded,
            warna: _green,
            latar: softMint,
            onTap: () => _bukaDaftarStatus('Selesai'),
          ),
        ),
      ],
    );
  }

  Widget _kartuRingkasan({
    required String label,
    required int jumlah,
    required IconData icon,
    required Color warna,
    required Color latar,
    required VoidCallback onTap,
  }) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 33,
                height: 33,
                decoration: BoxDecoration(
                  color: latar,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  color: warna,
                  size: 19,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '$jumlah',
                style: TextStyle(
                  color: textColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 2,
                style: TextStyle(
                  color: muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kolomPencarian() {
    return TextField(
      style: TextStyle(color: textColor, fontSize: 13),
      onChanged: (value) {
        setState(() {
          _kataKunci = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Cari judul atau mata kuliah...',
        hintStyle: TextStyle(
          color: muted,
          fontSize: 12,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: primary,
          size: 21,
        ),
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(
            color: primary,
            width: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _filterTugas() {
    const pilihan = [
      'Semua',
      'Belum Dikerjakan',
      'Sedang Dikerjakan',
      'Selesai',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: pilihan.map((pilihanStatus) {
          final terpilih = _filterStatus == pilihanStatus;

          return Padding(
            padding: const EdgeInsets.only(right: 7),
            child: ChoiceChip(
              label: Text(pilihanStatus),
              selected: terpilih,
              showCheckmark: false,
              labelStyle: TextStyle(
                color: terpilih ? Colors.white : muted,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              backgroundColor: surface,
              selectedColor: primary,
              side: BorderSide(
                color: terpilih ? primary : line,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              onSelected: (_) {
                setState(() {
                  _filterStatus = pilihanStatus;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _tampilanKosong() {
    final adaFilter =
        _kataKunci.isNotEmpty || _filterStatus != 'Semua';

    return Container(
      margin: const EdgeInsets.only(top: 5),
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 30,
      ),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: line),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              'https://images.unsplash.com/photo-1517842645767-c639042777db?w=400',
              width: 105,
              height: 85,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 105,
                  height: 85,
                  color: softBlue,
                  child: Icon(
                    Icons.assignment_outlined,
                    color: primary,
                    size: 35,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Text(
            adaFilter ? 'Tugas tidak ditemukan' : 'Belum ada tugas',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            adaFilter
                ? 'Coba kata kunci atau status lainnya.'
                : 'Tambahkan tugas kuliahmu agar deadline tidak terlewat.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          if (!adaFilter) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _tambahTugas,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Tambah Tugas'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: BorderSide(color: primary),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // KARTU TUGAS
  Widget _tugasCard({
    required int index,
    required String judul,
    required String mataKuliah,
    required String deadline,
    required String waktuDeadline,
    required String status,
  }) {
    final warna = _warnaStatus(status);
    final latarStatus = _latarStatus(status);

    final deadlineDate = _tanggalDanWaktu(tugas[index]);

    final terlambat = status != 'Selesai' &&
        deadlineDate != null &&
        deadlineDate.isBefore(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: terlambat
              ? (isDark ? const Color(0xFF754747) : const Color(0xFFF0CCCC))
              : line,
        ),
        boxShadow: [
          BoxShadow(
            color: darkBlue.withValues(alpha: isDark ? 0.12 : 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => _detailTugas(index),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.network(
                        'https://images.unsplash.com/photo-1517842645767-c639042777db?w=300',
                        width: 65,
                        height: 65,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 65,
                            height: 65,
                            color: softBlue,
                            child: Icon(
                              Icons.menu_book_rounded,
                              color: primary,
                              size: 27,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            judul,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            mataKuliah,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: muted,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: latarStatus,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: warna,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  status,
                                  style: TextStyle(
                                    color: warna,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: muted,
                      size: 22,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: terlambat ? softRed : background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        terlambat
                            ? Icons.warning_amber_rounded
                            : Icons.calendar_month_rounded,
                        size: 18,
                        color: terlambat ? _red : primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              terlambat
                                  ? 'Deadline terlewat'
                                  : 'Batas Pengumpulan',
                              style: TextStyle(
                                color: terlambat ? _red : muted,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '$deadline'
                              '${waktuDeadline.isNotEmpty ? ' • $waktuDeadline' : ''}',
                              style: TextStyle(
                                color: terlambat ? _red : textColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Detail',
                        style: TextStyle(
                          color: primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // DETAIL TUGAS
  void _detailTugas(int index) {
    if (index < 0 || index >= tugas.length) return;

    final item = Map<String, String>.from(tugas[index]);
    final warna = _warnaStatus(item['status'] ?? '');
    final latarStatus = _latarStatus(item['status'] ?? '');

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
        ),
        title: Row(
          children: [
            Icon(
              Icons.assignment_outlined,
              color: primary,
              size: 22,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Detail Tugas',
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item['judul'] ?? '',
                style: TextStyle(
                  color: textColor,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 13),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: latarStatus,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  item['status'] ?? '',
                  style: TextStyle(
                    color: warna,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _infoRow('Mata Kuliah', item['mataKuliah'] ?? ''),
              _infoRow('Tanggal', item['deadline'] ?? ''),
              _infoRow(
                'Waktu',
                (item['waktuDeadline'] ?? '').isNotEmpty
                    ? item['waktuDeadline']!
                    : 'Belum ditentukan',
              ),
              _infoRow(
                'Deskripsi',
                (item['deskripsi'] ?? '').isNotEmpty
                    ? item['deskripsi']!
                    : 'Tidak ada deskripsi',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Tutup',
              style: TextStyle(color: muted),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _editTugas(index);
            },
            child: const Text('Edit'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _ubahStatus(index);
            },
            child: const Text('Status'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              _hapusTugas(index);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              title,
              style: TextStyle(
                color: muted,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            ': ',
            style: TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
