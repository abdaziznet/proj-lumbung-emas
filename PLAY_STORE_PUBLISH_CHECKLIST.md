# Checklist Persiapan Publish ke Google Play Store

Checklist ini merangkum temuan proyek dan pekerjaan yang perlu diselesaikan sebelum mengirim aplikasi Lumbung Emas untuk review. Setiap butir dilengkapi langkah penyelesaian dan cara memastikan hasilnya.

## P0 — Penghalang sebelum upload

- [ ] **Ganti signing release dari debug ke upload key.** Temuan: konfigurasi release di `android/app/build.gradle.kts` memakai signing debug, dan AAB lama ditandatangani dengan Android Debug.
  - **Cara menyelesaikan:** Buat upload key dengan `keytool` (gunakan alias dan masa berlaku yang aman). Simpan file keystore dan password di luar Git, misalnya di lokasi lokal yang terlindungi atau secret CI. Tambahkan konfigurasi signing release di `android/app/build.gradle.kts` yang membaca path, alias, dan password dari environment/secret; jangan menulis rahasia langsung ke source code. Hapus `signingConfigs.getByName("debug")` dari build type `release`, lalu build ulang AAB.
  - **Verifikasi:** Periksa AAB dengan `jarsigner -verify -verbose -certs` atau Android Studio APK Analyzer dan pastikan sertifikatnya bukan Android Debug. Catat serta amankan fingerprint upload certificate. Lihat [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756).
