import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/music_track.dart';
import '../repository/music_provider.dart';
import '../services/music_api_service.dart';
import '../widgets/mini_music_player.dart';

class MusicSearchPage extends StatefulWidget {
  final bool embedded;

  const MusicSearchPage({super.key, this.embedded = false});

  @override
  State<MusicSearchPage> createState() => _MusicSearchPageState();
}

class _MusicSearchPageState extends State<MusicSearchPage> {
  static const _gold = Color(0xffffb000);
  final _controller = TextEditingController();
  Timer? _timer;
  List<MusicTrack> _results = [];
  bool _loading = false;

  static const _categories = [
    'Hip-Hop',
    'Love',
    'Best of the Year',
    'Afrosounds',
    'Party',
    'Sad',
    'Latin',
    'Summer',
    'Gym',
    'Caribbean',
    'Faded',
    'Chill',
  ];

  void _search(String query) {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 350), () async {
      if (query.trim().length < 2) {
        if (mounted) setState(() => _results = []);
        return;
      }
      setState(() => _loading = true);
      try {
        final result = await MusicApiService().search(query.trim());
        if (mounted) setState(() => _results = result);
      } catch (_) {
        if (mounted) setState(() => _results = []);
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searching = _controller.text.trim().isNotEmpty;
    final content = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
          child: TextField(
            controller: _controller,
            onChanged: (value) {
              setState(() {});
              _search(value);
            },
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xff1c1c1c),
              hintText: 'Search songs, artists, albums, playlists...',
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: const Icon(Icons.search, color: Colors.white70),
              suffixIcon: _controller.text.isEmpty
                  ? const Icon(Icons.mic_none_rounded, color: Colors.white54)
                  : IconButton(
                      onPressed: () {
                        _controller.clear();
                        setState(() => _results = []);
                      },
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xffffb000)),
                )
              : searching
                  ? _resultList(context)
                  : _browseGrid(),
        ),
      ],
    );
    if (widget.embedded) return content;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: content),
            const MiniMusicPlayer(),
          ],
        ),
      ),
    );
  }

  Widget _browseGrid() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              _SearchChip(label: 'All', selected: true),
              _SearchChip(label: 'Genres'),
              _SearchChip(label: 'Moods'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 9,
            mainAxisSpacing: 9,
            childAspectRatio: .92,
          ),
          itemBuilder: (context, index) {
            final title = _categories[index];
            return InkWell(
              onTap: () {
                _controller.text = title;
                setState(() {});
                _search(title);
              },
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.primaries[index % Colors.primaries.length].shade700,
                      Colors.black87,
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _resultList(BuildContext context) {
    if (_results.isEmpty) {
      return const Center(
        child: Text('No music found', style: TextStyle(color: Colors.white54)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final track = _results[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: _art(track.artworkUrl),
          title: Text(
            track.title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            track.artistName,
            style: const TextStyle(color: Colors.white54),
          ),
          trailing: const Icon(Icons.more_vert, color: Colors.white70),
          onTap: () => context.read<MusicProvider>().play(track, from: _results),
        );
      },
    );
  }

  Widget _art(String url) {
    final fallback = Container(
      width: 52,
      height: 52,
      color: const Color(0xff222222),
      child: const Icon(Icons.music_note, color: Colors.white54),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: url.isEmpty
          ? fallback
          : Image.network(
              url,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}

class _SearchChip extends StatelessWidget {
  final String label;
  final bool selected;
  const _SearchChip({required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? _MusicSearchPageState._gold : const Color(0xff161616),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.black : Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
