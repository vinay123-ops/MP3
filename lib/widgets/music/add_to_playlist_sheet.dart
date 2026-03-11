import 'package:flutter/material.dart';
import '../../services/local_data_service.dart'; // Fixed the path to go up two folders!

class AddToPlaylistSheet extends StatefulWidget {
  final Map<String, dynamic> currentTrack;
  const AddToPlaylistSheet({super.key, required this.currentTrack});

  @override
  State<AddToPlaylistSheet> createState() => _AddToPlaylistSheetState();
}

class _AddToPlaylistSheetState extends State<AddToPlaylistSheet> {
  List<dynamic> _playlists = [];
  bool _isLoading = true;
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchPlaylists();
  }

  void _fetchPlaylists() {
    setState(() => _isLoading = true);
    // Fetch directly from local storage
    final playlists = LocalDataService.getPlaylists();
    setState(() { 
      _playlists = playlists; 
      _isLoading = false; 
    });
  }

  Future<void> _createNewPlaylist() async {
    if (_nameController.text.isEmpty) return;
    await LocalDataService.createPlaylist(_nameController.text);
    _nameController.clear(); 
    _fetchPlaylists(); // Refresh the list
  }

  Future<void> _addToPlaylist(String playlistId) async {
    final success = await LocalDataService.addSongToPlaylist(playlistId, widget.currentTrack);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success ? 'Added to playlist ✨' : 'Already in playlist!'), 
        backgroundColor: const Color(0xFF18181B)
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(color: Color(0xFF09090B), borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFF3F3F46), borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 24),
          const Text("Save to Vibe", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "New playlist name...", hintStyle: const TextStyle(color: Color(0xFF52525B)),
                    filled: true, fillColor: const Color(0xFF18181B),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _createNewPlaylist,
                child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFE11D48), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.add, color: Colors.white)),
              )
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Color(0xFF27272A)),
          const SizedBox(height: 12),
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFF43F5E)))
              : _playlists.isEmpty
                ? const Center(child: Text("No playlists yet.\nCreate your first vibe above.", textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF71717A))))
                : ListView.builder(
                    itemCount: _playlists.length,
                    itemBuilder: (context, index) {
                      final playlist = _playlists[index];
                      final cover = playlist['coverImage'];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        leading: Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(color: const Color(0xFF18181B), borderRadius: BorderRadius.circular(8), image: cover != null && cover.isNotEmpty ? DecorationImage(image: NetworkImage(cover), fit: BoxFit.cover) : null),
                          child: cover == null || cover.isEmpty ? const Icon(Icons.queue_music, color: Color(0xFF52525B)) : null,
                        ),
                        title: Text(playlist['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        subtitle: Text("${playlist['songs']?.length ?? 0} tracks", style: const TextStyle(color: Color(0xFF71717A))),
                        trailing: const Icon(Icons.chevron_right, color: Color(0xFF3F3F46)),
                        onTap: () => _addToPlaylist(playlist['_id']),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}