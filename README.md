# Mobile_TugasPert10: Inventaris Laboratorium (CRUD Persisten dan Integritas Data)

Proyek tugas Pertemuan 10 mata kuliah **Pemrograman Mobile** yang membangun aplikasi **Inventaris Laboratorium** dengan Flutter secara bertahap dari Tahap 0 hingga Tahap 6. Aplikasi ini mengelola daftar barang laboratorium (kode, nama, dan jumlah stok), menerapkan aturan integritas data pada form dan kunci primer, serta menyimpan data secara persisten menggunakan `SharedPreferencesAsync` dan serialisasi JSON (`dart:convert`).

---

## 1. Informasi Proyek

| Atribut | Keterangan |
|---|---|
| Mata Kuliah | Pemrograman Mobile (Pertemuan 10: CRUD Persisten dan Integritas Data) |
| Nama Mahasiswa | Tegar Rifa'i |
| NIM | 240111014 |
| Program Studi | S1 Informatika |
| Framework & Bahasa | Flutter 3.47.5, Dart 3.13.4 |
| Dependensi Utama | `shared_preferences: ^2.5.6` (`SharedPreferencesAsync`) |
| Platform Target | Web (Chrome), Android, iOS, Windows, Linux, macOS |
| Referensi Tambahan | `referensi/SQLite_Referensi_Native.dart` (opsional khusus native via `sqflite` + `path`) |

---

## 2. Struktur Direktori

```text
Mobile_TugasPert10/
├── .gitignore
├── analysis_options.yaml                 # Konfigurasi analyzer (mengecualikan referensi/)
├── pubspec.yaml                          # Dependensi proyek (flutter, shared_preferences)
├── README.md                             # Dokumentasi lengkap proyek dan screenshot
├── lib/
│   └── main.dart                         # Kode utama Tahap 6: Model Barang, InventarisPage, FormBarangPage
├── referensi/
│   └── SQLite_Referensi_Native.dart      # Referensi opsional tabel SQLite untuk Android/iOS/macOS
├── test/
│   └── widget_test.dart                  # 7 skenario pengujian otomatis CRUD, validasi, dan persistensi
└── screenshots/                          # 12 tangkapan layar aplikasi Flutter (viewport 390x844)
    ├── 01_tahap0_kerangka.png
    ├── 02_tahap1_inisialisasi.png
    ├── 03_daftar_awal.png
    ├── 04_validasi_form_kosong.png
    ├── 05_validasi_kode_duplikat.png
    ├── 06_form_tambah_terisi.png
    ├── 07_daftar_setelah_tambah.png
    ├── 08_form_ubah_barang.png
    ├── 09_daftar_setelah_ubah.png
    ├── 10_dialog_konfirmasi_hapus.png
    ├── 11_daftar_setelah_hapus.png
    └── 12_persistensi_setelah_reload.png
```

---

## 3. Model Data dan Kontrak Penyimpanan

Aplikasi memodelkan entitas inventaris lewat kelas immutable `Barang` di [lib/main.dart](lib/main.dart):

| Properti | Tipe | Aturan & Fungsi |
|---|---|---|
| `kode` | `String` | Identitas unik barang (kunci primer). Tidak boleh kosong, tidak boleh duplikat (pengecekan *case-insensitive*), dan bersifat `readOnly` saat mode ubah. |
| `nama` | `String` | Nama barang laboratorium. Wajib diisi dan dibersihkan spasi tepinya dengan `.trim()`. |
| `stok` | `int` | Jumlah stok tersedia. Harus berupa bilangan bulat (`int.tryParse`) dan bernilai `>= 0`. |

Metode pendukung pada kelas `Barang`:
- `copyWith({String? nama, int? stok})`: membuat salinan objek baru dengan perubahan parsial tanpa memodifikasi `kode`.
- `toJson()`: mengonversi objek `Barang` menjadi `Map<String, dynamic>` (`{'kode': kode, 'nama': nama, 'stok': stok}`).
- `Barang.fromJson(Map<String, dynamic> j)`: membangun ulang objek `Barang` dari map JSON hasil `jsonDecode`, mengonversi `stok` lewat `(j['stok'] as num).toInt()` agar aman terhadap tipe numerik JSON.

Data disimpan pada `SharedPreferencesAsync` dengan kunci statis `_key = 'inventaris_v1'` dalam format array JSON string.

---

## 4. Rincian Implementasi Bertahap (Commit History)

Setiap tahap praktikum dikerjakan dan di-commit secara berurutan pada repositori ini:

1. **Inisialisasi Proyek** (`chore: inisialisasi proyek flutter mobile_tugas_pert10`)
   Membuat kerangka proyek Flutter standar beserta konfigurasi `.gitignore` untuk mengecualikan file build, cache, credential, dan dokumen internal.
2. **Tahap 0: Kerangka Aplikasi dan Model Barang** (`feat: tahap 0 kerangka aplikasi inventaris laboratorium dan model barang`)
   Menyiapkan `main()` dengan `MaterialApp(debugShowCheckedModeBanner: false, home: InventarisPage())`, kelas `Barang`, daftar awal `_barang`, dan `Scaffold` yang menampilkan teks `"Tahap 0: kerangka aplikasi siap"`.
