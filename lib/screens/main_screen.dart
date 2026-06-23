import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/app_theme.dart';
import '../models/app_strings.dart';
import '../services/auth_service.dart';
import '../services/locale_service.dart';
import '../widgets/mymovies_logo.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'favorite_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  String _username = '';
  String? _profilePicturePath;
  final _authService = AuthService();
  final _favoriteKey = GlobalKey<FavoriteScreenState>();
  final _profileKey = GlobalKey<ProfileScreenState>();

  late final List<Widget> _screens = [
    const HomeScreen(),
    const SearchScreen(),
    FavoriteScreen(key: _favoriteKey),
    ProfileScreen(key: _profileKey, onViewFavorites: () => _goToTab(2)),
  ];

  @override
  void initState() {
    super.initState();
    _loadUsername();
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

  Future<void> _loadUsername() async {
    final name = await _authService.getUsername();
    final picturePath = await _authService.getProfilePicturePath();
    if (mounted) {
      setState(() {
        _username = name;
        _profilePicturePath = picturePath;
      });
    }
  }

  void _goToTab(int index) {
    setState(() => _currentIndex = index);
    if (index == 2) _favoriteKey.currentState?.reload();
    if (index == 3) _profileKey.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: Stack(
        children: [
          IndexedStack(index: _currentIndex, children: _screens),
          _buildHeader(topPad),
          _buildBottomNav(bottomPad),
        ],
      ),
    );
  }

  Widget _buildHeader(double topPad) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: topPad + 56,
        padding: EdgeInsets.only(top: topPad),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A0908), Colors.transparent],
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: 58),
            const Expanded(
              child: Center(
                child: MyMoviesLogo(
                  iconSize: 26,
                  textSize: 18,
                  direction: Axis.horizontal,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => _goToTab(3),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.cardColor,
                    border: Border.all(color: AppTheme.outlineVariant),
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
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(double bottomPad) {
    final items = [
      (Icons.home_outlined, Icons.home, AppStrings.t('nav.home')),
      (Icons.search, Icons.search, AppStrings.t('nav.search')),
      (Icons.favorite_border, Icons.favorite, AppStrings.t('nav.favorites')),
      (Icons.person_outline, Icons.person, AppStrings.t('nav.profile')),
    ];

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 64 + bottomPad,
            padding: EdgeInsets.only(bottom: bottomPad),
            decoration: BoxDecoration(
              color: AppTheme.cardColor.withValues(alpha: 0.85),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (i) {
                final isActive = _currentIndex == i;
                final (outline, filled, label) = items[i];
                return GestureDetector(
                  onTap: () => _goToTab(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isActive ? filled : outline,
                        color: isActive
                            ? AppTheme.goldColor
                            : AppTheme.textSecondary,
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                          color: isActive
                              ? AppTheme.goldColor
                              : AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (isActive)
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: AppTheme.goldColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

}
