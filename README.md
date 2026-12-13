# PatunganYuk - Aplikasi Pembagi Tagihan (Split Bill)

**PatunganYuk** adalah aplikasi mobile berbasis Flutter yang dirancang untuk mempermudah pengguna dalam mencatat daftar peserta, mengelola pesanan makanan/minuman, serta menghitung total tagihan secara otomatis saat makan bersama. Proyek ini dibangun dengan menerapkan pola arsitektur **MVVM (Model-View-ViewModel)**.

---

## 1. Gambaran Umum Pola MVVM dan Komponennya

Pola arsitektur **MVVM (Model-View-ViewModel)** digunakan untuk memisahkan logika bisnis dan pengelolaan data dari kode antarmuka pengguna (UI), sehingga kode lebih modular, mudah dibaca, dan mudah dikembangkan.

Struktur proyek di dalam folder `lib/` dibagi menjadi komponen-komponen berikut:

* **Model (`lib/models/bill_models.dart`)**
  Merepresentasikan struktur data utama aplikasi, yaitu `BillHistory` (riwayat tagihan), `Participant` (peserta patungan), dan `FoodItem` (item pesanan), serta dilengkapi dengan kelas bantu `CurrencyHelper` untuk memformat angka ke dalam mata uang Rupiah.
* **ViewModel (`lib/viewmodels/`)**
  Bertindak sebagai penghubung antara Model dan View serta menangani seluruh logika bisnis menggunakan `ChangeNotifier`:
  * `home_viewmodel.dart`: Mengelola daftar riwayat tagihan pada halaman beranda.
  * `manage_bill_viewmodel.dart`: Mengelola state navigasi, penambahan peserta baru, penambahan serta penghapusan item menu, dan kalkulasi otomatis nilai *Subtotal*.
* **View (`lib/views/`) & Reusable Widgets (`lib/widgets/`)**
  Lapisan yang murni bertugas menampilkan antarmuka visual kepada pengguna tanpa mencampuradukkan logika perhitungan:
  * `home_view.dart` & `manage_bill_view.dart`: Menampilkan tata letak halaman dan mendengarkan perubahan state dari ViewModel melalui widget `AnimatedBuilder`.
  * `history_card.dart` & `food_item_card.dart`: Komponen kartu *reusable* untuk menjaga konsistensi desain.
* **Theme (`lib/theme/app_colors.dart`)**
  Menyimpan palet warna aplikasi secara terpusat.

---

## 2. Petunjuk Cara Menjalankan Aplikasi

Pastikan **Flutter SDK** sudah terinstal di perangkat Anda. Ikuti langkah-langkah berikut untuk menjalankan proyek ini:

1. **Clone repositori ini:**
   ```bash
   git clone https://github.com
   ```
2. **Masuk ke direktori proyek:**
   ```bash
   cd patungan_yuk
   ```
3. **Unduh seluruh dependensi yang diperlukan:**
   ```bash
   flutter pub get
   ```
4. **Jalankan aplikasi** (melalui emulator Android/iOS atau browser Chrome):
   ```bash
   flutter run
   ```
   *(Untuk menjalankan langsung di browser Chrome, gunakan perintah: `flutter run -d chrome`)*

---

## 3. Refleksi

Melalui pengerjaan tugas ini, saya mempelajari pentingnya pemisahan tanggung jawab kode (*separation of concerns*) menggunakan pola arsitektur MVVM dalam pengembangan aplikasi Flutter. Dengan memindahkan seluruh logika perhitungan harga, pengelolaan daftar peserta, dan manipulasi data ke dalam ViewModel, kode pada lapisan View menjadi jauh lebih bersih dan fokus pada penyusunan tata letak widget. Saya juga memahami cara kerja manajemen state reaktif menggunakan `ChangeNotifier` dan `AnimatedBuilder` untuk memperbarui tampilan layar secara otomatis setiap kali data berubah, serta memecah elemen UI berulang ke dalam *custom widgets* seperti `HistoryCard` dan `FoodItemCard`.

