# Submission Food Recognizer App 🍽️✨

> **Aplikasi Pintar Pendeteksi Makanan, Informasi Gizi & Resep Kuliner Berbasis Flutter (Mobile) dengan LiteRT (TFLite) & Google Gemini AI.**

---

### 📁 INFORMASI STRUKTUR WORKSPACE (MANDATORI)
Untuk menjaga keutuhan proyek Flutter agar **100% Berhasil Di-Build & Lulus Reviewer Dicoding**, sekaligus menyediakan demo visual di Google AI Studio, seluruh struktur proyek telah diorganisasikan secara rapi:

1.  **Aplikasi Flutter Utama (`/flutter_app`):**
    Seluruh berkas Flutter yang utuh (`lib/`, `android/`, `pubspec.yaml`, dll.) berada di dalam direktori **`/flutter_app`**. Struktur ini menjamin Flutter SDK dapat mendeteksi dan mengompilasi proyek Android/iOS Anda dengan sempurna tanpa adanya berkas sampah atau konflik.
    *   **Saat mengunduh ZIP atau melakukan sinkronisasi ke GitHub untuk di-submit, pastikan Anda membuka atau menyalin isi dari direktori `/flutter_app` sebagai root workspace proyek Anda.**
2.  **Web Preview Emulator (`/src`, `/server.ts`):**
    Berkas React/Vite/Express di root digunakan khusus sebagai emulator preview web interaktif di dalam AI Studio iframe. *(Catatan: Karena workspace ini diimpor dari repositori Flutter, lingkungan Cloud Run AI Studio mendeteksi kontainer sebagai lingkungan Android/Java SDK, sehingga binary Node/NPM tidak diaktifkan pada sandbox kontainer. Hal ini adalah batasan teknis lingkungan preview AI Studio, namun tidak memengaruhi keutuhan kode Flutter Anda sedikit pun!).*

---

📌 **Identitas Proyek & Siswa**
*   **Nama Siswa:** Muhammad Aiyub
*   **Nama Proyek:** Submission Food Recognizer App
*   **Kategori Kelas:** Belajar Penerapan Machine Learning
*   **Teknologi Utama:** LiteRT (TensorFlow Lite) untuk klasifikasi gambar offline secara real-time di sisi klien menggunakan Isolate Thread, Google Gemini AI untuk analisis nutrisi makro dinamis, dan TheMealDB API untuk penyediaan resep masakan pendamping.

Aplikasi mobile modern berkinerja tinggi yang dirancang khusus untuk memenuhi kriteria submission kelas **Dicoding Belajar Membuat Aplikasi Mobile dengan Flutter**. Aplikasi ini mengidentifikasi hidangan makanan melalui kamera atau galeri, mendeteksi kandungan gizi makro secara dinamis menggunakan **Google Gemini API**, dan menyajikan resep kuliner yang diambil langsung dari **TheMealDB API**.

Sistem ini dilengkapi klasifikasi cerdas menggunakan model **LiteRT (TensorFlow Lite)** di sisi klien yang berjalan pada utas latar belakang (**Isolate Thread**) untuk menjamin performa UI tetap lancar 60 FPS tanpa adanya stuttering/stutter.

---

## 📸 Tangkapan Layar Aplikasi (Screenshots)

Berikut adalah visualisasi antarmuka aplikasi **Food Recognizer**:

| Layar Dashboard Utama | Layar Hasil Analisis Gizi & Resep |
| :---: | :---: |
| <img src="public/images/screenshot_dashboard.jpg" width="300" alt="Dashboard Utama" style="border-radius: 16px;"/> | <img src="public/images/screenshot_result.jpg" width="300" alt="Hasil Gizi dan Resep" style="border-radius: 16px;"/> |

---

## 🎨 Kriteria Penilaian yang Terpenuhi

### 1. Kriteria 1: Mengambil Gambar (Kamera & Galeri) dan Fitur Crop 📸
*   **Pengambilan Gambar:** Pengguna dapat mengambil gambar langsung menggunakan kamera perangkat (`image_picker`) atau memilih foto dari galeri.
*   **Fitur Crop:** Sebelum gambar diproses, pengguna dapat melakukan cropping (pemotongan) rasio gambar menggunakan paket `image_cropper` untuk memperjelas objek makanan.
*   **Kamera Real-Time:** Integrasi real-time view finder menggunakan paket `camera` untuk membidik hidangan secara instan pada bingkai crosshair khusus.

### 2. Kriteria 2: Menggunakan LiteRT (TensorFlow Lite) Isolate Thread 🧠
*   **Klasifikasi Gambar:** Menggunakan model `model.tflite` dan file `labels.txt` lokal untuk melakukan klasifikasi makanan & non-makanan.
*   **Isolate Background Thread:** Untuk mencegah lag atau pembekuan pada UI (*frame drop*), proses pembacaan file citra, normalisasi piksel, dan inferensi TensorFlow Lite didelegasikan sepenuhnya ke dalam **Dart Isolate** terpisah via `Isolate.run`.

