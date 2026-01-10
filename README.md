# SmartWarung

SmartWarung adalah aplikasi Point of Sales (POS) berbasis Flutter untuk UMKM yang memudahkan pengelolaan produk, transaksi, stok barang, laporan penjualan, dan analisis pendapatan secara real-time.

## Fitur Aplikasi

- Login & Register (Supabase Auth)
- Manajemen Produk (CRUD)
- Manajemen Transaksi (CRUD)
- Konfirmasi pembayaran via scan
- Laporan penjualan harian / mingguan / bulanan
- Grafik analitik penjualan (FL Chart)
- Best selling product
- Monitoring stok
- Export PDF (opsional)
- Responsive UI

## Teknologi & Library

- sdk: flutter
- supabase_flutter: ^2.3.4 (database + auth + storage)
- provider: ^6.0.5 (state management)
- image_picker: ^1.0.7
- fl_chart: ^0.65.0 (chart & analitik)
- intl: ^0.18.0
- pdf: ^3.10.5
- printing: ^5.11.0 (export PDF)


## Screenshot
- login [](screenshots/login.jpeg)
- register [](screenshots/register.jpeg)

1. tampilan admin
- dashboard1 [](screenshots/dashboard1.jpeg)
- dashboard2 [](screenshots/dashboard2.jpeg)
- kelola produk [](screenshots/kelola_produk.jpeg)
- tambah produk [](screenshots/tambah_produk.jpeg)
- verifikasi transaksi [](screenshots/kelola_verifikasi.jpeg)
- stok barang  [](screenshots/stok_barang.jpeg)
- laporan pemasukan  [](screenshots/laporan_pemasukan.jpeg)

2. tampilan customer
- dashboard [](screenshots/dashboard-customer.jpeg)
- keranjang [](screenshots/keranjang.jpeg)
- riwayat transaksi [](screenshots/riwayat_transaksi.jpeg)
- checkout [](screenshots/checkout.jpeg)

## Instalasi & Menjalankan SmartWarung

Berikut langkah untuk menjalankan aplikasi SmartWarung di lokal:

1. Clone Repository
Pastikan Git sudah terinstall, lalu jalankan:
- git clone https://github.com/zidan14871/smartwarung.git
- cd smartwarung

2. Install dependency:
Jalankan Perintah:
- flutter pub get

3. Konfigurasi Supabase
- Buat file : lib/config/app_config.dart
- Isi dengan :
class AppConfig {
  static const supabaseUrl = "YOUR_SUPABASE_URL";
  static const supabaseAnonKey = "YOUR_SUPABASE_ANON_KEY";
}
Kedua value ini dapat dilihat pada halaman Project Settings → API di Supabase.

4. Menjalankan Aplikasi
Masukkan perintah : flutter run

## Database Schema
[](screenshots/database.png)

## Struktur Project
smartwarung/
├── lib/
│ ├── admin/
│ │ ├── services/
│ │ ├── models/
│ │ ├── products/
│ │ ├── reports/
│ │ ├── stock/
│ │ ├── widgets/
│ │ ├── admin_home.dart
│ │ ├── transaction_verify_page.dart
│ ├── auth/
│ │ ├── login_page.dart
│ │ ├── register_page.dart
│ ├── customer/
│ ├── main.dart

## Download APK
https://github.com/zidan14871/smartwarung/releases/tag/v1.0.0