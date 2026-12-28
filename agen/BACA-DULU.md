# Agen Kebudayaan: halaman workshop AR

| Halaman | Untuk siapa |
|---|---|
| `agen/` | Semua orang. Buka kamera, arahkan ke foto, benda 3D muncul |
| `agen/kirim.html` | Murid. Unggah GLB, racik efek, isi kartu |
| `agen/layar.html` | Proyektor. Empat foto pemicu dan QR. Klik foto untuk memperbesar, tombol F untuk layar penuh |
| `agen/admin.html` | Pengajar. Lihat kode kelompok, setujui, tolak, kunci pengiriman |

## Menyambungkan Supabase
Selama `config.js` kosong, halaman jalan dalam mode uji coba: kode AGEN1 sampai AGEN4, PIN admin bebas, dan karya hanya tersimpan di perangkat itu.

1. Buat akun dan proyek gratis di supabase.com.
2. Buka SQL Editor, tempel isi `supabase.sql`, ganti PIN di baris paling bawah, lalu Run.
3. Salin Project URL dan kunci "publishable" atau "anon" ke `config.js`. Kunci "secret" atau "service_role" jangan pernah dipakai di sini.
4. Buka `admin.html`, masukkan PIN, dan catat empat kode kelompok.

Proyek gratis dijeda setelah seminggu tidak dipakai. Buka lagi halamannya beberapa hari sebelum acara.

## Sebelum acara
- Tes di ruangan aslinya dengan proyektor dan beberapa HP.
- Cetak keempat foto `pemicu-*.jpg` sebagai cadangan.
- Setelah selesai, kunci pengiriman dari halaman admin.

Mengganti foto pemicu berarti `pemicu.mind` harus dibuat ulang lewat MindAR Image Target Compiler, dengan urutan karst, sungai, tewet, karim.

Foto pemicu: Dhani dan dokumentasi Budaya Etam. Pustaka: three.js, MindAR, glTF Transform, meshoptimizer, qrcode (MIT); TensorFlow.js (Apache 2.0); Plus Jakarta Sans (OFL).
