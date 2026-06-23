import 'dart:io';
import 'package:flutter/material.dart';
import '../models/app_theme.dart';
import '../models/app_strings.dart';
import '../models/movie.dart';
import '../services/auth_service.dart';
import '../services/favorite_service.dart';
import '../services/locale_service.dart';
import '../widgets/movie_poster_image.dart';
import 'detail_screen.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onViewFavorites;
  const ProfileScreen({super.key, this.onViewFavorites});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _favService = FavoriteService();
  String _username = '';
  String? _profilePicturePath;
  List<Movie> _favorites = [];

  @override
  void initState() {
    super.initState();
    _loadProfile();
    LocaleService.languageNotifier.addListener(_onLocaleChanged);
  }

  @override
  void dispose() {
    LocaleService.languageNotifier.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  Future<void> reload() => _loadProfile();

  Future<void> _loadProfile() async {
    final username = await _authService.getUsername();
    final picturePath = await _authService.getProfilePicturePath();
    final favs = await _favService.getFavorites();
    if (mounted) {
      setState(() {
        _username = username;
        _profilePicturePath = picturePath;
        _favorites = favs;
      });
    }
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    _loadProfile();
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(AppStrings.t('profile.logout'),
            style: const TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          AppStrings.t('profile.logoutConfirm'),
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.t('common.cancel'),
                style: const TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _authService.logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              }
            },
            child: Text(AppStrings.t('profile.logout'),
                style: const TextStyle(color: AppTheme.accentColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top + 56;
    final bottomPad = MediaQuery.of(context).padding.bottom + 80;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, topPad + 16, 20, bottomPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentColor.withValues(alpha: 0.4),
                            blurRadius: 30,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.cardColor,
                        border: Border.all(color: AppTheme.outlineVariant, width: 2),
                        image: _profilePicturePath != null
                            ? DecorationImage(
                                image: FileImage(File(_profilePicturePath!)),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _profilePicturePath == null
                          ? Center(
                              child: Text(
                                _username.isNotEmpty ? _username[0].toUpperCase() : 'U',
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppTheme.goldColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.bgColor, width: 2),
                        ),
                        child: const Icon(Icons.workspace_premium,
                            color: Colors.black, size: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _username.isNotEmpty ? _username : 'User',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.t('profile.premiumMember'),
                  style: const TextStyle(
                    color: AppTheme.accentColor,
                    fontSize: 12,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                  child: _statBox(_favorites.length.toString(),
                      AppStrings.t('profile.favorites'))),
              const SizedBox(width: 12),
              Expanded(child: _statBox('TMDb', AppStrings.t('profile.dataSource'))),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.t('profile.myWatchlist'),
                style: const TextStyle(
                    color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
              ),
              TextButton(
                onPressed: widget.onViewFavorites,
                child: Text(AppStrings.t('profile.viewAll'),
                    style: const TextStyle(color: AppTheme.accentColor)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 190,
            child: _favorites.isEmpty
                ? Center(
                    child: Text(
                      AppStrings.t('profile.noWatchlist'),
                      style: const TextStyle(color: AppTheme.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _favorites.take(8).length,
                    itemBuilder: (_, i) {
                      final movie = _favorites[i];
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => DetailScreen(movie: movie)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                              width: 130,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  MoviePosterImage(imageUrl: movie.posterUrl),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          AppTheme.bgColor.withValues(alpha: 0.9),
                                        ],
                                        stops: const [0.5, 1.0],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    left: 8,
                                    right: 8,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          movie.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: AppTheme.textPrimary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        Row(
                                          children: [
                                            const Icon(Icons.star,
                                                color: AppTheme.goldColor, size: 12),
                                            const SizedBox(width: 3),
                                            Text(
                                              movie.voteAverage.toStringAsFixed(1),
                                              style: const TextStyle(
                                                  color: AppTheme.goldColor, fontSize: 11),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 28),
          Text(
            AppStrings.t('profile.accountSettings'),
            style: const TextStyle(
                color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _settingsTile(
              Icons.settings_outlined, AppStrings.t('profile.settings'), _openSettings),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: AppTheme.textSecondary),
              label: Text(
                AppStrings.t('profile.logout'),
                style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.outlineVariant, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 11, letterSpacing: 0.5)),
        ],
      ),
    );
  }

  Widget _settingsTile(IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: AppTheme.textSecondary, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(label, style: const TextStyle(color: AppTheme.textPrimary)),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
