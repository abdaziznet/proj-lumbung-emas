# Local SQLite data storage

> Keputusan: data operasional disimpan di SQLite lokal. Data lama dari luar aplikasi tidak diimpor dan perlu ditambahkan kembali secara manual.

## Tujuan

Simpan seluruh data operasional aplikasi di SQLite menggunakan `sqflite`. Google Sign-In dan Firebase Authentication dipakai untuk daftar/login dan identitas akun, bukan sebagai mekanisme sinkronisasi data.

Operasi baca/tulis aplikasi menggunakan database lokal. Data tidak otomatis tersedia di perangkat lain atau setelah aplikasi dihapus; jelaskan hal ini kepada pengguna di UI dan dokumentasi.

## Kondisi sekarang

- `sqflite` dipakai untuk menyimpan portfolio, ringkasan, dan harga.
- Refresh harga REST API menyimpan harga ke SQLite.
- Login memakai Google Sign-In dan Firebase Authentication.

## Perilaku yang diharapkan

1. Google Sign-In/Firebase Authentication tetap berjalan dengan flow yang sama untuk daftar/login.
2. Setelah login, database lokal dibuka dan data selalu dipisahkan berdasarkan Firebase UID. Pengguna lain di perangkat yang sama tidak boleh melihat atau mengubah data akun sebelumnya.
3. Operasi portfolio dan transaksi, penghitungan/ringkasan, serta data harga menggunakan SQLite. Refresh harga dari REST API tetap bekerja dan menyimpan harga ke SQLite.
4. Perubahan CRUD tersimpan secara transaksional dan dapat dibaca kembali setelah aplikasi ditutup dan dibuka lagi.
5. Pergantian akun tidak memakai state, cache, atau database scope akun sebelumnya. Logout tidak menghapus data akun secara diam-diam; data akun dapat digunakan kembali ketika akun yang sama login lagi di perangkat tersebut.
6. Sediakan cara yang jelas bagi pengguna untuk menghapus data lokal akun aktif. Database lokal tidak berisi access token, refresh token, Google credentials, atau private key.
7. Tentukan dan dokumentasikan perlindungan data saat tersimpan di perangkat. Jika kebutuhan produk memerlukan enkripsi database di luar perlindungan OS, pilih library SQLite terenkripsi yang kompatibel dan uji dampaknya sebelum rilis.

## Task implementasi

- [x] Inventarisasi boundary penyimpanan portfolio, ringkasan, harga, dependency injection, konfigurasi, dan dokumentasi.
- [x] Definisikan skema SQLite dengan UID pemilik, constraint, index, tipe angka/tanggal, dan aturan soft-delete.
- [ ] Implementasikan database helper/service `sqflite` dengan inisialisasi aman, foreign keys, transaksi, error mapping, dan migrasi skema versi mendatang.
- [ ] Ganti datasource portfolio, summary, dan pricing menjadi repository/datasource SQLite. Pertahankan kontrak domain/use case yang sesuai agar UI tidak memuat SQL.
- [ ] Pastikan semua CRUD transaksi, pencarian/filter/sort, summary, dan harga memakai query parameterized dan transaksi database pada perubahan multi-row.
- [ ] Hubungkan refresh REST API harga ke SQLite dan pastikan perubahan harga menghitung ulang nilai aset/summary yang bergantung padanya tanpa perlu logout atau membuka ulang aplikasi.
- [ ] Pisahkan data berdasarkan Firebase UID dan bersihkan state/provider/cache ketika pengguna logout atau beralih akun.
- [x] Pertahankan Google Sign-In dan Firebase Authentication untuk identitas akun.
- [x] Tidak menyediakan importer data eksternal.
- [x] Tambahkan penghapusan data lokal akun aktif dengan konfirmasi dan perbarui privacy policy, README, setup, dan arsitektur.

## Test dan review wajib

- [ ] Unit test database open/close, skema awal, upgrade/migrasi skema, transaksi rollback, dan error handling.
- [ ] Unit test CRUD portfolio: insert, update, query per UID, soft delete, sorting/filter, serta tidak ada akses silang antar UID.
- [ ] Unit test pricing: upsert berdasarkan brand/metal, delete, parsing tipe angka/tanggal, dan refresh harga memperbarui perhitungan aset.
- [ ] Unit test account isolation: data akun A tidak terbaca/terubah akun B; logout/account switch membersihkan state tetapi mempertahankan database masing-masing.
- [x] Test memakai database sementara/in-memory dan fake HTTP boundary.
- [ ] Tambahkan integration test pada alur database dan migrasi yang bisa dijalankan lokal; manual test di perangkat mencakup login, restart app, account switch, offline, dan penghapusan data lokal.
- [x] Jalankan seluruh `flutter test` dan `flutter analyze`; keduanya lulus.
- [x] Review jalur baca/tulis: operasi data menggunakan SQLite lokal.
- [ ] Catat hasil test/analyzer dan diagnostics lama yang tidak terkait pada PR/issue.

## Acceptance criteria

- [ ] Google Sign-In/Firebase Authentication tetap berfungsi tanpa perubahan perilaku daftar/login yang tidak diperlukan.
- [ ] Semua data operasional portfolio, ringkasan, dan harga disimpan serta dibaca dari SQLite lokal.
- [ ] Data terisolasi per Firebase UID di satu perangkat; logout tidak menampilkan data akun sebelumnya kepada akun lain.
- [x] Tidak ada importer data eksternal; data lama tidak dipindahkan.
- [ ] Refresh REST harga memperbarui database dan valuasi portfolio secara konsisten.
- [x] Seluruh test yang tersedia lulus dan analyzer tidak menemukan issue. Manual test perangkat belum dicatat.
- [ ] UI dan privacy policy menjelaskan bahwa data disimpan lokal pada perangkat dan tidak tersinkron otomatis antarperangkat.

## Batas perubahan

- Jangan mengubah penyedia autentikasi: Google Sign-In dan Firebase Authentication tetap digunakan.
- Jangan mengubah sumber REST API harga, rumus harga provider, format uang, atau tampilan fitur kecuali diperlukan untuk menjelaskan penyimpanan lokal dan migrasi.
- Pertahankan pemisahan presentation, domain, dan data layer project; widget tidak boleh menjalankan SQL secara langsung.

## Skill project yang digunakan

- `.agents/skills/flutter-apply-architecture-best-practices/SKILL.md` — implementasikan service/database, repository/datasource, domain logic, provider, dan UI pada layer masing-masing.
- `.agents/skills/dart-add-unit-test/SKILL.md` — buat test berlapis dengan database sementara/fake, jalankan, review failure, dan ulangi sampai lulus.
- `.agents/skills/dart-run-static-analysis/SKILL.md` — format, jalankan analyzer, tinjau diagnostics, dan perbaiki issue yang berkaitan dengan perubahan.
- `.agents/skills/design-taste-frontend/SKILL.md` — gunakan jika menambah atau mengubah UI disclosure, migrasi, atau hapus data lokal.
