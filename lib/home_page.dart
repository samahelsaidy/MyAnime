import 'dart:async';

import 'package:flutter/material.dart';

import 'anime.dart';
import 'anime_card.dart';
import 'anime_service.dart';
import 'api_exception.dart';
import 'app_drawer.dart';
import 'favourites_service.dart';
import 'message_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  final List<Anime> _animes = [];

  // Home keeps ITS OWN COPY of the favourite ids, loaded once in initState.
  // This is exactly what Part C is about.
  Set<String> _favIds = {};

  bool _loading = true; // any request in progress
  bool _loadingMore = false; // page 2+ in progress (bottom indicator)
  bool _hasNext = true; // false when the response had no links.next
  int _offset = 0;
  int _requestId = 0; // ignore answers of old requests (e.g. old search)
  String? _error; // full-page error (only when the list is empty)
  String _query = '';
  String? _status; // null = all, 'upcoming', 'current'

  @override
  void initState() {
    super.initState();
    debugPrint('Home: initState');
    _favIds = FavouritesService.getIds();
    _scroll.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Used by the Test 2 fix (see README, Part C question 4).
  void reloadFavs() {
    if (!mounted) return;
    setState(() => _favIds = FavouritesService.getIds());
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels + 200 >= position.maxScrollExtent) {
      _load(); // guarded: no double requests, stops at the end
    }
  }

  /// reset = true  -> load the first page (start, refresh, new search)
  /// reset = false -> load the next page
  Future<void> _load({bool reset = false}) async {
    // A5: while a page is loading, do NOT send another request.
    // A5: no links.next -> no more pages.
    if (!reset && (_loading || !_hasNext)) return;

    final requestId = ++_requestId;
    final offset = reset ? 0 : _offset;

    setState(() {
      _loading = true;
      _loadingMore = !reset;
      if (_animes.isEmpty) _error = null;
    });

    try {
      final page = await AnimeService.getAnimePage(
        offset: offset,
        search: _query,
        status: _status,
      );
      if (!mounted || requestId != _requestId) return;

      setState(() {
        if (reset) _animes.clear();
        _animes.addAll(page.items);
        _offset = offset + AnimeService.pageSize;
        _hasNext = page.hasNext;
        _error = null;
        _loading = false;
        _loadingMore = false;
      });
    } on ApiException catch (e) {
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _loading = false;
        _loadingMore = false;
        // Empty list -> full page message + Retry.
        // Otherwise (page 2+ or refresh failed) -> SnackBar; scrolling retries.
        if (_animes.isEmpty) _error = e.message;
      });
      if (_animes.isNotEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  /// New search or new filter: clear the list and start again from page 1.
  void _applyFilters() {
    _debounce?.cancel();
    setState(() {
      _animes.clear();
      _error = null;
      _hasNext = true;
    });
    _load(reset: true);
  }

  void _onSearchChanged(String text) {
    setState(() {}); // shows or hides the clear button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final query = text.trim();
      if (query == _query) return;
      _query = query;
      _applyFilters();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    if (_query.isEmpty) {
      setState(() {});
      return;
    }
    _query = ''; // clearing the search brings back the full list
    _applyFilters();
  }

  Future<void> _toggleFav(Anime anime) async {
    final ids = await FavouritesService.toggle(anime.id);
    if (!mounted) return;
    setState(() => _favIds = ids);
  }

  Widget _buildBody() {
    if (_animes.isEmpty) {
      if (_loading) {
        return const MessageView(text: 'Loading ...');
      }
      if (_error != null) {
        return MessageView(
          text: _error!,
          onRetry: () => _load(reset: true),
        );
      }
      return MessageView(
        text: _query.isEmpty ? 'No anime found' : 'No results for "$_query"',
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(8),
            sliver: SliverGrid(
              gridDelegate: animeGridDelegate,
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final anime = _animes[index];
                  return AnimeCard(
                    anime: anime,
                    isFavourite: _favIds.contains(anime.id),
                    onFavouritePressed: () => _toggleFav(anime),
                  );
                },
                childCount: _animes.length,
              ),
            ),
          ),
          if (_loadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyAnime'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter by status',
            onSelected: (value) {
              _status = value == 'all' ? null : value;
              _applyFilters();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'all', child: Text('All anime')),
              PopupMenuItem(value: 'upcoming', child: Text('Upcoming')),
              PopupMenuItem(value: 'current', child: Text('Airing now')),
            ],
          ),
        ],
      ),
      // PART C FIX for Test 2: pass `onReturn: _reloadFavs` to the drawer.
      drawer: const AppDrawer(
        currentRoute: '/home',
        // onReturn: _reloadFavs,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: _onSearchChanged,
              onSubmitted: (text) {
                _query = text.trim();
                _applyFilters();
              },
              decoration: InputDecoration(
                hintText: 'Search anime',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      ),
              ),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