Tantangan utama yang saya hadapi adalah pada tahap awal menyusun struktur direktori multi-file agar jalur impor (*import path*) antar-komponen seperti Model, ViewModel, dan View saling terhubung tanpa terjadi kesalahan kompilasi. Selain itu, memastikan daftar peserta yang bertambah banyak tidak menyebabkan *overflow* pada layar membutuhkan penyesuaian widget menggunakan `SingleChildScrollView` horizontal. Tantangan tersebut berhasil diatasi dengan menata hierarki folder secara sistematis dan menguji setiap interaksi UI secara bertahap.

---

## 4. Unit Testing

Pengujian otomatis (*unit testing*) diterapkan menggunakan paket `flutter_test` pada berkas `test/bill_calculation_test.dart` dengan mengikuti pola **Arrange–Act–Assert (AAA)**.

### Fitur dan Logika yang Diuji:
1. **Format Mata Uang (`CurrencyHelper.formatRupiah`):** Memastikan konversi nilai integer menjadi format string mata uang Rupiah yang valid (contoh: `125000` menjadi `Rp 125.000`).
2. **Manajemen Pesanan & Subtotal (`ManageBillViewModel`):** Menguji penambahan peserta, penambahan item menu beserta pemesannya, serta kalkulasi otomatis nilai `subtotal`.
3. **Kalkulasi Total Akhir (`TaxSummaryViewModel.grandTotal`):** Memverifikasi perhitungan total akhir setelah ditambahkan nominal PPN, biaya ongkir (saat mode pesan-antar aktif), pengurangan diskon promo, serta pembulatan *Smart Rounding*.
4. **Pembagian Tagihan Proporsional (`TaxSummaryViewModel.splitAmounts`):** Memastikan total tagihan terbagi secara akurat dan proporsional kepada masing-masing peserta sesuai harga menu yang mereka pesan.

### Cara Menjalankan Unit Test:
```bash
flutter test
```

## 1. Fitur yang Dipilih
Fitur yang diuji adalah **Pengelolaan Daftar Menu (*List Menu Management*)** yang terdapat di dalam kelas `ManageBillViewModel` (`lib/viewmodels/manage_bill_viewmodel.dart`). Fitur ini dipilih karena berisi logika manipulasi data dan perhitungan subtotal yang terisolasi penuh dari kode antarmuka pengguna (UI).

## 2. Logika yang Diuji
Pengujian ditulis pada berkas `test/menu_list_test.dart` menggunakan pola **Arrange–Act–Assert (AAA)** dengan 3 skenario utama:

1. **Penambahan Item Menu & Kalkulasi Subtotal (`addFoodItem`)**
   * **Arrange:** Menyiapkan `ManageBillViewModel` beserta dua peserta patungan.
   * **Act:** Menambahkan tiga item menu makanan/minuman beserta daftar pemesannya ke dalam list.
   * **Assert:** Memverifikasi bahwa seluruh item tersimpan dengan benar dan nilai `subtotal` terjumlah secara otomatis.
2. **Validasi Input Menu Tidak Valid**
   * **Arrange:** Menyiapkan `ManageBillViewModel` dan satu peserta.
   * **Act:** Mencoba memasukkan data yang tidak valid (nama menu kosong, harga `0`, harga negatif, serta daftar pemesan kosong).
   * **Assert:** Memastikan sistem menolak input tersebut sehingga `foodItems` tetap kosong dan `subtotal` tetap `0`.
3. **Penghapusan Item Menu (`removeFoodItem`)**
   * **Arrange:** Menambahkan dua item menu ke dalam daftar.
   * **Act:** Menghapus salah satu item menu berdasarkan `id` uniknya.
   * **Assert:** Memverifikasi jumlah item di dalam list berkurang dan nilai `subtotal` otomatis menyesuaikan.

## 3. Cara Menjalankan Unit Test
Jalankan perintah berikut pada terminal di direktori utama proyek:

```bash
flutter test test/menu_list_test.dart
```
