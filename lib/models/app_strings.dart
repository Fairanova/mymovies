import '../services/locale_service.dart';

class AppStrings {
  static String t(String key) {
    final lang = LocaleService.languageNotifier.value;
    final entry = _strings[key];
    if (entry == null) return key;
    return entry[lang] ?? entry['en'] ?? key;
  }

  static const Map<String, Map<String, String>> _strings = {
    // Bottom nav
    'nav.home': {'en': 'Home', 'id': 'Beranda'},
    'nav.search': {'en': 'Search', 'id': 'Cari'},
    'nav.favorites': {'en': 'Favorites', 'id': 'Favorit'},
    'nav.profile': {'en': 'Profile', 'id': 'Profil'},

    // Home screen
    'home.nowPlaying': {'en': 'NOW PLAYING', 'id': 'SEDANG TAYANG'},
    'home.watchTrailer': {'en': 'Watch Trailer', 'id': 'Tonton Trailer'},
    'home.trendingNow': {'en': 'Trending Now', 'id': 'Sedang Tren'},
    'home.seeAll': {'en': 'See All', 'id': 'Lihat Semua'},
    'home.recentlyReleased': {'en': 'Recently Released', 'id': 'Baru Rilis'},
    'home.noOverview': {'en': 'No overview available.', 'id': 'Sinopsis tidak tersedia.'},
    'home.loading': {'en': 'Loading movies...', 'id': 'Memuat film...'},
    'home.tryAgain': {'en': 'Try Again', 'id': 'Coba Lagi'},

    // Search screen
    'search.placeholder': {
      'en': 'Search movies, directors, actors...',
      'id': 'Cari film, sutradara, aktor...',
    },
    'search.exploreGenres': {'en': 'Explore Genres', 'id': 'Jelajahi Genre'},
    'search.trendingSearches': {'en': 'Trending Searches', 'id': 'Pencarian Populer'},
    'search.noResults': {'en': 'No movies found for', 'id': 'Tidak ada film ditemukan untuk'},

    // Favorites screen
    'favorites.title': {'en': 'My Favorites', 'id': 'Favorit Saya'},
    'favorites.subtitle': {
      'en': 'Your curated collection of cinematic masterpieces.',
      'id': 'Koleksi film pilihanmu.',
    },
    'favorites.empty': {'en': 'No favorite movies yet', 'id': 'Belum ada film favorit'},
    'favorites.emptyHint': {
      'en': 'Tap the heart icon on any movie\nto add it here',
      'id': 'Tekan ikon hati pada film apa pun\nuntuk menambahkannya di sini',
    },

    // Profile screen
    'profile.premiumMember': {'en': 'PREMIUM MEMBER', 'id': 'ANGGOTA PREMIUM'},
    'profile.favorites': {'en': 'FAVORITES', 'id': 'FAVORIT'},
    'profile.dataSource': {'en': 'DATA SOURCE', 'id': 'SUMBER DATA'},
    'profile.myWatchlist': {'en': 'My Watchlist', 'id': 'Daftar Tontonan'},
    'profile.viewAll': {'en': 'View All', 'id': 'Lihat Semua'},
    'profile.noWatchlist': {
      'en': 'No movies yet — add some from Search or Home.',
      'id': 'Belum ada film — tambahkan dari Cari atau Beranda.',
    },
    'profile.accountSettings': {'en': 'Account Settings', 'id': 'Pengaturan Akun'},
    'profile.settings': {'en': 'Settings', 'id': 'Pengaturan'},
    'profile.logout': {'en': 'Sign Out', 'id': 'Keluar'},
    'profile.logoutConfirm': {
      'en': 'Are you sure you want to sign out?',
      'id': 'Apakah Anda yakin ingin keluar?',
    },
    'common.cancel': {'en': 'Cancel', 'id': 'Batal'},
    'common.save': {'en': 'Save', 'id': 'Simpan'},
    'common.close': {'en': 'Close', 'id': 'Tutup'},
    'common.delete': {'en': 'Delete', 'id': 'Hapus'},

    // Detail screen
    'detail.synopsis': {'en': 'Synopsis', 'id': 'Sinopsis'},
    'detail.cast': {'en': 'Cast', 'id': 'Pemeran'},
    'detail.similarMovies': {'en': 'Similar Movies', 'id': 'Film Serupa'},
    'detail.noTrailer': {
      'en': 'No trailer available for this movie',
      'id': 'Trailer tidak tersedia untuk film ini',
    },
    'detail.couldNotOpenTrailer': {
      'en': 'Could not open trailer',
      'id': 'Tidak dapat membuka trailer',
    },
    'detail.addedToFavorites': {'en': 'Added to Favorites', 'id': 'Ditambahkan ke Favorit'},
    'detail.removedFromFavorites': {
      'en': 'Removed from Favorites',
      'id': 'Dihapus dari Favorit',
    },

    // Settings screen
    'settings.title': {'en': 'Settings', 'id': 'Pengaturan'},
    'settings.account': {'en': 'Account', 'id': 'Akun'},
    'settings.changeUsername': {'en': 'Change Username', 'id': 'Ubah Username'},
    'settings.changePassword': {'en': 'Change Password', 'id': 'Ubah Password'},
    'settings.changeEmail': {'en': 'Change Email', 'id': 'Ubah Email'},
    'settings.profilePicture': {'en': 'Profile Picture', 'id': 'Foto Profil'},
    'settings.notifications': {'en': 'Notifications', 'id': 'Notifikasi'},
    'settings.pushNotifications': {'en': 'Push Notifications', 'id': 'Notifikasi Push'},
    'settings.emailNotifications': {'en': 'Email Notifications', 'id': 'Notifikasi Email'},
    'settings.appearance': {'en': 'Appearance', 'id': 'Tampilan'},
    'settings.darkMode': {'en': 'Dark Mode', 'id': 'Mode Gelap'},
    'settings.darkModeDesc': {
      'en': 'MyMovies is designed exclusively for dark mode',
      'id': 'MyMovies dirancang khusus untuk mode gelap',
    },
    'settings.language': {'en': 'Language', 'id': 'Bahasa'},
    'settings.about': {'en': 'About', 'id': 'Tentang'},
    'settings.appVersion': {'en': 'App Version', 'id': 'Versi Aplikasi'},
    'settings.termsOfService': {'en': 'Terms of Service', 'id': 'Ketentuan Layanan'},
    'settings.privacyPolicy': {'en': 'Privacy Policy', 'id': 'Kebijakan Privasi'},
    'settings.dangerZone': {'en': 'Danger Zone', 'id': 'Zona Berbahaya'},
    'settings.newUsernameHint': {'en': 'New username', 'id': 'Username baru'},
    'settings.currentPasswordHint': {'en': 'Current password', 'id': 'Password saat ini'},
    'settings.newPasswordHint': {'en': 'New password', 'id': 'Password baru'},
    'settings.usernameUpdated': {'en': 'Username updated', 'id': 'Username berhasil diubah'},
    'settings.usernameFailed': {
      'en': 'Failed to update username',
      'id': 'Gagal mengubah username',
    },
    'settings.passwordUpdated': {'en': 'Password updated', 'id': 'Password berhasil diubah'},
    'settings.passwordIncorrect': {
      'en': 'Current password is incorrect',
      'id': 'Password saat ini salah',
    },
    'settings.emailUpdated': {'en': 'Email updated', 'id': 'Email berhasil diubah'},
    'settings.emailInvalid': {
      'en': 'Please enter a valid email address',
      'id': 'Masukkan alamat email yang valid',
    },
    'settings.profilePictureUpdated': {
      'en': 'Profile picture updated',
      'id': 'Foto profil berhasil diubah',
    },
    'settings.deleteAccountConfirm': {
      'en':
          'This will permanently erase your username, password, and all favorites stored on this device. This cannot be undone.',
      'id':
          'Ini akan menghapus permanen username, password, dan semua favorit yang tersimpan di perangkat ini. Tindakan ini tidak dapat dibatalkan.',
    },
    'settings.logout': {'en': 'Logout', 'id': 'Keluar'},
    'settings.deleteAccount': {'en': 'Delete Account', 'id': 'Hapus Akun'},
  };
}
