
AI_DECLARATION.md

## Deklarasi Penggunaan Kecerdasan Buatan (AI)

Dokumen ini menjelaskan secara transparan penggunaan alat bantu Artificial Intelligence (AI) selama proses pengembangan proyek akhir Mata Kuliah Mobile Programming.

| Keterangan | Isi |
|---|---|
| Nama Proyek | StudyMate: Aplikasi Manajemen Jadwal, Tugas, dan Aktivitas Belajar Mahasiswa Berbasis Mobile Menggunakan Flutter |
| Jenis Proyek | Aplikasi Android |
| Framework | Flutter (Dart) |
| Database | SQLite (sqflite) dan SharedPreferences |
| Penyusun | Tika Afrilia (NPM 2413025078), proyek individu |
| Dosen Pengampu | Ghea Chandra Surawan, M.Pd. dan Dr. Afif Rahman Riyanda, S.Pd., M.Pd.T |

AI digunakan sebagai alat bantu belajar, pengembangan perangkat lunak, pemecahan masalah, dan penyusunan dokumentasi. AI tidak menggantikan peran penyusun dalam mengambil keputusan dan memahami proses pengembangan aplikasi.

Seluruh hasil bantuan AI ditinjau, disesuaikan, dan diuji oleh penyusun. Tanggung jawab terhadap kode program, fungsi aplikasi, dan dokumen yang dikumpulkan sepenuhnya berada pada penyusun.

---

## 1. Daftar Alat AI yang Digunakan

| No. | Alat AI | Peran dan Penggunaan |
|---|---|---|
| 1 | ChatGPT (OpenAI) | Membantu memahami konsep Flutter dan Dart, memberikan saran struktur kode, membantu penulisan dan perbaikan kode, menjelaskan pesan kesalahan, serta memberikan arahan pemecahan masalah. |
| 2 | Claude (Anthropic) | Membantu menyusun, merapikan, dan memperbaiki bahasa serta struktur dokumen proposal dan laporan proyek. Tidak digunakan untuk menulis kode aplikasi. |

---

## 2. Pembagian Peran: Modul yang Dibantu AI dan Dikerjakan Manual

| Modul atau Kegiatan | Peran AI dan Penyusun | Keterangan |
|---|---|---|
| Perancangan sistem, kebutuhan aplikasi, diagram UML, ERD, wireframe, dan mockup | Manual | Perancangan dilakukan berdasarkan kebutuhan dan tujuan pengembangan StudyMate. |
| Antarmuka Beranda, Mata Kuliah, Jadwal, Tugas, dan Profil | Dibantu AI dan manual | AI memberikan saran struktur widget dan tampilan. Penyusun menentukan desain akhir, warna, teks, navigasi, serta menyesuaikan implementasi. |
| Pengelolaan database SQLite | Dibantu AI dan manual | AI membantu memberikan contoh struktur database serta fungsi CRUD. Penyusun menyesuaikan kode dengan struktur data aplikasi. |
| Pengelolaan data mata kuliah dan tugas | Dibantu AI dan manual | AI membantu memberikan arahan implementasi penambahan, pengubahan, penghapusan, dan penampilan data. Penyusun melakukan penyesuaian dan pengujian. |
| Pencarian dan filter tugas | Dibantu AI dan manual | AI membantu memberikan saran logika pencarian berdasarkan judul, mata kuliah, dan status pengerjaan. |
| Notifikasi dan pengingat deadline | Dibantu AI dan manual | AI membantu penyusunan layanan notifikasi. Penyusun menyesuaikan izin, zona waktu, penjadwalan, serta pembatalan pengingat sesuai kebutuhan aplikasi. |
| Data diri dan pemilihan foto profil | Dibantu AI dan manual | AI memberikan arahan implementasi. Penyusun menyesuaikan tampilan dan penyimpanan data profil menggunakan SharedPreferences. |
| Pengujian dan perbaikan kesalahan | Manual dengan bantuan arahan AI | Penyusun menjalankan aplikasi pada perangkat, mengamati kesalahan, melakukan perbaikan, dan memeriksa hasilnya. |
| Penyusunan dokumen laporan | Dibantu AI (Claude) | AI membantu perapian bahasa dan struktur dokumen. Penyusun memeriksa dan bertanggung jawab atas isi laporan. |

---

## 3. Studi Kasus Penggunaan Prompting

### Studi Kasus 1: Pengembangan Database Helper SQLite

**Tujuan:**

Membantu memahami dan mengimplementasikan pengelolaan database lokal pada aplikasi StudyMate menggunakan Flutter dan paket sqflite.

**Contoh Prompt:**

> Bantu saya membuat database helper untuk aplikasi Flutter menggunakan sqflite. Aplikasi memiliki data mata kuliah dan tugas. Sertakan contoh fungsi untuk menambahkan, mengambil, mengubah, dan menghapus data. Jelaskan juga bagaimana fungsi tersebut digunakan dari halaman aplikasi.

**Hasil Awal dari AI:**

AI memberikan contoh struktur database dan fungsi CRUD (Create, Read, Update, Delete). Contoh tersebut membantu memahami proses penyimpanan dan pengelolaan data menggunakan SQLite.

**Penyesuaian Manual oleh Penyusun:**

Penyusun menyesuaikan struktur tabel, nama field, fungsi database, serta pemanggilan fungsi pada halaman aplikasi agar sesuai dengan kebutuhan StudyMate. Selanjutnya dilakukan pengujian terhadap proses penambahan, penampilan, pengubahan, dan penghapusan data.

### Studi Kasus 2: Pengingat Deadline dengan Local Notification

**Tujuan:**

Membantu mengimplementasikan fitur pengingat deadline tugas menggunakan paket flutter_local_notifications.

**Contoh Prompt:**

> Bantu saya membuat notification_service.dart menggunakan flutter_local_notifications pada aplikasi Flutter. Saya ingin aplikasi dapat menjadwalkan pengingat sebelum deadline tugas dan membatalkan pengingat ketika tugas dihapus atau sudah selesai. Jelaskan juga konfigurasi izin notifikasi dan zona waktu yang diperlukan pada Android.

**Hasil Awal dari AI:**

AI memberikan contoh implementasi layanan notifikasi dan penjadwalan pengingat. Pada proses penerapan, diperlukan penyesuaian terhadap izin notifikasi Android dan pengaturan zona waktu agar penjadwalan dapat berjalan sesuai kebutuhan.

**Penyesuaian Manual oleh Penyusun:**

Penyusun menyesuaikan konfigurasi notifikasi, menginisialisasi zona waktu, serta menghubungkan layanan notifikasi dengan fitur tugas dan pengaturan aplikasi. Pengingat disesuaikan agar dapat dibatalkan ketika tugas dihapus atau statusnya berubah menjadi Selesai.

---

## 4. Pernyataan Tanggung Jawab

Saya menyatakan bahwa penggunaan alat bantu kecerdasan buatan dalam pengembangan aplikasi StudyMate telah dijelaskan secara transparan dalam dokumen ini.

AI digunakan sebagai alat bantu dalam proses pembelajaran, pengembangan kode, pemecahan masalah, dan penyusunan dokumentasi, bukan sebagai pengganti tanggung jawab penyusun.

Saya bertanggung jawab untuk memahami, memeriksa, menyesuaikan, serta menguji hasil pekerjaan yang digunakan dalam proyek ini.

Saya juga menyatakan bahwa isi deklarasi ini disusun berdasarkan penggunaan alat AI selama proses pengerjaan proyek.

**Penyusun,**

Tika Afrilia  
NPM 2413025078
