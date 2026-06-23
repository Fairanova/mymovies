import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_theme.dart';
import '../models/app_strings.dart';
import '../services/auth_service.dart';
import '../services/favorite_service.dart';
import '../services/locale_service.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _authService = AuthService();
  final _favService = FavoriteService();

  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _loadingPrefs = true;
  String? _email;
  String? _profilePicturePath;

  static const _keyPush = 'pref_push_notifications';
  static const _keyEmailNotif = 'pref_email_notifications';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final email = await _authService.getEmail();
    final picturePath = await _authService.getProfilePicturePath();
    if (mounted) {
      setState(() {
        _pushNotifications = prefs.getBool(_keyPush) ?? true;
        _emailNotifications = prefs.getBool(_keyEmailNotif) ?? false;
        _email = email;
        _profilePicturePath = picturePath;
        _loadingPrefs = false;
      });
    }
  }

  Future<void> _setPush(bool value) async {
    setState(() => _pushNotifications = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPush, value);
  }

  Future<void> _setEmailNotif(bool value) async {
    setState(() => _emailNotifications = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEmailNotif, value);
  }

  Future<void> _changeEmail() async {
    final controller = TextEditingController(text: _email ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(AppStrings.t('settings.changeEmail'),
            style: const TextStyle(color: AppTheme.textPrimary)),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: const InputDecoration(hintText: 'you@example.com'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.t('common.cancel'),
                style: const TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(AppStrings.t('common.save'),
                style: const TextStyle(color: AppTheme.accentColor)),
          ),
        ],
      ),
    );

    if (result == null) return;
    final success = await _authService.changeEmail(result);
    if (!mounted) return;
    if (success) {
      setState(() => _email = result.trim().toLowerCase());
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(success
              ? AppStrings.t('settings.emailUpdated')
              : AppStrings.t('settings.emailInvalid'))),
    );
  }

  String get _languageLabel => LocaleService.currentLanguageLabel;

  Future<void> _pickLanguage() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(AppStrings.t('settings.language'),
            style: const TextStyle(color: AppTheme.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: LocaleService.supportedLanguages.entries.map((entry) {
            final isSelected = LocaleService.languageNotifier.value == entry.key;
            return ListTile(
              title: Text(entry.value, style: const TextStyle(color: AppTheme.textPrimary)),
              trailing: isSelected
                  ? const Icon(Icons.check, color: AppTheme.accentColor)
                  : null,
              onTap: () => Navigator.pop(ctx, entry.key),
            );
          }).toList(),
        ),
      ),
    );

    if (selected == null) return;
    await LocaleService.setLanguage(selected);
    if (mounted) setState(() {});
  }

  Future<void> _pickProfilePicture() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    await _authService.setProfilePicturePath(picked.path);
    if (!mounted) return;
    setState(() => _profilePicturePath = picked.path);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.t('settings.profilePictureUpdated'))),
    );
  }

  Future<void> _changeUsername() async {
    final username = await _authService.getUsername();
    if (!mounted) return;
    final controller = TextEditingController(text: username);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(AppStrings.t('settings.changeUsername'),
            style: const TextStyle(color: AppTheme.textPrimary)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration:
              InputDecoration(hintText: AppStrings.t('settings.newUsernameHint')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.t('common.cancel'),
                style: const TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(AppStrings.t('common.save'),
                style: const TextStyle(color: AppTheme.accentColor)),
          ),
        ],
      ),
    );

    if (result == null || result.trim().isEmpty) return;
    final success = await _authService.changeUsername(result);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(success
              ? AppStrings.t('settings.usernameUpdated')
              : AppStrings.t('settings.usernameFailed'))),
    );
  }

  Future<void> _changePassword() async {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(AppStrings.t('settings.changePassword'),
            style: const TextStyle(color: AppTheme.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              obscureText: true,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                  hintText: AppStrings.t('settings.currentPasswordHint')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newController,
              obscureText: true,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration:
                  InputDecoration(hintText: AppStrings.t('settings.newPasswordHint')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.t('common.cancel'),
                style: const TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppStrings.t('common.save'),
                style: const TextStyle(color: AppTheme.accentColor)),
          ),
        ],
      ),
    );

    if (result != true) return;
    if (newController.text.trim().isEmpty) return;
    final success =
        await _authService.changePassword(currentController.text, newController.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(success
              ? AppStrings.t('settings.passwordUpdated')
              : AppStrings.t('settings.passwordIncorrect'))),
    );
  }

  void _showTextDialog(String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(title, style: const TextStyle(color: AppTheme.textPrimary)),
        content: SingleChildScrollView(
          child: Text(body, style: const TextStyle(color: AppTheme.textSecondary, height: 1.5)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.t('common.close'),
                style: const TextStyle(color: AppTheme.accentColor)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(AppStrings.t('settings.deleteAccount'),
            style: const TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          AppStrings.t('settings.deleteAccountConfirm'),
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.t('common.cancel'),
                style: const TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppStrings.t('common.delete'),
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await _favService.clearFavorites();
    await _authService.deleteAccount();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      appBar: AppBar(
        backgroundColor: AppTheme.bgColor,
        title: Text(AppStrings.t('settings.title'),
            style: const TextStyle(color: AppTheme.textPrimary)),
        iconTheme: const IconThemeData(color: AppTheme.textPrimary),
      ),
      body: _loadingPrefs
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentColor))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _sectionTitle(AppStrings.t('settings.account')),
                _tile(Icons.person_outline, AppStrings.t('settings.changeUsername'),
                    onTap: _changeUsername),
                _tile(Icons.lock_outline, AppStrings.t('settings.changePassword'),
                    onTap: _changePassword),
                _tile(Icons.email_outlined, AppStrings.t('settings.changeEmail'),
                    trailingText: _email, onTap: _changeEmail),
                _tile(Icons.photo_camera_outlined, AppStrings.t('settings.profilePicture'),
                    onTap: _pickProfilePicture,
                    leading: _profilePicturePath != null
                        ? CircleAvatar(
                            radius: 18,
                            backgroundImage: FileImage(File(_profilePicturePath!)),
                          )
                        : null),
                const SizedBox(height: 24),
                _sectionTitle(AppStrings.t('settings.notifications')),
                _switchTile(Icons.notifications_outlined,
                    AppStrings.t('settings.pushNotifications'), _pushNotifications, _setPush),
                _switchTile(Icons.mail_outline, AppStrings.t('settings.emailNotifications'),
                    _emailNotifications, _setEmailNotif),
                const SizedBox(height: 24),
                _sectionTitle(AppStrings.t('settings.appearance')),
                _switchTile(Icons.dark_mode_outlined, AppStrings.t('settings.darkMode'), true,
                    null,
                    subtitle: AppStrings.t('settings.darkModeDesc')),
                _tile(Icons.language_outlined, AppStrings.t('settings.language'),
                    trailingText: _languageLabel, onTap: _pickLanguage),
                const SizedBox(height: 24),
                _sectionTitle(AppStrings.t('settings.about')),
                _tile(Icons.info_outline, AppStrings.t('settings.appVersion'),
                    trailingText: 'v1.0.0'),
                _tile(Icons.description_outlined, AppStrings.t('settings.termsOfService'),
                    onTap: () => _showTextDialog('Terms of Service',
                        'By using MyMovies you agree to use this app for personal, non-commercial movie discovery purposes. Movie data is provided by The Movie Database (TMDb) and is subject to change. We are not responsible for the accuracy of third-party content.')),
                _tile(Icons.privacy_tip_outlined, AppStrings.t('settings.privacyPolicy'),
                    onTap: () => _showTextDialog('Privacy Policy',
                        'MyMovies stores your username, password, and favorites locally on your device only. We do not transmit this data to any server other than public TMDb API requests for movie data. Uninstalling the app or using Delete Account removes all locally stored data.')),
                const SizedBox(height: 24),
                _sectionTitle(AppStrings.t('settings.dangerZone')),
                _tile(Icons.delete_outline, AppStrings.t('settings.deleteAccount'),
                    onTap: _deleteAccount, danger: true),
                const SizedBox(height: 20),
              ],
            ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
            color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _tile(IconData icon, String label,
      {VoidCallback? onTap, String? trailingText, bool danger = false, Widget? leading}) {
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
                leading ??
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceHigh,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon,
                          color: danger ? Colors.red : AppTheme.textSecondary, size: 20),
                    ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(label,
                      style: TextStyle(color: danger ? Colors.red : AppTheme.textPrimary)),
                ),
                if (trailingText != null)
                  Text(trailingText, style: const TextStyle(color: AppTheme.textSecondary))
                else if (onTap != null)
                  const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _switchTile(IconData icon, String label, bool value, ValueChanged<bool>? onChanged,
      {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: AppTheme.textPrimary)),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(subtitle,
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                    ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppTheme.accentColor,
            ),
          ],
        ),
      ),
    );
  }
}
