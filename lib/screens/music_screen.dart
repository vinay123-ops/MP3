import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart'; 
import 'dart:async';

import '../../services/api_service.dart';
import '../../services/audio_manager.dart';
import '../../services/local_data_service.dart'; 
import '../../widgets/sleek_search_bar.dart';
import '../../widgets/vault_sheet.dart';
import '../../widgets/music/add_to_playlist_sheet.dart'; // IMPORT FOR PLAYLIST SHEET

import '../../widgets/music/album_art_display.dart';
import '../../widgets/music/track_info_header.dart';
import '../../widgets/music/progress_bar.dart';
import '../../widgets/music/player_controls.dart';
import '../../widgets/music/search_results_list.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  final AudioManager _audioManager = AudioManager.instance;
  
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isSearching = false;
  bool _showPlayer = true;
  Timer? _debounce;

  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        if (!_isLoadingMore && _hasMore && !_isSearching) _loadMoreSongs();
      }
    });
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      setState(() { _searchResults = []; _showPlayer = true; _currentPage = 1; _hasMore = true; });
      return;
    }
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => _searchSongs(query));
  }

  Future<void> _searchSongs(String query) async {
    setState(() { _isSearching = true; _currentPage = 1; _hasMore = true; });
    try {
      final data = await ApiService.searchSongs(query, 1);
      setState(() {
        _searchResults = data['data'] ?? [];
        _hasMore = data['hasMore'] ?? false;
        _showPlayer = false;
      });
    } finally {
      setState(() => _isSearching = false);
    }
  }

  Future<void> _loadMoreSongs() async {
    if (!_hasMore || _isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    try {
      _currentPage++;
      final data = await ApiService.searchSongs(_searchController.text, _currentPage);
      setState(() {
        _searchResults.addAll(data['data'] ?? []);
        _hasMore = data['hasMore'] ?? false;
      });
    } finally {
      setState(() => _isLoadingMore = false);
    }
  }

  // --- BOTTOM SHEETS ---
  void _openVault() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VaultSheet(
        onPlayTrack: (track) {
          _audioManager.clearQueue();
          _audioManager.loadAndPlayTrack(track);
          setState(() => _showPlayer = true);
        },
      ),
    );
  }

  void _openAddToPlaylistSheet(Map<String, dynamic> track) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddToPlaylistSheet(currentTrack: track),
    );
  }

  void _openQueueSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF18181B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => ValueListenableBuilder<List<dynamic>>(
        valueListenable: _audioManager.queue,
        builder: (context, queue, child) {
          return Container(
            padding: const EdgeInsets.all(20),
            height: MediaQuery.of(context).size.height * 0.6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFF3F3F46), borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                const Row(
                  children: [
                    Icon(Icons.queue_music, color: Color(0xFFF43F5E)),
                    SizedBox(width: 12),
                    Text("Up Next", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: queue.isEmpty
                      ? const Center(child: Text("Queue is empty.\nLet the mood engine pick the next vibe ✨", textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF71717A), fontSize: 16)))
                      : ListView.builder(
                          itemCount: queue.length,
                          itemBuilder: (context, index) {
                            final track = queue[index];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(vertical: 8),
                              leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(track['albumArt'] ?? '', width: 50, height: 50, fit: BoxFit.cover)),
                              title: Text(track['title'] ?? 'Unknown', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 1),
                              subtitle: Text(track['artist'] ?? 'Unknown', style: const TextStyle(color: Color(0xFF71717A)), maxLines: 1),
                              trailing: const Icon(Icons.drag_handle, color: Color(0xFF3F3F46)),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  Future<void> _showLyrics(String songId) async {
    final lyrics = await ApiService.getLyrics(songId);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF18181B).withOpacity(0.95),
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFF3F3F46), borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              const Text("Lyrics", style: TextStyle(color: Color(0xFFF43F5E), fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
              const SizedBox(height: 24),
              Text(lyrics, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18, height: 1.8)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      // Cleaned up the Stack entirely since FloatingHearts is gone
      body: SafeArea(
        child: Column(
          children: [
            SleekSearchBar(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onTap: () { if (_searchResults.isNotEmpty) setState(() => _showPlayer = false); },
              onVaultTap: _openVault,
              isSearching: _isSearching,
            ),
            Expanded(
              child: !_showPlayer && _searchResults.isNotEmpty 
                  ? SearchResultsList(
                      scrollController: _scrollController,
                      searchResults: _searchResults,
                      hasMore: _hasMore,
                      onPlayTrack: (track) {
                        _audioManager.clearQueue();
                        _audioManager.loadAndPlayTrack(track);
                        setState(() => _showPlayer = true);
                      },
                      getArtistName: (artist) => artist is String ? artist : 'Unknown Artist',
                    )
                  : _buildPlayer(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayer() {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: _audioManager.currentTrack,
      builder: (context, currentTrack, child) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.keyboard_arrow_down, color: _searchResults.isNotEmpty ? Colors.white : const Color(0xFF52525B)),
                  onPressed: () { if (_searchResults.isNotEmpty) setState(() => _showPlayer = false); },
                ),
              ),
              const SizedBox(height: 20),
              
              AlbumArtDisplay(albumArtUrl: currentTrack?['albumArt']),
              const SizedBox(height: 30),

              TrackInfoHeader(
                title: currentTrack?['title'] ?? 'No track selected',
                artist: currentTrack != null ? currentTrack['artist'] : 'Use the search bar above',
                hasTrack: currentTrack != null,
                onShowLyrics: () => _showLyrics(currentTrack!['id'].toString()),
                onSaveVault: () async {
                  if (currentTrack != null) {
                    final isAdded = await LocalDataService.toggleFavorite(currentTrack);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(isAdded ? 'Added to Local Vault ✨' : 'Removed from Vault'), 
                        backgroundColor: const Color(0xFF18181B),
                        duration: const Duration(seconds: 1),
                      ));
                    }
                  }
                },
                // Triggering the Playlist Sheet
                onAddToPlaylist: () {
                  if (currentTrack != null) {
                    _openAddToPlaylistSheet(currentTrack);
                  }
                },
              ),
              const SizedBox(height: 20),

              ProgressBar(audioPlayer: _audioManager.player, onSeek: _audioManager.seek),
              const SizedBox(height: 10),

              ValueListenableBuilder<bool>(
                valueListenable: _audioManager.isShuffle,
                builder: (context, isShuffle, child) => ValueListenableBuilder<LoopMode>(
                  valueListenable: _audioManager.loopMode,
                  builder: (context, loopMode, child) => PlayerControls(
                    audioPlayer: _audioManager.player,
                    hasTrack: currentTrack != null,
                    isShuffle: isShuffle,
                    loopMode: loopMode,
                    onTogglePlayback: _audioManager.togglePlayback,
                    onPlayNext: _audioManager.playNext,
                    onPlayPrevious: _audioManager.playPrevious,
                    onToggleShuffle: _audioManager.toggleShuffle,
                    onToggleRepeat: _audioManager.toggleRepeat,
                    onOpenQueue: _openQueueSheet,
                  )
                )
              ),
            ],
          ),
        );
      }
    );
  }
}