- [ ] **Lengkapi penghapusan akun dan data.** Temuan: penghapusan yang ditemukan hanya menyentuh data lokal; belum terlihat penghapusan akun/data di backend.
  - **Cara menyelesaikan:** Inventarisasi data per akun di perangkat, backend, dan layanan pihak ketiga. Sediakan menu penghapusan di aplikasi yang meminta autentikasi/konfirmasi, lalu panggil mekanisme backend untuk menghapus atau menganonimkan akun dan data terkait. Hapus juga data lokal dan tangani kegagalan dengan pesan serta opsi mencoba lagi. Buat halaman web publik HTTPS untuk permintaan penghapusan bagi pengguna yang sudah tidak bisa mengakses aplikasi, dan jelaskan cakupan serta waktu prosesnya.
  - **Verifikasi:** Uji akun contoh, lalu pastikan akun dan data yang termasuk cakupan benar-benar hilang dari tiap penyimpanan. Pastikan tautan web bisa dibuka tanpa login dan tautan di aplikasi menuju alur yang benar. Lihat [persyaratan penghapusan akun](https://support.google.com/googleplay/android-developer/answer/13327111).
- [ ] **Rapikan dan publikasikan kebijakan privasi.** Temuan: kebijakan saat ini berupa file lokal, belum ditemukan tautannya di aplikasi, dan beberapa klaim/alamat kontak perlu dicocokkan dengan implementasi.
  - **Cara menyelesaikan:** Audit data yang dikumpulkan aplikasi dan SDK, lalu tulis jenis data, tujuan, pembagian/penerima, retensi, keamanan, pilihan pengguna, cara meminta penghapusan, nama pihak pengembang, dan kontak yang benar. Hapus klaim yang tidak sesuai implementasi. Terbitkan sebagai halaman publik HTTPS dengan akses tanpa login; tambahkan tautan di aplikasi (misalnya Pengaturan/Tentang) dan masukkan URL yang sama di Play Console.
  - **Verifikasi:** Buka URL dari browser tanpa login dan dari aplikasi. Cocokkan setiap pernyataan dengan kode, konfigurasi SDK, dan jawaban Data safety. Lihat [Kebijakan Data Pengguna](https://support.google.com/googleplay/android-developer/answer/10144311).
- [ ] **Isi Data safety berdasarkan audit kode dan dependency.** Deklarasikan data yang dikumpulkan atau dibagikan oleh aplikasi maupun SDK, tujuan penggunaan, keamanan, dan mekanisme penghapusannya.
  - **Cara menyelesaikan:** Tinjau izin Android, seluruh dependency/SDK, konfigurasi backend, dan alur aplikasi. Untuk setiap jenis data, catat apakah dikumpulkan, dibagikan, diproses sementara, tujuan pemakaian, apakah wajib/opsional, praktik keamanan, serta pilihan penghapusan. Gunakan hasil inventaris itu untuk mengisi formulir Data safety di Play Console, termasuk bila hasil audit menyatakan tidak ada pengumpulan data.
  - **Verifikasi:** Cocokkan jawaban formulir dengan kebijakan privasi dan perilaku versi yang akan dirilis; minta penanggung jawab backend/SDK mengonfirmasi alur yang tidak terlihat di kode klien. Lihat [panduan menyiapkan aplikasi untuk review](https://support.google.com/googleplay/android-developer/answer/9859455).
- [ ] **Naikkan `versionCode` sesuai keadaan listing.** Temuan: metadata AAB lama menunjukkan `versionCode` 1.
  - **Cara menyelesaikan:** Periksa version code tertinggi yang pernah diupload ke aplikasi dengan application ID `com.lumbungemas.lumbungemas` di semua track Play Console. Naikkan `versionCode` pada konfigurasi Flutter yang digunakan build (umumnya bagian `version:` di `pubspec.yaml`, atau parameter build CI) ke angka yang lebih tinggi; perbarui `versionName` bila perlu.
  - **Verifikasi:** Build AAB, lalu periksa metadata versi AAB dan pastikan version code lebih tinggi daripada seluruh versi yang pernah diupload.
- [ ] **Buat AAB rilis baru dan periksa hasilnya.** AAB lama bertanggal 17 Maret 2026 dan memakai debug key, jadi jangan dipakai untuk upload produksi.
  - **Cara menyelesaikan:** Setelah signing, version code, dan konfigurasi rilis siap, jalankan `flutter clean` bila diperlukan lalu `flutter build appbundle --release`. Gunakan hasil terbaru di `build/app/outputs/bundle/release/app-release.aab`; simpan artefak beserta catatan commit/version code.
  - **Verifikasi:** Pastikan build selesai tanpa error, application ID benar, version code sesuai listing, sertifikat bukan debug, dan AAB dapat diunggah ke track internal untuk pemeriksaan awal.

## P1 — Lengkapi listing dan deklarasi Play Console

- [ ] **Siapkan aset listing wajib:** ikon Google Play 512×512 PNG, feature graphic 1024×500, dan minimal dua screenshot sesuai format/dimensi. Ikon launcher yang ada di repo belum tentu sesuai sebagai ikon listing.
  - **Cara menyelesaikan:** Ekspor ikon listing PNG 512×512 tanpa transparansi yang tidak diizinkan, buat feature graphic 1024×500, lalu ambil sedikitnya dua screenshot nyata dari aplikasi pada perangkat/emulator. Hindari teks promosi atau elemen yang menyesatkan dan pastikan gambar menampilkan fungsi yang tersedia.
  - **Verifikasi:** Periksa dimensi, format, keterbacaan, dan konsistensi aset; unggah semuanya pada halaman Store listing dan pastikan pratinjau Play Console tidak memotong konten penting. Lihat [persyaratan aset listing](https://support.google.com/googleplay/android-developer/answer/9866151).
- [ ] Isi nama aplikasi, deskripsi singkat dan lengkap, kategori, serta email kontak.
  - **Cara menyelesaikan:** Tulis nama dan deskripsi yang menjelaskan fungsi Lumbung Emas secara faktual, pilih kategori yang paling sesuai, lalu gunakan email dukungan yang aktif dan dipantau. Lengkapi seluruh kolom listing utama dan terjemahan yang memang akan diterbitkan.
  - **Verifikasi:** Baca pratinjau listing sebagai calon pengguna; pastikan tidak ada klaim yang belum tersedia, salah ketik, placeholder, atau email yang tidak bisa dihubungi.
- [ ] Lengkapi App content: deklarasi iklan, target audiens, rating konten, Data safety, kebijakan privasi, dan petunjuk akses untuk reviewer jika fitur tertentu memerlukan akun.
  - **Cara menyelesaikan:** Buka **Policy and programs → App content** di Play Console dan selesaikan tiap formulir. Jawab deklarasi iklan sesuai perilaku aplikasi, tetapkan kelompok usia/audiens yang benar, isi kuesioner rating, tautkan kebijakan privasi, dan berikan langkah serta kredensial akun reviewer bila diperlukan. Isi Data safety berdasarkan audit P0.
  - **Verifikasi:** Pastikan setiap item berstatus selesai/siap, jawaban menggambarkan build yang diunggah, dan akun reviewer dapat login serta membuka fitur utama.
- [ ] Pastikan deskripsi listing sesuai fungsi nyata aplikasi. Jelaskan jika data hanya tersimpan di perangkat dan tidak tersinkron, bila memang begitu.
  - **Cara menyelesaikan:** Telusuri fitur utama dan aliran penyimpanan aktual, lalu sesuaikan deskripsi singkat/panjang agar hanya menjanjikan hal yang benar-benar tersedia. Terangkan batasan sinkronisasi, kebutuhan koneksi, dan fitur yang memerlukan akun jika relevan.
  - **Verifikasi:** Bandingkan deskripsi dengan build rilis, kebijakan privasi, dan Data safety; hapus kalimat yang bertentangan atau memberi kesan kemampuan yang belum ada.
- [ ] Periksa identitas developer dan akses akun Play Console, termasuk email kontak publik dan informasi yang diminta pada akun developer.
  - **Cara menyelesaikan:** Tinjau halaman detail akun developer di Play Console, lengkapi identitas dan informasi kontak sesuai permintaan Google, verifikasi alamat email/telepon bila diminta, serta pastikan pemilik dan anggota tim yang perlu akses memiliki peran yang tepat.
  - **Verifikasi:** Konfirmasi email publik bisa menerima pesan, tidak ada notifikasi verifikasi yang tertunda, dan pengguna yang akan mengirim rilis dapat membuka aplikasi serta track yang benar.

## P2 — Pemeriksaan teknis dan rilis

- [ ] **Pertahankan target API 36.** Temuan: konfigurasi Flutter proyek saat ini menghasilkan target API 36, sesuai persyaratan yang berlaku untuk aplikasi baru dan update mulai 31 Agustus 2026.
  - **Cara menyelesaikan:** Pertahankan `targetSdk = flutter.targetSdkVersion` di `android/app/build.gradle.kts` dan gunakan Flutter/Android Gradle Plugin yang mengisi target API 36. Jika toolchain mengubah hasilnya, setel versi yang diwajibkan secara eksplisit setelah memastikan kompatibilitas plugin dan behavior perubahan Android.
  - **Verifikasi:** Periksa manifest gabungan atau metadata AAB dan pastikan target SDK hasil build adalah 36. Cek kembali tenggat dan persyaratan terbaru di [persyaratan target API Google Play](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en).
- [ ] Periksa permission Android dan dependency. Hapus permission yang tidak dipakai; pastikan perilaku tiap SDK tercakup dalam kebijakan privasi dan Data safety.
  - **Cara menyelesaikan:** Tinjau `android/app/src/main/AndroidManifest.xml`, manifest hasil merge, dan dependency di `pubspec.yaml`/Gradle. Untuk tiap permission dan SDK, catat fitur yang memakainya; hapus deklarasi yang tidak diperlukan dan perbarui penjelasan privasi/Data safety bila ada pemrosesan data.
  - **Verifikasi:** Periksa daftar permission pada hasil build dan jalankan aplikasi tanpa memberikan permission opsional untuk memastikan fitur lain tetap berfungsi.
- [ ] Uji AAB rilis pada perangkat Android: login/daftar, tambah dan ubah transaksi, penyimpanan data, logout, hapus akun, serta penanganan koneksi gagal. Hasil pemeriksaan sebelumnya: `flutter test` lulus 4 test dan `flutter analyze` tidak menemukan masalah. Pemeriksaan tersebut belum menggantikan uji alur rilis di perangkat.
  - **Cara menyelesaikan:** Unggah AAB ke track internal, instal melalui jalur Play testing, lalu jalankan skenario dengan akun uji: daftar/login, tambah/ubah transaksi, tutup-buka aplikasi dan cek persistensi, logout/login kembali, minta hapus akun, putuskan koneksi saat operasi, dan pulihkan koneksi. Catat perangkat, versi aplikasi, langkah, dan hasil setiap skenario; perbaiki blocker lalu build ulang.
  - **Verifikasi:** Pastikan tidak ada crash, kehilangan data tak terduga, atau layar macet. Pastikan penghapusan mencakup backend sesuai cakupan dan tester dapat mengulang setiap alur pada AAB kandidat rilis.
- [ ] Cek ulang halaman Play Console sebelum mengirim review. Pastikan tidak ada item **Needs attention** dan reviewer dapat membuka fitur utama aplikasi.
  - **Cara menyelesaikan:** Tinjau dashboard, status rilis, Store listing, App content, kebijakan, dan hasil pemeriksaan otomatis. Selesaikan semua permintaan tindakan dan unggah artefak final ke track tujuan. Perbarui instruksi reviewer dan kredensial demo yang masih berlaku.
  - **Verifikasi:** Buka halaman ringkasan dan pastikan tidak ada item wajib tertunda/berstatus **Needs attention**; lakukan pemeriksaan terakhir bahwa AAB, version code, listing, deklarasi, tautan privasi, dan akses reviewer saling cocok.

## Gerbang siap upload

Rilis baru bisa dianggap siap diajukan setelah AAB ditandatangani dengan upload key, penghapusan akun/data dan kebijakan privasi selesai, deklarasi Data safety sesuai implementasi, aset listing lengkap, serta Play Console tidak menampilkan item wajib yang belum diisi.
