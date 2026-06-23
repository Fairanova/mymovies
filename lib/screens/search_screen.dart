import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/app_theme.dart';
import '../models/app_strings.dart';
import '../services/api_service.dart';
import '../services/locale_service.dart';
import '../widgets/movie_poster_image.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _apiService = ApiService();
  final _searchCtrl = TextEditingController();
  List<Movie> _results = [];
  List<Genre> _genres = [];
  bool _isLoading = false;
  String _query = '';
  int? _selectedGenreId;

  static const _trendingSearches = [
    'Dune: Part Two',
    'Oppenheimer',
    'Christopher Nolan',
  ];

  @override
  void initState() {
    super.initState();
    _loadGenres();
    LocaleService.languageNotifier.addListener(_onLocaleChanged);
  }

  @override
  void dispose() {
    LocaleService.languageNotifier.removeListener(_onLocaleChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadGenres() async {
    try {
      final genres = await _apiService.getGenres();
      if (mounted) setState(() => _genres = genres);
    } catch (_) {
      // Keep the screen usable even if genres fail to load.
    }
  }

  void _onLocaleChanged() {
    if (!mounted) return;
    _loadGenres();
    if (_selectedGenreId != null) {
      _searchByGenreId(_selectedGenreId!);
    } else if (_query.isNotEmpty) {
      _search(_query);
    } else {
      setState(() {});
    }
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _query = '';
        _selectedGenreId = null;
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _query = query.trim();
      _selectedGenreId = null;
    });
    try {
      final movies = await _apiService.searchMovies(query.trim());
      if (mounted) {
        setState(() {
          _results = movies;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _searchByGenreId(int genreId) async {
    setState(() {
      _isLoading = true;
      _selectedGenreId = genreId;
      _query = _genres.firstWhere((g) => g.id == genreId, orElse: () => Genre(id: genreId, name: '')).name;
    });
    _searchCtrl.text = _query;
    try {
      final movies = await _apiService.discoverByGenre(genreId);
      if (mounted) {
        setState(() {
          _results = movies;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _selectTrending(String text) {
    _searchCtrl.text = text;
    _search(text);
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
          SizedBox(
            height: 52,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceHigh,
                borderRadius: BorderRadius.circular(30),
              ),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: AppTheme.textPrimary),
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: AppStrings.t('search.placeholder'),
                  hintMaxLines: 1,
                  isCollapsed: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AppTheme.textSecondary),
                          onPressed: () {
                            _searchCtrl.clear();
                            _search('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppTheme.surfaceHigh,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) {
                  setState(() {});
                  if (v.length > 2) _search(v);
                  if (v.isEmpty) _search('');
                },
                onSubmitted: _search,
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(color: AppTheme.accentColor),
              ),
            )
          else if (_query.isNotEmpty)
            _buildResults()
          else
            _buildExplore(),
        ],
      ),
    );
  }

  Widget _buildExplore() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.t('search.exploreGenres'),
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _genres.map((genre) {
            final selected = _selectedGenreId == genre.id;
            return GestureDetector(
              onTap: () => _searchByGenreId(genre.id),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.accentColor : AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: selected ? AppTheme.accentColor : AppTheme.outlineVariant,
                  ),
                ),
                child: Text(
                  genre.name,
                  style: TextStyle(
                    color: selected ? Colors.white : AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 28),
        Text(
          AppStrings.t('search.trendingSearches'),
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ..._trendingSearches.map((text) => InkWell(
              onTap: () => _selectTrending(text),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.trending_up, color: AppTheme.textSecondary),
                    const SizedBox(width: 14),
                    Text(text, style: const TextStyle(color: AppTheme.textPrimary)),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildResults() {
    if (_results.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.search_off, size: 60, color: AppTheme.textSecondary),
              const SizedBox(height: 16),
              Text(
                '${AppStrings.t('search.noResults')}\n"$_query"',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _results.map((movie) {
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailScreen(movie: movie)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: MoviePosterImage(
                    imageUrl: movie.posterUrl,
                    width: 64,
                    height: 96,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        movie.releaseDate.length >= 4
                            ? movie.releaseDate.substring(0, 4)
                            : '-',
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star, color: AppTheme.goldColor, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            movie.voteAverage.toStringAsFixed(1),
                            style: const TextStyle(
                              color: AppTheme.goldColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
