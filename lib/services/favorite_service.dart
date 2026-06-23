import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';
import 'auth_service.dart';

class FavoriteService {
  static const String _legacyKey = 'favorite_movies';
  final _authService = AuthService();

  Future<String> _keyFor([String? username]) async {
    username ??= await _authService.getUsername();
    return 'favorite_movies_$username';
  }

  Future<List<Movie>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final username = await _authService.getUsername();
    final key = await _keyFor(username);
    var jsonString = prefs.getString(key);

    if (jsonString == null) {
      // One-time migration from the old single-account favorites list.
      // Only the account that actually owned that legacy data should
      // inherit it — not whichever account happens to ask first.
      final legacy = prefs.getString(_legacyKey);
      final legacyOwner = await _authService.getLegacyUsername();
      if (legacy != null && legacyOwner == username) {
        jsonString = legacy;
        await prefs.setString(key, legacy);
        await prefs.remove(_legacyKey);
      }
    }

    jsonString ??= '[]';
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((j) => Movie.fromJson(j)).toList();
  }

  Future<void> addFavorite(Movie movie) async {
    final favorites = await getFavorites();
    if (!favorites.any((m) => m.id == movie.id)) {
      favorites.add(movie);
      await _saveFavorites(favorites);
    }
  }

  Future<void> removeFavorite(int movieId) async {
    final favorites = await getFavorites();
    favorites.removeWhere((m) => m.id == movieId);
    await _saveFavorites(favorites);
  }

  Future<bool> isFavorite(int movieId) async {
    final favorites = await getFavorites();
    return favorites.any((m) => m.id == movieId);
  }

  Future<void> toggleFavorite(Movie movie) async {
    final isFav = await isFavorite(movie.id);
    if (isFav) {
      await removeFavorite(movie.id);
    } else {
      await addFavorite(movie);
    }
  }

  Future<void> clearFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(await _keyFor());
  }

  Future<void> _saveFavorites(List<Movie> movies) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(movies.map((m) => m.toJson()).toList());
    await prefs.setString(await _keyFor(), jsonString);
  }
}
