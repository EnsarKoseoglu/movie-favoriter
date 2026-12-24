import 'dart:async';

import 'package:flutter/material.dart';

import 'movie.dart';
import 'movie_service.dart';

const _gold = Color(0xFFE9A83A);
const _muted = Color(0xFF9297A2);

const _translations = <String, Map<String, String>>{
  'tr': {
    'headline': 'Bu akşam ne izlesek?', 'subtitle': 'Sana iyi gelecek bir film bulalım.',
    'search': 'Film veya dizi ara', 'results': 'Arama sonuçları', 'discover': 'Keşfet', 'favorites': 'Favoriler',
    'list': 'Listem', 'seeAll': 'Hepsini gör  ›', 'all': 'Tümü', 'action': 'Aksiyon',
    'drama': 'Dram', 'scifi': 'Bilim Kurgu', 'crime': 'Suç', 'featured': 'HAFTANIN SEÇİMİ',
    'details': 'Detayları gör', 'emptyFavorites': 'Henüz favorin yok', 'emptySearch': 'Sonuç bulamadık',
    'emptyFavoritesHint': 'Beğendiğin yapımları kalp simgesine dokunarak burada biriktir.',
    'emptySearchHint': 'Daha kısa bir kelimeyle aramayı deneyebilirsin.', 'remove': 'Listemden çıkar',
    'add': 'Listeme ekle', 'about': 'Hakkında', 'movie': 'Film', 'tv': 'Dizi',
    'tmdbNotice': 'Bu ürün TMDB API kullanır; TMDB tarafından onaylanmamış veya sertifikalandırılmamıştır.',
  },
  'en': {
    'headline': 'What should we watch tonight?', 'subtitle': 'Find something you will love.',
    'search': 'Search movies or TV shows', 'results': 'Search results', 'discover': 'Discover', 'favorites': 'Favorites',
    'list': 'My List', 'seeAll': 'See all  ›', 'all': 'All', 'action': 'Action',
    'drama': 'Drama', 'scifi': 'Sci-Fi', 'crime': 'Crime', 'featured': 'PICK OF THE WEEK',
    'details': 'View details', 'emptyFavorites': 'No favorites yet', 'emptySearch': 'No results found',
    'emptyFavoritesHint': 'Tap the heart on a title to save it here.',
    'emptySearchHint': 'Try searching with a shorter term.', 'remove': 'Remove from list',
    'add': 'Add to my list', 'about': 'About', 'movie': 'Movie', 'tv': 'TV show',
    'tmdbNotice': 'This product uses the TMDB API but is not endorsed or certified by TMDB.',
  },
  'de': {
    'headline': 'Was schauen wir heute Abend?', 'subtitle': 'Finde etwas, das dir gefällt.',
    'search': 'Filme oder Serien suchen', 'results': 'Suchergebnisse', 'discover': 'Entdecken', 'favorites': 'Favoriten',
    'list': 'Meine Liste', 'seeAll': 'Alle ansehen  ›', 'all': 'Alle', 'action': 'Action',
    'drama': 'Drama', 'scifi': 'Science-Fiction', 'crime': 'Krimi', 'featured': 'TIPP DER WOCHE',
    'details': 'Details ansehen', 'emptyFavorites': 'Noch keine Favoriten', 'emptySearch': 'Keine Ergebnisse',
    'emptyFavoritesHint': 'Tippe auf das Herz, um einen Titel hier zu speichern.',
    'emptySearchHint': 'Versuche einen kürzeren Suchbegriff.', 'remove': 'Aus Liste entfernen',
    'add': 'Zur Liste hinzufügen', 'about': 'Über', 'movie': 'Film', 'tv': 'Serie',
    'tmdbNotice': 'Dieses Produkt verwendet die TMDB-API, wird jedoch nicht von TMDB unterstützt oder zertifiziert.',
  },
};

const _genreIds = <int, List<int>>{
  1: [28, 10759],
  2: [18],
  3: [878, 10765],
  4: [80],
};

class MovieHome extends StatefulWidget {
  const MovieHome({
    super.key,
    required this.service,
    required this.favorites,
    required this.savedMovies,
    required this.onToggleFavorite,
  });
  final MovieService service;
  final Set<String> favorites;
  final List<Movie> savedMovies;
  final ValueChanged<Movie> onToggleFavorite;

  @override
  State<MovieHome> createState() => _MovieHomeState();
}

class _MovieHomeState extends State<MovieHome> {
  int _tab = 0;
  int _filter = 0;
  String _language = 'tr';
  String _query = '';
  List<Movie> _movies = demoMovies;
  bool _loading = false;
  Timer? _debounce;
  int _requestId = 0;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh([String query = '']) async {
    final requestId = ++_requestId;
    setState(() => _loading = true);
    final result = await widget.service.search(query, language: _apiLanguage);
    if (!mounted) return;
    if (requestId != _requestId) return;
    setState(() {
      _movies = result;
      _loading = false;
    });
  }

  String get _apiLanguage => switch (_language) {
    'en' => 'en-US',
    'de' => 'de-DE',
    _ => 'tr-TR',
  };