3. **Tahap 1: Inisialisasi Data Awal** (`feat: tahap 1 inisialisasi data awal barang dan tampilan jumlah item`)
   Menghubungkan tampilan `body` ke panjang daftar `_barang` awal (`BRG001` Mouse stok 5, `BRG002` Keyboard stok 3) dengan teks `"Data awal: ${_barang.length} barang"`.
4. **Tahap 2: Menampilkan Daftar Data (READ)** (`feat: tahap 2 tampilkan daftar barang dengan ListView.builder dan Card`)
   Mengganti tampilan teks tengah dengan `ListView.builder` yang merender tiap item `Barang` di dalam widget `Card` dan `ListTile` (`title: b.nama`, `subtitle: '${b.kode} • Stok: ${b.stok}'`).
5. **Tahap 3: Menambah Data dan Validasi Kode Unik (CREATE)** (`feat: tahap 3 tambah data barang via FormBarangPage dan validasi kode unik`)
   Menambahkan `FloatingActionButton` bertanda tambah, halaman `FormBarangPage` dengan `GlobalKey<FormState>` dan `TextEditingController` yang dibersihkan di `dispose()`, validasi field wajib serta stok bilangan bulat non-negatif, serta pengecekan kode duplikat lewat `_barang.any((item) => item.kode.toLowerCase() == baru.kode.toLowerCase())` dengan umpan balik `SnackBar`.
6. **Tahap 4: Mengubah Data dan Proteksi Kunci Primer (UPDATE)** (`feat: tahap 4 ubah data barang berdasarkan kode dengan mode readOnly`)
   Menambahkan tombol edit di `trailing` setiap `ListTile`, fungsi `_ubah(Barang asal)` yang membuka `FormBarangPage(barang: asal)` dengan field `Kode barang` terkunci (`readOnly: widget.barang != null`), lalu memperbarui elemen yang cocok via `indexWhere((item) => item.kode == asal.kode)`.
7. **Tahap 5: Menghapus Data dengan Konfirmasi Modal (DELETE)** (`feat: tahap 5 hapus data barang dengan dialog konfirmasi AlertDialog`)
   Menambahkan tombol hapus dan fungsi `_hapus(Barang barang)` yang memunculkan `AlertDialog` konfirmasi sebelum menghapus item menggunakan `removeWhere((item) => item.kode == barang.kode)`.
8. **Tahap 6: Persistensi JSON dengan `SharedPreferencesAsync` dan State Loading** (`feat: tahap 6 persistensi data JSON dengan SharedPreferencesAsync dan state loading`)
   Menambahkan paket `shared_preferences`, state `_loading` dengan `CircularProgressIndicator`, pemuatan awal asinkron `_muat()` di `initState()`, penyimpanan otomatis `_simpan()` di setiap operasi tambah/ubah/hapus, pengecekan `mounted` setelah setiap `await`, serta blok `try/catch/finally` untuk menangani kesalahan baca/tulis penyimpanan.
9. **Referensi Opsional SQLite Native** (`docs: tambah referensi opsional SQLite_Referensi_Native.dart dan kecualikan dari analyzer`)
   Menyimpan berkas [referensi/SQLite_Referensi_Native.dart](referensi/SQLite_Referensi_Native.dart) sebagai pembanding implementasi penyimpanan relasional lokal menggunakan `sqflite` untuk perangkat Android/iOS/macOS dengan constraint SQL `PRIMARY KEY` dan `CHECK (stok >= 0)`.
10. **Pengujian Otomatis** (`test: tambah widget test CRUD, validasi integritas, dan persistensi JSON`)
    Menambahkan 7 kasus uji di [test/widget_test.dart](test/widget_test.dart) menggunakan `InMemorySharedPreferencesAsync` untuk memverifikasi seluruh alur tanpa bergantung pada penyimpanan fisik browser/perangkat.

---

## 5. Aturan Integritas Data dan Penanganan Error

1. **Integritas Entitas (Kunci Primer `kode`)**:
   - Pada mode tambah, aplikasi menolak kode kosong dan menolak kode yang sudah terdaftar (tanpa membedakan huruf besar/kecil).
   - Pada mode ubah, input `kode` dikunci (`readOnly`) agar identitas barang tidak berubah saat nama atau stok diperbarui.
2. **Integritas Domain (`stok` dan `nama`)**:
   - `nama` tidak boleh kosong atau hanya berisi spasi.
   - `stok` wajib lolos `int.tryParse` dan bernilai minimal `0`.
3. **Integritas Siklus Hidup & Penyimpanan**:
   - Seluruh operasi asinkron (`Navigator.push`, `showDialog`, `_prefs.getString`, `_prefs.setString`) memeriksa `mounted` sebelum memanggil `setState()` atau menampilkan `ScaffoldMessenger`.
   - Jika data JSON di penyimpanan rusak, `_muat()` menangkap pengecualian di blok `catch`, menampilkan `SnackBar` berisi pesan error, dan mempertahankan data awal agar aplikasi tetap bisa dipakai.
   - `finally` memastikan `_loading` selalu kembali ke `false` sehingga indikator muat tidak macet.

