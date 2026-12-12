# Daftar Pokémon

Aplikasi Flutter sederhana untuk mengambil dan menampilkan 5 nama Pokémon.

Endpoint: https://pokeapi.co/api/v2/pokemon?limit=5&offset=0

Kode utama ada di `lib/main.dart`. Request menggunakan package `http`,
kemudian data `results` ditampilkan dengan `FutureBuilder` dan `ListView`.
Ketuk Pokémon untuk melihat gambar, tipe, tinggi, berat, dan statistiknya.
Halaman detail menggunakan endpoint `/api/v2/pokemon/{name}/`.
Tersedia indikator loading dan tombol coba lagi jika request gagal.

Jalankan:

```sh
flutter pub get
flutter run
```

Pemeriksaan:

```sh
flutter analyze
flutter test
```
