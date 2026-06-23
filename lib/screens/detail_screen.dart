import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/movie.dart';
import '../models/app_theme.dart';
import '../models/app_strings.dart';
import '../services/api_service.dart';
import '../services/favorite_service.dart';
import '../widgets/movie_poster_image.dart';

class DetailScreen extends StatefulWidget {
  final Movie movie;
  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _apiService = ApiService();
  final _favService = FavoriteService();

  MovieDetail? _detail;
  List<Movie> _similar = [];
  List<Cast> _cast = [];
  String? _trailerUrl;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
    _checkFavorite();
  }

  Future<void> _loadDetail() async {
    try {
      final results = await Future.wait([
        _apiService.getMovieDetail(widget.movie.id),
        _apiService.getSimilarMovies(widget.movie.id, genreIds: widget.movie.genreIds),
        _apiService.getMovieCredits(widget.movie.id),
        _apiService.getTrailerUrl(widget.movie.id),
      ]);
      if (mounted) {
        setState(() {
          _detail = results[0] as MovieDetail;
          _similar = results[1] as List<Movie>;
          _cast = results[2] as List<Cast>;
          _trailerUrl = results[3] as String?;
        });
      }
    } catch (e) {
      // Keep showing the basic movie info passed in via widget.movie.
    }
  }

  Future<void> _openTrailer() async {
    if (_trailerUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t('detail.noTrailer'))),
      );
      return;
    }
    final uri = Uri.parse(_trailerUrl!);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t('detail.couldNotOpenTrailer'))),
      );
    }
  }

  Future<void> _checkFavorite() async {
    final isFav = await _favService.isFavorite(widget.movie.id);
    if (mounted) setState(() => _isFavorite = isFav);
  }

  Future<void> _toggleFavorite() async {
    await _favService.toggleFavorite(widget.movie);
    setState(() => _isFavorite = !_isFavorite);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite
                ? AppStrings.t('detail.addedToFavorites')
                : AppStrings.t('detail.removedFromFavorites'),
          ),
          backgroundColor: AppTheme.accentColor,
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppTheme.bgColor,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroAndPoster(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: _buildInfo(),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildSynopsis(),
                ),
                const SizedBox(height: 24),
                if (_cast.isNotEmpty) _buildCast(),
                if (_similar.isNotEmpty) _buildSimilar(),
                const SizedBox(height: 30),
              ],
            ),
          ),
          Positioned(
            top: topPad + 8,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.cardColor.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroAndPoster() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          height: 260,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MoviePosterImage(imageUrl: widget.movie.backdropUrl),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppTheme.bgColor.withValues(alpha: 0.5),
                      AppTheme.bgColor,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -70,
          left: 20,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentColor.withValues(alpha: 0.4),
                  blurRadius: 18,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: MoviePosterImage(
                imageUrl: widget.movie.posterUrl,
                width: 120,
                height: 180,
                errorChild: const Icon(Icons.movie, color: AppTheme.textSecondary, size: 40),
              ),
            ),
          ),
        ),
        const SizedBox(height: 70, width: double.infinity),
      ],
    );
  }

  Widget _buildInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 136, top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.movie.title,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  if (widget.movie.releaseDate.length >= 4)
                    Text(
                      widget.movie.releaseDate.substring(0, 4),
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                    ),
                  if (_detail != null)
                    Text(
                      _detail!.runtimeFormatted,
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _buildInfoBody(),
      ],
    );
  }

  Widget _buildInfoBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_detail != null && _detail!.genres.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _detail!.genres.map((g) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceHigh,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.outlineVariant.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    g.name,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 11),
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.star, color: AppTheme.goldColor, size: 20),
              const SizedBox(width: 6),
              Text(
                widget.movie.voteAverage.toStringAsFixed(1),
                style: const TextStyle(
                    color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(' / 10', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppTheme.redGradient,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(color: AppTheme.accentColor.withValues(alpha: 0.3), blurRadius: 12),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: _openTrailer,
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.play_arrow, color: Colors.white, size: 20),
                            const SizedBox(width: 6),
                            Text(AppStrings.t('home.watchTrailer'),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _toggleFavorite,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
                  ),
                  child: Icon(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: AppTheme.accentColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
                ),
                child: const Icon(Icons.share, color: Colors.white),
              ),
            ],
          ),
        ],
    );
  }

  Widget _buildSynopsis() {
    final overview = _detail?.overview.isNotEmpty == true
        ? _detail!.overview
        : widget.movie.overview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.t('detail.synopsis'),
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          overview.isNotEmpty ? overview : AppStrings.t('home.noOverview'),
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildCast() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            AppStrings.t('detail.cast'),
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _cast.take(10).length,
            itemBuilder: (_, i) {
              final c = _cast[i];
              return Container(
                width: 90,
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: MoviePosterImage(
                        imageUrl: c.profileUrl,
                        width: 64,
                        height: 64,
                        errorChild: const Icon(Icons.person, color: AppTheme.textSecondary),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: AppTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      c.character,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSimilar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            AppStrings.t('detail.similarMovies'),
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 290,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _similar.take(10).length,
            itemBuilder: (_, i) {
              final movie = _similar[i];
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => DetailScreen(movie: movie)),
                    );
                  },
                  child: SizedBox(
                    width: 150,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: MoviePosterImage(
                            imageUrl: movie.posterUrl,
                            width: 150,
                            height: 150,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          movie.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star, color: AppTheme.goldColor, size: 12),
                            const SizedBox(width: 3),
                            Text(
                              movie.voteAverage.toStringAsFixed(1),
                              style: const TextStyle(
                                  color: AppTheme.goldColor, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          movie.overview.isNotEmpty
                              ? movie.overview
                              : AppStrings.t('home.noOverview'),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 11, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