  String _t(String key) => _translations[_language]![key]!;

  String _mediaLabel(Movie movie) => _t(movie.mediaType == 'tv' ? 'tv' : 'movie');

  String _genreLabel(Movie movie) {
    if (movie.genreIds.any(_genreIds[1]!.contains)) return _t('action');
    if (movie.genreIds.any(_genreIds[2]!.contains)) return _t('drama');
    if (movie.genreIds.any(_genreIds[3]!.contains)) return _t('scifi');
    if (movie.genreIds.any(_genreIds[4]!.contains)) return _t('crime');
    return movie.genre;
  }

  void _showAll() {
    _searchController.clear();
    setState(() {
      _query = '';
      _filter = 0;
    });
    _refresh();
  }

  void _setLanguage(String language) {
    setState(() => _language = language);
    _refresh(_query);
  }

  void _onSearch(String value) {
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _refresh(value));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isFavorites = _tab == 1;
    final visible = isFavorites
        ? widget.savedMovies
        : _movies
              .where(
                (m) =>
                    _filter == 0 ||
                    m.genreIds.any(_genreIds[_filter]!.contains),
              )
              .toList();
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 17, 22, 0),
                child: _topBar(),
              ),
            ),
            if (!isFavorites) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                  child: _headline(),
                ),
              ),
            ],
            if (!isFavorites && _query.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 17, 22, 0),
                  child: _featured(
                    _movies.firstWhere(
                      (m) => m.isFeatured,
                      orElse: () => demoMovies.first,
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 25, 22, 14),
                child: _sectionHeading(
                  isFavorites
                      ? _t('list')
                      : (_query.isEmpty ? _t('discover') : _t('results')),
                  isFavorites
                      ? '${visible.length}'
                      : (_query.isEmpty ? _t('seeAll') : '${visible.length}'),
                  onAction: !isFavorites && _query.isEmpty ? _showAll : null,
                ),
              ),
            ),
            if (!isFavorites) SliverToBoxAdapter(child: _filters()),
            if (_loading && _movies.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: _gold)),
              )
            else if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _empty(isFavorites),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 5, 22, 28),
                sliver: SliverGrid.builder(
                  itemCount: visible.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 17,
                    crossAxisSpacing: 13,
                    childAspectRatio: .63,
                  ),
                  itemBuilder: (context, index) => MovieTile(
                    movie: visible[index],
                    isFavorite: widget.favorites.contains(visible[index].favoriteKey),
                    mediaLabel: _mediaLabel(visible[index]),
                    genreLabel: _genreLabel(visible[index]),
                    onFavorite: () => widget.onToggleFavorite(visible[index]),
                    onTap: () => _showDetails(visible[index]),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
                child: Text(
                  _t('tmdbNotice'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _muted, fontSize: 10),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _bottomNav(),
    );
  }

  Widget _topBar() => Row(
    children: [
      Container(
        width: 39,
        height: 39,
        decoration: BoxDecoration(
          color: _gold.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Icon(Icons.local_movies_rounded, color: _gold, size: 22),
      ),
      const SizedBox(width: 10),
      const Text(
        'Perde',
        style: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w800,
          letterSpacing: -.8,
        ),
      ),
      const Spacer(),
      PopupMenuButton<String>(
        initialValue: _language,
        onSelected: _setLanguage,
        tooltip: 'Language / Sprache / Dil',
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'tr', child: Text('Türkçe')),
          PopupMenuItem(value: 'en', child: Text('English')),
          PopupMenuItem(value: 'de', child: Text('Deutsch')),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF252932),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _language.toUpperCase(),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ],
  );

  Widget _headline() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        _t('headline'),
        style: const TextStyle(
          fontSize: 27,
          height: 1.16,
          fontWeight: FontWeight.w700,
          letterSpacing: -.65,
        ),
      ),
      const SizedBox(height: 7),
      Text(
        _t('subtitle'),
        style: const TextStyle(color: _muted, fontSize: 14),
      ),
      const SizedBox(height: 17),
      Container(
        height: 49,
        decoration: BoxDecoration(
          color: const Color(0xFF171A20),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withValues(alpha: .045)),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: _onSearch,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: _t('search'),
            hintStyle: const TextStyle(color: Color(0xFF727783), fontSize: 14),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: _muted,
              size: 21,
            ),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _searchController.clear();
                      _onSearch('');
                    },
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.only(top: 14),
          ),
        ),
      ),
    ],
  );

  Widget _featured(Movie movie) => GestureDetector(
    onTap: () => _showDetails(movie),
    child: Container(
      height: 204,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF242932),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _networkImage(
            movie.backdrop.isNotEmpty ? movie.backdrop : movie.poster,
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [
                  Colors.black.withValues(alpha: .05),
                  Colors.black.withValues(alpha: .88),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withValues(alpha: .55)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _gold,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    _t('featured'),
                    style: const TextStyle(
                      color: Color(0xFF17130C),
                      fontSize: 9,
                      letterSpacing: .7,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${movie.year}  ·  ${_mediaLabel(movie)}  ·  ${_genreLabel(movie)}  ·  ★ ${movie.rating.toStringAsFixed(1)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.black,
                            size: 17,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            _t('details'),
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 9),
                    _roundButton(
                      widget.favorites.contains(movie.favoriteKey)
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      () => widget.onToggleFavorite(movie),
                      selected: widget.favorites.contains(movie.favoriteKey),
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

  Widget _sectionHeading(
    String title,
    String action, {
    VoidCallback? onAction,
  }) => Row(
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -.3,
        ),
      ),
      const Spacer(),
      if (onAction != null)
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(foregroundColor: _muted),
          child: Text(action, style: const TextStyle(fontSize: 12)),
        )
      else
        Text(action, style: const TextStyle(color: _muted, fontSize: 12)),
    ],
  );

  Widget _filters() => SizedBox(
    height: 40,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      scrollDirection: Axis.horizontal,
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (context, i) {
        final labels = [
          _t('all'), _t('action'), _t('drama'), _t('scifi'), _t('crime'),
        ];
        final active = i == _filter;
        return GestureDetector(
            onTap: () => setState(() => _filter = i),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: BoxDecoration(
              color: active ? _gold : const Color(0xFF171A20),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              labels[i],
              style: TextStyle(
                color: active ? const Color(0xFF17130C) : Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _empty(bool favorites) => Center(
    child: Padding(
      padding: const EdgeInsets.all(36),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            favorites
                ? Icons.favorite_border_rounded
                : Icons.movie_filter_outlined,
            size: 43,
            color: Colors.white24,
          ),
          const SizedBox(height: 13),
          Text(
            favorites ? _t('emptyFavorites') : _t('emptySearch'),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: 6),
          Text(
            favorites ? _t('emptyFavoritesHint') : _t('emptySearchHint'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, height: 1.4, fontSize: 13),
          ),
        ],
      ),
    ),
  );

  Widget _bottomNav() => NavigationBar(
    height: 66,
    backgroundColor: const Color(0xFF101217),
    indicatorColor: _gold.withValues(alpha: .15),
    selectedIndex: _tab,
    onDestinationSelected: (index) {
      setState(() => _tab = index);
      if (index == 0 && _movies.isEmpty) _refresh();
    },
    destinations: [
      NavigationDestination(
        icon: const Icon(Icons.explore_outlined),
        selectedIcon: const Icon(Icons.explore_rounded, color: _gold),
        label: _t('discover'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.favorite_border_rounded),
        selectedIcon: const Icon(Icons.favorite_rounded, color: _gold),
        label: _t('favorites'),
      ),
    ],
  );

  Widget _roundButton(
    IconData icon,
    VoidCallback onTap, {
    bool selected = false,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(30),
    child: Container(
      width: 35,
      height: 35,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: .43),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: .17)),
      ),
      child: Icon(
        icon,
        size: 17,
        color: selected ? const Color(0xFFFF647C) : Colors.white,
      ),
    ),
  );

  void _showDetails(Movie movie) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF171A20),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 37,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 100,
                    height: 145,
                    child: _networkImage(movie.poster, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        '${movie.year}  ·  ${_mediaLabel(movie)}  ·  ${_genreLabel(movie)}',
                        style: const TextStyle(color: _muted),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: _gold,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            movie.rating.toStringAsFixed(1),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const Text(' / 10', style: TextStyle(color: _muted)),
                        ],
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        height: 40,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: _gold,
                            foregroundColor: const Color(0xFF17130C),
                          ),
                          onPressed: () {
                            widget.onToggleFavorite(movie);
                            Navigator.pop(context);
                          },
                          icon: Icon(
                            widget.favorites.contains(movie.favoriteKey)
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 17,
                          ),
                          label: Text(
                            widget.favorites.contains(movie.favoriteKey)
                                ? _t('remove')
                                : _t('add'),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              '${_mediaLabel(movie)} · ${_t('about')}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              movie.overview,
              style: const TextStyle(
                color: Color(0xFFB5B8C0),
                height: 1.55,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class MovieTile extends StatelessWidget {
  const MovieTile({
    super.key,
    required this.movie,
    required this.isFavorite,
    required this.onFavorite,
    required this.onTap,
    required this.mediaLabel,
    required this.genreLabel,
  });
  final Movie movie;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;
  final String mediaLabel;
  final String genreLabel;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: _networkImage(movie.poster, fit: BoxFit.cover),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: InkWell(
                  onTap: onFavorite,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 31,
                    height: 31,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: .58),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 16,
                      color: isFavorite
                          ? const Color(0xFFFF647C)
                          : Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .72),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 13, color: _gold),
                      const SizedBox(width: 3),
                      Text(
                        movie.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          movie.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 3),
        Text(
          '${movie.year}  ·  $mediaLabel  ·  $genreLabel',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: _muted, fontSize: 10.5),
        ),
      ],
    ),
  );
}

Widget _networkImage(String url, {required BoxFit fit}) => Image.network(
  url,
  fit: fit,
  errorBuilder: (_, __, ___) => Container(
    color: const Color(0xFF22262E),
    child: const Center(
      child: Icon(Icons.local_movies_rounded, color: Colors.white24, size: 36),
    ),
  ),
);