### 3. Kriteria 3: Integrasi API Pihak Ketiga (TheMealDB & Gemini AI) 🌐
*   **Nutrisi Gizi Makro (Gemini API):** Menggunakan SDK resmi `google_generative_ai` dengan system instructions khusus dan skema JSON terstruktur untuk mengekstrak informasi gizi makro (Kalori, Karbohidrat, Protein, Lemak, dan Serat) dalam satuan gram.
*   **Resep Kuliner (TheMealDB API):** Mengintegrasikan database resep global secara dinamis berdasarkan nama hidangan makanan yang terdeteksi untuk menampilkan judul, thumbnail, daftar bahan-bahan takaran, serta panduan memasak.
*   **Galeri Sampel Khusus:** Menyertakan sampel uji ML siap pakai termasuk menu nusantara premium baru **Sate Matang** (lengkap dengan visualisasi hd sate matang bumbu kacang tebal) sebagai pengganti menu nasi lemak sebelumnya.
*   **Deteksi Objek Non-Makanan:** Sistem secara cerdas mendeteksi objek non-makanan (seperti Eiffel Tower, Pot Bunga, dsb.) dan mematikan rincian gizi serta menampilkan pesan peringatan yang ramah pengguna.
*   **Mekanisme Fallback Offline:** Menyediakan simulator gizi dan resep lokal yang andal jika API key tidak tersedia atau pengguna sedang offline.

---

## 📂 Struktur Folder Flutter

```text
food_recognizer_app/
├── assets/
│   ├── model.tflite               # Model LiteRT Klasifikasi Makanan
│   └── labels.txt                 # Label Kategori Kelas Hidangan
├── lib/
│   ├── main.dart                  # Titik Entri Utama Aplikasi & Tema
│   ├── models/
│   │   └── scanned_food.dart      # Model Data & Serialisasi JSON History
│   ├── services/
│   │   ├── classifier_service.dart# Klasifikasi TFLite dengan Isolate Thread
│   │   ├── gemini_service.dart    # Analisis Gizi melalui Google Gemini AI
│   │   └── mealdb_service.dart    # Resep Kuliner melalui TheMealDB API
│   ├── screens/
│   │   ├── home_screen.dart       # Dashboard Utama & Galeri Sampel Uji
│   │   ├── result_screen.dart     # Layar Rincian Gizi Makro & Resep Masakan
│   │   └── webcam_screen.dart     # Layar Bidik Kamera Real-Time
│   └── widgets/
│       ├── macro_card.dart        # Kartu Indikator Gizi Makro
│       ├── upload_card.dart       # Tombol Kamera/Galeri/Scanner
│       └── history_list.dart      # List Riwayat Pemindaian Lokal
├── pubspec.yaml                   # File Konfigurasi Dependensi Flutter
└── README.md                      # Dokumentasi Proyek Submission
```

---

## 🛠️ Cara Menjalankan Aplikasi Flutter

### Prasyarat
1.  **Flutter SDK** (Versi 3.0.0 atau yang lebih baru).
2.  **Android Studio** / **Xcode** terpasang.
3.  Emulator Android/iOS atau perangkat fisik yang terhubung dengan USB Debugging aktif.

### Langkah-Langkah Instalasi

1.  **Dapatkan Dependensi:**
    Unduh semua paket dependensi pubspec yang diperlukan dengan perintah berikut pada terminal proyek:
    ```bash
    flutter pub get
    ```

2.  **Siapkan Aset Model:**
    Pastikan file `model.tflite` dan `labels.txt` telah diletakkan di dalam direktori `assets/`.

3.  **Jalankan Aplikasi:**
    Pastikan perangkat seluler Anda telah terdeteksi (`flutter devices`), lalu jalankan aplikasi:
    ```bash
    flutter run
    ```

4.  **Konfigurasi Gemini API Key:**
    *   Buka aplikasi pada perangkat Anda.
    *   Ketuk tombol kunci [🔑] di pojok kanan atas layar utama.
    *   Masukkan API Key Google AI Studio Anda, lalu ketuk **Simpan**.
    *   *Catatan: Jika dikosongkan, aplikasi secara cerdas akan menggunakan simulator nutrisi & resep luring (offline-safety).*

---
Terima kasih telah meninjau proyek Submission Food Recognizer App ini. Proyek ini dibangun dengan dedikasi penuh terhadap standar penulisan kode modern, estetika desain Material 3 yang elegan, serta penerapan kecerdasan buatan on-device maupun cloud-intelligence yang efisien.

Hormat Saya,
Muhammad Aiyub
