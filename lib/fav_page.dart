import 'package:flutter/material.dart';

import 'anime.dart';
import 'anime_card.dart';
import 'anime_service.dart';
import 'api_exception.dart';
import 'app_drawer.dart';
import 'favourites_service.dart';
import 'message_view.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  List<Anime> _animes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    debugPrint('Fav: initState');
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final ids = FavouritesService.getIds().toList();
    if (ids.isEmpty) {
      setState(() {
        _animes = [];
        _loading = false;
      });
      return;
    }

    try {
      // ONE request for all favourites: GET /anime?filter[id]=1,5,11
      final data = await AnimeService.getAnimeByIds(ids);
      if (!mounted) return;
      setState(() {
        _animes = data;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  Future<void> _remove(Anime anime) async {
    await FavouritesService.toggle(anime.id);
    if (!mounted) return;
    // Gone from the list right away, no new request needed.
    setState(() => _animes.removeWhere((a) => a.id == anime.id));
  }

  Widget _buildBody() {
    if (_loading) return const MessageView(text: 'Loading ...');
    if (_error != null) return MessageView(text: _error!, onRetry: _load);
    if (_animes.isEmpty) return const MessageView(text: 'No favourites yet');

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: animeGridDelegate,
      itemCount: _animes.length,
      itemBuilder: (context, index) {
        final anime = _animes[index];
        return AnimeCard(
          anime: anime,
          isFavourite: true,
          onFavouritePressed: () => _remove(anime),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      drawer: const AppDrawer(currentRoute: '/fav'),
      body: _buildBody(),
    );
  }
}