---

## 6. Perbandingan `SharedPreferencesAsync` vs `SQLite` (Referensi)

| Aspek | `SharedPreferencesAsync` (`lib/main.dart`) | `sqflite` (`referensi/SQLite_Referensi_Native.dart`) |
|---|---|---|
| Format penyimpanan | Pasangan key-value (`String` JSON di `inventaris_v1`) | Tabel relasional `barang` (`kode`, `nama`, `stok`) |
| Dukungan Flutter Web (Chrome) | Didukung penuh (`shared_preferences_web` / `localStorage`) | Tidak didukung langsung pada `flutter run -d chrome` |
| Validasi integritas | Dilakukan di sisi kode Dart (`Form` validator & `any`) | Ditegakkan di level skema SQL (`PRIMARY KEY`, `NOT NULL`, `CHECK (stok >= 0)`) |
| Cocok untuk | Data konfigurasi atau daftar berukuran kecil-menengah | Data relasional besar, query terindeks, dan agregasi SQL |

---

## 7. Tangkapan Layar Aplikasi Flutter (Viewport Mobile `390x844`)

### Tahap Awal dan Tampilan Daftar

| Tahap 0: Kerangka Aplikasi | Tahap 1: Inisialisasi Data | Tahap 2-6: Daftar Barang Awal |
| :---: | :---: | :---: |
| ![Tahap 0 Kerangka](screenshots/01_tahap0_kerangka.png) | ![Tahap 1 Inisialisasi](screenshots/02_tahap1_inisialisasi.png) | ![Daftar Barang Awal](screenshots/03_daftar_awal.png) |

### Tahap 3: Tambah Data dan Validasi Integritas

| Validasi Form Kosong | Penolakan Kode Duplikat | Form Tambah Data Valid | Daftar Setelah Tambah |
| :---: | :---: | :---: | :---: |
| ![Validasi Form Kosong](screenshots/04_validasi_form_kosong.png) | ![Validasi Kode Duplikat](screenshots/05_validasi_kode_duplikat.png) | ![Form Tambah Terisi](screenshots/06_form_tambah_terisi.png) | ![Daftar Setelah Tambah](screenshots/07_daftar_setelah_tambah.png) |

### Tahap 4 & Tahap 5: Ubah dan Hapus Data

| Form Ubah (`Kode` Read-Only) | Daftar Setelah Ubah | Dialog Konfirmasi Hapus | Daftar Setelah Hapus |
| :---: | :---: | :---: | :---: |
| ![Form Ubah Barang](screenshots/08_form_ubah_barang.png) | ![Daftar Setelah Ubah](screenshots/09_daftar_setelah_ubah.png) | ![Dialog Konfirmasi Hapus](screenshots/10_dialog_konfirmasi_hapus.png) | ![Daftar Setelah Hapus](screenshots/11_daftar_setelah_hapus.png) |

### Tahap 6: Verifikasi Persistensi Data Setelah Reload Browser

| Kondisi Setelah Reload (`SharedPreferencesAsync`) |
| :---: |
| ![Persistensi Setelah Reload](screenshots/12_persistensi_setelah_reload.png) |

Setelah halaman web dimuat ulang penuh, dua barang hasil modifikasi terakhir (`Mouse Wireless` dengan stok `12` dan `Monitor LED` dengan stok `4`) tetap tampil dari `localStorage` kunci `inventaris_v1`.

---

## 8. Menjalankan dan Menguji Proyek

### Prasyarat
- Flutter SDK (diverifikasi dengan versi `3.47.5` / Dart `3.13.4`).
- Google Chrome (untuk target Web) atau emulator Android/iOS.

### Langkah Menjalankan

1. **Unduh dependensi**
   ```bash
   flutter pub get
   ```

2. **Jalankan aplikasi di Chrome**
   ```bash
   flutter run -d chrome
   ```

3. **Jalankan analisis statis**
   ```bash
   flutter analyze --no-fatal-infos
   ```

4. **Jalankan seluruh pengujian otomatis**
   ```bash
   flutter test
   ```
   Cakupan 7 pengujian pada `test/widget_test.dart`:
   1. Memuat 2 data awal default saat penyimpanan masih kosong.
   2. Validasi input wajib, penolakan stok negatif, dan penolakan kode duplikat (*case-insensitive*).
   3. Penambahan barang baru (`BRG003`) dan verifikasi data tetap tersimpan saat widget dimuat ulang.
   4. Perubahan nama dan stok barang dengan memastikan field `Kode barang` tetap `readOnly`.
   5. Pembatalan hapus (`Batal`) dan eksekusi hapus (`Hapus`) melalui `AlertDialog`.
   6. Penanganan string JSON rusak di penyimpanan tanpa membuat aplikasi crash.
   7. Serialisasi `Barang.toJson()`, `Barang.fromJson()`, dan `Barang.copyWith()`.
