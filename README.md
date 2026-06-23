
# MyMovies - Aplikasi Flutter

Aplikasi Android untuk melihat daftar film menggunakan TMDb API, dibuat dengan Flutter.

## Halaman yang tersedia

| Halaman | Keterangan |
|---------|------------|
| Login | Masuk dengan akun demo |
| Beranda | Daftar film terbaru, populer, top rated + banner slider |
| Cari | Search film berdasarkan judul |
| Favorit | Film yang sudah di-love (disimpan lokal) |
| Profil | Info akun & logout |
| Detail | Detail lengkap film + film serupa |

## ⚠️ WAJIB: Pasang API Key TMDb

1. Daftar API Key gratis di https://www.themoviedb.org/settings/api
2. Copy `.env.example` jadi `.env` di root project
3. Isi `.env` dengan API Key kamu:
   ```
   TMDB_API_KEY=api_key_kamu_di_sini
   ```

`.env` sudah di-gitignore, jadi key kamu tidak akan ke-commit ke Git.

## Cara Jalankan

```bash
flutter pub get
flutter run
```

## Akun Demo Login

| Username | Password |
|----------|----------|
| user     | user123  |

Atau bikin akun baru lewat halaman Sign Up.

## Cara Pakai Favorit

- Tap ikon ❤️ di poster film → film masuk ke halaman Favorit
- Di halaman Favorit, geser kiri untuk hapus, atau tap ❤️

## Bahasa & Judul Film

App bisa ganti bahasa tampilan (Indonesia/English) lewat halaman Settings, tapi:

- **Judul film selalu pakai judul rilis asli** (`original_title` dari TMDb) dan **tidak ikut berubah** mengikuti bahasa app. Judul aslinya bisa dalam bahasa apa pun sesuai negara produksinya — bukan cuma Indonesia/Inggris, misalnya film Bollywood bisa tampil dengan judul asli berbahasa Hindi, film Jepang/Korea dengan judul asli bahasa Jepang/Korea, dst.
- **Sinopsis** ikut bahasa yang dipilih di app. Kalau TMDb tidak punya terjemahan sinopsis untuk bahasa tersebut, app otomatis fallback ke sinopsis bahasa Inggris lalu menerjemahkannya.

## Dependencies

- `http` - API calls ke TMDb
- `flutter_dotenv` - Baca API key dari `.env`
- `shared_preferences` - Simpan login state & favorit
- `cached_network_image` - Load & cache gambar poster
- `flutter_rating_bar` - Tampilan bintang rating
- `shimmer` - Loading effect
- `provider` - State management bahasa app
- `image_picker` - Pilih foto profil
- `url_launcher` - Buka trailer YouTube

## Struktur Folder

```
lib/
├── main.dart                   # Entry point + Splash Screen
├── models/
│   ├── movie.dart              # Model Movie, MovieDetail, Genre, Cast
│   ├── app_theme.dart          # Warna & tema aplikasi
│   └── app_strings.dart        # Teks multi-bahasa (ID/EN)
├── services/
│   ├── api_service.dart        # Koneksi ke TMDb API
│   ├── auth_service.dart       # Login / signup / profil akun
│   ├── favorite_service.dart   # Simpan favorit per akun
│   ├── locale_service.dart     # Ganti bahasa app
│   └── translation_service.dart # Terjemahan sinopsis fallback
├── screens/
│   ├── login_screen.dart       # Halaman login
│   ├── signup_screen.dart      # Halaman daftar
│   ├── main_screen.dart        # Bottom nav wrapper
│   ├── home_screen.dart        # Beranda
│   ├── detail_screen.dart      # Detail film
│   ├── search_screen.dart      # Pencarian
│   ├── favorite_screen.dart    # Favorit
│   ├── profile_screen.dart     # Profil
│   ├── settings_screen.dart    # Pengaturan akun & bahasa
│   └── movie_list_screen.dart  # List film (lihat semua)
└── widgets/
    ├── auth_scaffold.dart      # Komponen UI login/signup
    ├── movie_poster_image.dart # Poster/backdrop dengan fallback
    └── mymovies_logo.dart      # Logo app (clapperboard)
```
