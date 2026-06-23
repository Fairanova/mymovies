import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import 'locale_service.dart';
import 'translation_service.dart';

class ApiService {
  String get _apiKey => dotenv.env['TMDB_API_KEY'] ?? '';
  static const String _baseUrl = 'https://api.themoviedb.org/3';
  final _translationService = TranslationService();

  static const Map<String, String> _tmdbLocales = {
    'en': 'en-US',
    'id': 'id-ID',
  };

  String get _language =>
      _tmdbLocales[LocaleService.languageNotifier.value] ?? 'en-US';

  // Retry once — TMDb sometimes hiccups when a screen fires several
  // requests at once (detail + fallback, similar + fallback, credits...).
  Future<http.Response> _get(Uri uri) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await http.get(uri).timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) return response;
        if (attempt == 0) {
          await Future.delayed(const Duration(milliseconds: 500));
          continue;
        }
        return response;
      } catch (_) {
        if (attempt == 0) {
          await Future.delayed(const Duration(milliseconds: 500));
          continue;
        }
        rethrow;
      }
    }
    throw Exception('Request failed: $uri');
  }

  Map<String, dynamic> _decodeJson(http.Response response, String errorMessage) {
    if (response.statusCode != 200) throw Exception(errorMessage);
    return json.decode(response.body) as Map<String, dynamic>;
  }

  // Refetches in English when needsFallback flags a gap (e.g. an empty
  // overview) and merges it in via patch. Falls back to the original result
  // if even the English refetch fails.
  Future<T> _withEnglishFallback<T>({
    required Future<T> Function(String lang) fetch,
    required bool Function(T result) needsFallback,
    required Future<T> Function(T primary, T fallback) patch,
  }) async {
    final primary = await fetch(_language);
    if (_language == 'en-US' || !needsFallback(primary)) return primary;
    try {
      final fallback = await fetch('en-US');
      return await patch(primary, fallback);
    } catch (_) {
      return primary;
    }
  }

  Future<List<Movie>> getNowPlayingMovies({int page = 1}) async {
    Uri build(String lang) => Uri.parse(
        '$_baseUrl/movie/now_playing?api_key=$_apiKey&language=$lang&page=$page');
    return _fetchMovieListWithFallback(build);
  }

  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    Uri build(String lang) => Uri.parse(
        '$_baseUrl/movie/popular?api_key=$_apiKey&language=$lang&page=$page');
    return _fetchMovieListWithFallback(build);
  }

  Future<List<Movie>> getTopRatedMovies({int page = 1}) async {
    Uri build(String lang) => Uri.parse(
        '$_baseUrl/movie/top_rated?api_key=$_apiKey&language=$lang&page=$page');
    return _fetchMovieListWithFallback(build);
  }

  Future<List<Movie>> getUpcomingMovies({int page = 1}) async {
    Uri build(String lang) => Uri.parse(
        '$_baseUrl/movie/upcoming?api_key=$_apiKey&language=$lang&page=$page');
    return _fetchMovieListWithFallback(build);
  }

  Future<MovieDetail> getMovieDetail(int movieId) async {
    Future<MovieDetail> fetch(String lang) async {
      final response = await _get(
        Uri.parse('$_baseUrl/movie/$movieId?api_key=$_apiKey&language=$lang'),
      );
      return MovieDetail.fromJson(_decodeJson(response, 'Failed to load movie detail'));
    }

    // TMDb returns an empty overview when no translation exists for the
    // selected language; fall back to English so the screen isn't blank.
    return _withEnglishFallback<MovieDetail>(
      fetch: fetch,
      needsFallback: (detail) => detail.overview.isEmpty,
      patch: (detail, fallback) async {
        final translatedOverview = await _translationService.translate(fallback.overview);
        return detail.copyWith(overview: translatedOverview);
      },
    );
  }

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    if (query.isEmpty) return [];
    Uri build(String lang) => Uri.parse(
        '$_baseUrl/search/movie?api_key=$_apiKey&language=$lang&query=${Uri.encodeComponent(query)}&page=$page');
    return _fetchMovieListWithFallback(build);
  }

  // New/obscure movies often have no recommendations or similar data yet,
  // so fall back to other movies in the same genre as a last resort.
  Future<List<Movie>> getSimilarMovies(int movieId, {List<int> genreIds = const []}) async {
    Uri recommendations(String lang) => Uri.parse(
        '$_baseUrl/movie/$movieId/recommendations?api_key=$_apiKey&language=$lang');
    final recommended = await _fetchMovieListWithFallback(recommendations);
    if (recommended.isNotEmpty) return recommended;

    Uri similar(String lang) =>
        Uri.parse('$_baseUrl/movie/$movieId/similar?api_key=$_apiKey&language=$lang');
    final similarMovies = await _fetchMovieListWithFallback(similar);
    if (similarMovies.isNotEmpty) return similarMovies;

    if (genreIds.isEmpty) return [];
    final byGenre = await discoverByGenre(genreIds.first);
    return byGenre.where((m) => m.id != movieId).toList();
  }

  Future<String?> getTrailerUrl(int movieId) async {
    Future<List<dynamic>> fetch(String lang) async {
      final response = await _get(
        Uri.parse('$_baseUrl/movie/$movieId/videos?api_key=$_apiKey&language=$lang'),
      );
      if (response.statusCode != 200) return [];
      final data = json.decode(response.body);
      final results = (data['results'] as List<dynamic>?) ?? [];
      return results
          .where((v) => v['site'] == 'YouTube' && v['type'] == 'Trailer')
          .toList();
    }

    final videos = await _withEnglishFallback<List<dynamic>>(
      fetch: fetch,
      needsFallback: (videos) => videos.isEmpty,
      patch: (primary, fallback) async => fallback,
    );
    if (videos.isEmpty) return null;

    final official = videos.firstWhere(
      (v) => v['official'] == true,
      orElse: () => videos.first,
    );
    return 'https://www.youtube.com/watch?v=${official['key']}';
  }

  Future<List<Cast>> getMovieCredits(int movieId) async {
    final response = await _get(
      Uri.parse('$_baseUrl/movie/$movieId/credits?api_key=$_apiKey&language=$_language'),
    );
    final data = _decodeJson(response, 'Failed to load credits');
    final cast = data['cast'] as List<dynamic>;
    return cast.map((c) => Cast.fromJson(c)).toList();
  }

  Future<List<Genre>> getGenres() async {
    final response = await _get(
      Uri.parse('$_baseUrl/genre/movie/list?api_key=$_apiKey&language=$_language'),
    );
    final data = _decodeJson(response, 'Failed to load genres');
    final genres = data['genres'] as List<dynamic>;
    return genres.map((g) => Genre.fromJson(g)).toList();
  }

  Future<List<Movie>> discoverByGenre(int genreId, {int page = 1}) async {
    Uri build(String lang) => Uri.parse(
        '$_baseUrl/discover/movie?api_key=$_apiKey&language=$lang&with_genres=$genreId&page=$page');
    return _fetchMovieListWithFallback(build);
  }

  Future<List<Movie>> _fetchMovieListWithFallback(Uri Function(String lang) buildUri) async {
    Future<List<Movie>> fetch(String lang) async => _parseMovieList(await _get(buildUri(lang)));

    return _withEnglishFallback<List<Movie>>(
      fetch: fetch,
      needsFallback: (movies) => movies.any((m) => m.overview.isEmpty),
      patch: (movies, fallbackMovies) async {
        final fallbackOverviews = {for (final m in fallbackMovies) m.id: m.overview};
        return Future.wait(movies.map((m) async {
          if (m.overview.isNotEmpty) return m;
          final fallbackOverview = fallbackOverviews[m.id];
          if (fallbackOverview == null || fallbackOverview.isEmpty) return m;

          // Translation has its own internal fallback to the English text, so
          // a hiccup here still leaves this one movie better off than before,
          // without affecting the other movies in the list.
          final translatedOverview = await _translationService.translate(fallbackOverview);
          return m.copyWith(overview: translatedOverview);
        }));
      },
    );
  }

  List<Movie> _parseMovieList(http.Response response) {
    final data = _decodeJson(response, 'Failed to load data: ${response.statusCode}');
    final results = data['results'] as List<dynamic>;
    return results.map((json) => Movie.fromJson(json)).toList();
  }
}
