# Checklist Persiapan Publish ke Google Play Store

Checklist ini merangkum temuan proyek dan pekerjaan yang perlu diselesaikan sebelum mengirim aplikasi Lumbung Emas untuk review.

## P0 — Penghalang sebelum upload

- [ ] **Ganti signing release dari debug ke upload key.** Temuan: konfigurasi release di `android/app/build.gradle.kts` memakai signing debug, dan AAB lama ditandatangani dengan Android Debug. Buat upload key, simpan keystore dan kredensial di luar Git, konfigurasi signing release, lalu build AAB baru. Lihat [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756).
- [ ] **Lengkapi penghapusan akun dan data.** Temuan: penghapusan yang ditemukan hanya menyentuh data lokal; belum terlihat penghapusan akun/data di backend. Tambahkan alur permintaan hapus akun di aplikasi dan halaman web publik untuk mengajukan penghapusan. Pastikan data terkait benar-benar dihapus sesuai cakupan penyimpanan aplikasi. Lihat [persyaratan penghapusan akun](https://support.google.com/googleplay/android-developer/answer/13327111).
- [ ] **Rapikan dan publikasikan kebijakan privasi.** Temuan: kebijakan saat ini berupa file lokal, belum ditemukan tautannya di aplikasi, dan beberapa klaim/alamat kontak perlu dicocokkan dengan implementasi. Perbarui jenis data yang dikumpulkan, penggunaan dan pembagian data, retensi/penghapusan, pihak pengembang, dan kontak. Host sebagai halaman publik HTTPS, lalu tautkan dari aplikasi serta Play Console. Lihat [Kebijakan Data Pengguna](https://support.google.com/googleplay/android-developer/answer/10144311).
- [ ] **Isi Data safety berdasarkan audit kode dan dependency.** Deklarasikan data yang dikumpulkan atau dibagikan oleh aplikasi maupun SDK, tujuan penggunaan, keamanan, dan mekanisme penghapusannya. Cocokkan deklarasi dengan perilaku aplikasi. Lihat [panduan menyiapkan aplikasi untuk review](https://support.google.com/googleplay/android-developer/answer/9859455).
- [ ] **Naikkan `versionCode` sesuai keadaan listing.** Temuan: metadata AAB lama menunjukkan `versionCode` 1. Pastikan nilainya lebih tinggi daripada versi yang pernah diupload ke listing yang sama.
- [ ] **Buat AAB rilis baru dan periksa hasilnya.** AAB lama bertanggal 17 Maret 2026 dan memakai debug key, jadi jangan dipakai untuk upload produksi.

## P1 — Lengkapi listing dan deklarasi Play Console

- [ ] **Siapkan aset listing wajib:** ikon Google Play 512×512 PNG, feature graphic 1024×500, dan minimal dua screenshot sesuai format/dimensi. Ikon launcher yang ada di repo belum tentu sesuai sebagai ikon listing. Lihat [persyaratan aset listing](https://support.google.com/googleplay/android-developer/answer/9866151).
- [ ] Isi nama aplikasi, deskripsi singkat dan lengkap, kategori, serta email kontak.
- [ ] Lengkapi App content: deklarasi iklan, target audiens, rating konten, Data safety, kebijakan privasi, dan petunjuk akses untuk reviewer jika fitur tertentu memerlukan akun.
- [ ] Pastikan deskripsi listing sesuai fungsi nyata aplikasi. Jelaskan jika data hanya tersimpan di perangkat dan tidak tersinkron, bila memang begitu. Selaraskan deskripsi dengan kebijakan privasi dan Data safety.
- [ ] Periksa identitas developer dan akses akun Play Console, termasuk email kontak publik dan informasi yang diminta pada akun developer.

## P2 — Pemeriksaan teknis dan rilis

- [ ] **Pertahankan target API 36.** Temuan: konfigurasi Flutter proyek saat ini menghasilkan target API 36, sesuai persyaratan yang berlaku untuk aplikasi baru dan update mulai 31 Agustus 2026. Lihat [persyaratan target API Google Play](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en).
- [ ] Periksa permission Android dan dependency. Hapus permission yang tidak dipakai; pastikan perilaku tiap SDK tercakup dalam kebijakan privasi dan Data safety.
- [ ] Uji AAB rilis pada perangkat Android: login/daftar, tambah dan ubah transaksi, penyimpanan data, logout, hapus akun, serta penanganan koneksi gagal. Hasil pemeriksaan sebelumnya: `flutter test` lulus 4 test dan `flutter analyze` tidak menemukan masalah. Pemeriksaan tersebut belum menggantikan uji alur rilis di perangkat.
- [ ] Cek ulang halaman Play Console sebelum mengirim review. Pastikan tidak ada item **Needs attention** dan reviewer dapat membuka fitur utama aplikasi.

## Gerbang siap upload

Rilis baru bisa dianggap siap diajukan setelah AAB ditandatangani dengan upload key, penghapusan akun/data dan kebijakan privasi selesai, deklarasi Data safety sesuai implementasi, aset listing lengkap, serta Play Console tidak menampilkan item wajib yang belum diisi.
