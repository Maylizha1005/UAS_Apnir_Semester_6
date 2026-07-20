# TODO: Testing koneksi ke API / URL

## Tujuan
Agar aplikasi Flutter bisa memanggil backend PHP (API) dengan benar.

## Langkah
1. Buka file: `lib/services/api_service.dart`.
2. Sesuaikan `baseUrl` dan `uploadBaseUrl` supaya bisa diakses oleh browser/HP emulator yang digunakan:
   - Untuk Flutter **Chrome/web** biasanya ganti `10.0.2.2` menjadi `http://localhost/...` atau IP yang sesuai komputer/server.
   - Untuk Flutter **Android emulator** gunakan `10.0.2.2`.
   - Untuk **HP fisik** gunakan IP komputer di jaringan yang sama.
3. Pastikan path ini valid:
   - `http://<host>/UAS_ReservasiTiketEvent/backend/api/events/read.php`
   - `http://<host>/UAS_ReservasiTiketEvent/backend/api/auth/login.php`
4. Jalankan lagi aplikasi:
   - `flutter run -d chrome`
5. Test flow minimal dari UI: login -> tampil event -> buat reservasi.

## Status
- [ ] Perbarui `baseUrl` dan `uploadBaseUrl` sesuai environment
- [ ] Cek lewat browser URL endpoint
- [ ] Jalankan Flutter dan verifikasi request berhasil

