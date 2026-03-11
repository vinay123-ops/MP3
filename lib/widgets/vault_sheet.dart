import 'package:flutter/material.dart';
import '../services/local_data_service.dart'; // IMPORT LOCAL DB

class VaultSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onPlayTrack;

  const VaultSheet({super.key, required this.onPlayTrack});

  @override
  State<VaultSheet> createState() => _VaultSheetState();
}

class _VaultSheetState extends State<VaultSheet> {
  List<dynamic> _playlists = [];
  bool _isLoading = true;
  Map<String, dynamic>? _selectedPlaylist;

  @override
  void initState() {
    super.initState();
    _fetchPlaylists();
  }

  void _fetchPlaylists() {
    setState(() => _isLoading = true);
    
    // Fetch directly from local storage
    final favorites = LocalDataService.getFavorites();
    final playlists = LocalDataService.getPlaylists();
    
    setState(() {
      _playlists = [
        {
          '_id': 'vault_main',
          'name': 'My Favorites',
          'createdBy': 'Me',
          'songs': favorites,
          'coverImage': favorites.isNotEmpty ? favorites[0]['albumArt'] : null,
        },
        ...playlists 
      ];
      _isLoading = false;
    });
  }

  Future<void> _deletePlaylist(String id) async {
    if (id == 'vault_main') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Cannot delete the main Favorites vault."), backgroundColor: Color(0xFF18181B)));
      return;
    }
    await LocalDataService.deletePlaylist(id);
    setState(() => _selectedPlaylist = null);
    _fetchPlaylists();
  }

  Future<void> _removeSong(String songId) async {
    if (_selectedPlaylist == null) return;
    
    if (_selectedPlaylist!['_id'] == 'vault_main') {
      final songToRemove = _selectedPlaylist!['songs'].firstWhere((s) => (s['songId'] ?? s['id'] ?? s['_id']) == songId, orElse: () => null);
      if (songToRemove != null) {
        // Toggle will remove it if it already exists
        await LocalDataService.toggleFavorite(songToRemove);
        setState(() => _selectedPlaylist!['songs'].removeWhere((s) => (s['songId'] ?? s['id'] ?? s['_id']) == songId));
        _fetchPlaylists(); // Refresh main list to update track counts
      }
    } else {
      final success = await LocalDataService.removeSongFromPlaylist(_selectedPlaylist!['_id'], songId);
      if (success) {
        setState(() => _selectedPlaylist!['songs'].removeWhere((s) => (s['songId'] ?? s['id'] ?? s['_id']) == songId));
        _fetchPlaylists(); // Refresh main list to update track counts
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Color(0xFF09090B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFF3F3F46), borderRadius: BorderRadius.circular(2))),
          Expanded(child: _selectedPlaylist == null ? _buildPlaylistsView() : _buildSongsView()),
        ],
      ),
    );
  }

  Widget _buildPlaylistsView() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("The Vault", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1)),
          const Text("Your personal frequencies.", style: TextStyle(color: Color(0xFFFB7185), fontSize: 16)),
          const SizedBox(height: 24),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFF43F5E)))
                : _playlists.isEmpty
                    ? const Center(child: Text("The vault is empty.", style: TextStyle(color: Color(0xFF71717A))))
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.85),
                        itemCount: _playlists.length,
                        itemBuilder: (context, index) {
                          final playlist = _playlists[index];
                          final cover = playlist['coverImage'];
                          return GestureDetector(
                            onTap: () => setState(() => _selectedPlaylist = playlist),
                            child: Container(
                              decoration: BoxDecoration(
                                color: playlist['_id'] == 'vault_main' ? const Color.fromRGBO(136, 19, 55, 0.2) : const Color(0xFF18181B), 
                                borderRadius: BorderRadius.circular(16),
                                border: playlist['_id'] == 'vault_main' ? Border.all(color: const Color(0xFF881337), width: 1) : null,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                        image: cover != null && cover.isNotEmpty ? DecorationImage(image: NetworkImage(cover), fit: BoxFit.cover) : null,
                                      ),
                                      child: cover == null || cover.isNotEmpty == false ? const Center(child: Icon(Icons.music_note, color: Color(0xFF3F3F46), size: 40)) : null,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(playlist['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1),
                                        Text("${playlist['songs']?.length ?? 0} tracks", style: const TextStyle(color: Color(0xFF71717A), fontSize: 12)),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSongsView() {
    final songs = _selectedPlaylist!['songs'] as List<dynamic>? ?? [];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            children: [
              IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => setState(() => _selectedPlaylist = null)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_selectedPlaylist!['name'], style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold), maxLines: 1),
                    Text("Curated by ${_selectedPlaylist!['createdBy']}", style: const TextStyle(color: Color(0xFFF43F5E), fontSize: 12)),
                  ],
                ),
              ),
              if (_selectedPlaylist!['_id'] != 'vault_main') 
                IconButton(icon: const Icon(Icons.delete_outline, color: Color(0xFF71717A)), onPressed: () => _deletePlaylist(_selectedPlaylist!['_id']))
            ],
          ),
        ),
        const Divider(color: Color(0xFF27272A), height: 30),
        Expanded(
          child: songs.isEmpty
              ? const Center(child: Text("No tracks added yet.", style: TextStyle(color: Color(0xFF71717A))))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: songs.length,
                  itemBuilder: (context, index) {
                    final song = songs[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(song['albumArt'] ?? '', width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(width: 50, height: 50, color: const Color(0xFF27272A), child: const Icon(Icons.music_note, color: Color(0xFF52525B)))),
                      ),
                      title: Text(song['title'] ?? 'Unknown', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 1),
                      subtitle: Text(song['artist'] ?? 'Unknown Artist', style: const TextStyle(color: Color(0xFF71717A)), maxLines: 1),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF3F3F46)), onPressed: () => _removeSong(song['songId'] ?? song['id'] ?? song['_id'])),
                          IconButton(
                            icon: const Icon(Icons.play_circle_fill, color: Color(0xFFF43F5E), size: 36),
                            onPressed: () { widget.onPlayTrack(song); Navigator.pop(context); },
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}