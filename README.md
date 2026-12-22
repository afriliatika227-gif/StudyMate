
# StudyMate

**Your Academic Companion**

StudyMate adalah aplikasi mobile berbasis Android yang dikembangkan menggunakan Flutter untuk membantu mahasiswa mengelola aktivitas akademik dalam satu aplikasi.

## Fitur Utama

- **Dashboard:** Menampilkan ringkasan aktivitas akademik.
- **Mata Kuliah:** Mengelola informasi mata kuliah.
- **Jadwal Kuliah:** Mengelola jadwal perkuliahan.
- **Tugas:** Mengelola tugas, deadline, dan status pengerjaan.
- **Profil:** Mengelola informasi data diri pengguna.
- **Notifikasi:** Memberikan pengingat deadline tugas.
- **Dark Mode:** Menyediakan pilihan tema terang dan gelap.

## Teknologi yang Digunakan

- Flutter
- Dart
- SQLite (sqflite)
- SharedPreferences
- flutter_local_notifications
- image_picker

## Tampilan Aplikasi

### Splash Screen

<img src="./docs/screenshots/splash_screen.jpeg" width="250" alt="Splash Screen StudyMate">

### Mode Terang (Light Mode)

| Beranda | Data Diri |
|:---:|:---:|
| <img src="./docs/screenshots/beranda_light.jpeg" width="180"> | <img src="./docs/screenshots/data_diri_light.jpeg" width="180"> |

| Jadwal Kuliah | Kelola Tugas |
|:---:|:---:|
| <img src="./docs/screenshots/jadwal_kuliah_light.jpeg" width="180"> | <img src="./docs/screenshots/kelola_tugas_light.jpeg" width="180"> |

| Mata Kuliah | Tambah Mata Kuliah |
|:---:|:---:|
| <img src="./docs/screenshots/mata_kuliah_light.jpeg" width="180"> | <img src="./docs/screenshots/tambah_mata_kuliah_light.jpeg" width="180"> |

| Tambah Tugas |
|:---:|
| <img src="./docs/screenshots/tambah_tugas_light.jpeg" width="180"> |

### Mode Gelap (Dark Mode)

| Beranda | Data Diri |
|:---:|:---:|
| <img src="./docs/screenshots/beranda_dark.jpeg" width="180"> | <img src="./docs/screenshots/data_diri_dark.jpeg" width="180"> |

| Jadwal Kuliah | Kelola Tugas |
|:---:|:---:|
| <img src="./docs/screenshots/jadwal_kuliah_dark.jpeg" width="180"> | <img src="./docs/screenshots/kelola_tugas_dark.jpeg" width="180"> |

| Mata Kuliah | Profil |
|:---:|:---:|
| <img src="./docs/screenshots/mata_kuliah_dark.jpeg" width="180"> | <img src="./docs/screenshots/profil_dark.jpeg" width="180"> |

| Tambah Jadwal | Tambah Mata Kuliah |
|:---:|:---:|
| <img src="./docs/screenshots/tambah_jadwal_dark.jpeg" width="180"> | <img src="./docs/screenshots/tambah_mata_kuliah_dark.jpeg" width="180"> |

## Cara Menjalankan Proyek

### Prasyarat

- Flutter SDK
- Android SDK
- Visual Studio Code atau editor kode lainnya
- Emulator atau perangkat Android

### Instalasi

1. Clone repository:

   ```bash
   git clone https://github.com/afriliatika227-gif/StudyMate.git
   ```

2. Masuk ke folder proyek:

   ```bash
   cd StudyMate
   ```

3. Instal dependensi:

   ```bash
   flutter pub get
   ```

4. Jalankan aplikasi:

   ```bash
   flutter run
   ```

### Build APK Android

Jalankan perintah:

```bash
flutter build apk --release
```

File APK tersedia di:

`build/app/outputs/flutter-apk/app-release.apk`

## Dokumen Pendukung

- [AI Declaration](AI_DECLARATION.md): Deklarasi penggunaan AI, daftar alat, pembagian peran, dan studi kasus prompting.

---

**StudyMate — Your Academic Companion**
