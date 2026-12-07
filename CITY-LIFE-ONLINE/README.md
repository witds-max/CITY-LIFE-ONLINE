# CITY LIFE ONLINE

Starter project Godot 4 untuk game open-world original Android.

## Isi saat ini
- Scene 3D awal dengan tanah, jalan, bangunan blok sederhana, dan cahaya.
- Karakter 3D third-person dengan kamera.
- Input keyboard untuk uji di editor.
- Fondasi koneksi ENet multiplayer dengan batas 50 peer.

## Cara membuka
1. Ekstrak ZIP.
2. Buka Godot 4.x.
3. Import `project.godot`.
4. Jalankan project (F6/F5).

## Catatan multiplayer penting
Ini adalah prototipe awal, belum merupakan server publik siap pakai. Tombol host membuat server pada perangkat yang menjalankannya. Fungsi join masih perlu dihubungkan ke alamat IP server. Agar pemain dari internet bisa bergabung, diperlukan dedicated server/VPS, konfigurasi port UDP, sinkronisasi pemain yang lebih lengkap, validasi server-side, dan pengujian beban. Angka 50 adalah target kapasitas, bukan kapasitas yang sudah teruji.

## Android
Untuk ekspor APK, pasang Godot export templates dan konfigurasi Android SDK/JDK di editor. APK belum disertakan dalam ZIP ini.

## Branding
- Logo disimpan di `assets/branding/logo.png`.
- Logo dipakai sebagai ikon proyek Godot dan ditampilkan di panel UI awal.
