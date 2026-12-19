# Kurir Paket Lokal

- **Nama:** Ni Kadek Ditha Maheswari
- **NIM:** 2401010055
- **Prodi:** Sistem Informasi Pagi 2 (Kelas B) 
- **Judul Aplikasi:** Kurir Paket Lokal

## Deskripsi Fitur
Aplikasi manajemen jasa kurir lokal berbasis Flutter untuk mencatat penerimaan paket, menghitung ongkos kirim otomatis (berdasarkan berat asli vs berat volume), mengelola data paket secara persisten menggunakan SQLite (`sqflite`), memperbarui status pengiriman, serta melacak nomor resi melalui pencarian manual maupun QR Code Scanner.

## Fitur Utama
1. **Dashboard / Home:** Ringkasan jumlah paket (Total, Diterima, Dikirim, Sampai), filter berdasarkan status, serta state UI Loading, Empty, dan Error.
2. **Form Penerimaan & Edit Paket:** Validasi input lengkap, preview ongkos kirim real-time, dan pembuatan nomor resi otomatis (`KPL-YYYYMMDD-XXXX`).
3. **Detail Paket & Timeline Status:** Menampilkan QR Code resi, detail dimensi/berat/ongkir, tombol edit & hapus dengan konfirmasi, serta pembaruan status bertahap.
4. **Lacak Resi & QR Scanner:** Pencarian paket berdasarkan nomor resi melalui input manual atau pemindaian kamera (`mobile_scanner`).

## Aturan Bisnis
- **Berat Volume (kg):** `(panjang * lebar * tinggi) / 6000.0`
- **Berat Ditagih (kg):** Nilai maksimum antara `beratAsli` dan `beratVolume`, dibulatkan ke atas ke `1 kg` terdekat (`ceil()`).
- **Tarif Pengiriman:**
  - Dalam Kota: `Rp10.000 / kg`
  - Luar Kota: `Rp18.000 / kg`
- **Transisi Status:** Wajib berurutan `Diterima` -> `Dikirim` -> `Sampai` (tidak boleh melompat, mundur, atau ke status yang sama).

## Cara Menjalankan
```bash
flutter pub get
flutter test
flutter analyze
flutter run
```

## Screenshot

### 1. Dashboard
Halaman utama untuk melihat daftar paket dan ringkasan data pengiriman.

<img src="docs/Screenshot_1.png" width="300">

### 2. Form Penerimaan Paket
Halaman untuk memasukkan data pengirim, penerima, alamat tujuan, berat, dimensi, dan zona pengiriman.

<img src="docs/screenshot_22.png" width="300">

### 3. Detail Paket dan QR Code
Menampilkan nomor resi, QR Code, informasi pengiriman, berat paket, dan total ongkos kirim.

<img src="docs/screenshot_33.png" width="300">

### 4. Riwayat Status Pengiriman
Menampilkan riwayat perubahan status paket dari Diterima, Dikirim, hingga Sampai beserta waktu perubahan.

<img src="docs/screenshot_44.png" width="300">

### 5. Lacak Resi
Fitur pencarian paket berdasarkan nomor resi untuk melihat informasi dan status pengiriman.

<img src="docs/screenshot_55.png" width="300">

### 6. Scan QR Resi
Fitur pemindaian QR Code menggunakan kamera HP untuk mencari nomor resi paket.

<img src="docs/screenshot_6.png" width="300">
