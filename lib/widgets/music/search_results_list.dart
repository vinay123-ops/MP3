import 'package:flutter/material.dart';

class SearchResultsList extends StatelessWidget {
  final ScrollController scrollController;
  final List<dynamic> searchResults;
  final bool hasMore;
  final Function(Map<String, dynamic>) onPlayTrack;
  final String Function(dynamic) getArtistName;

  const SearchResultsList({
    super.key,
    required this.scrollController,
    required this.searchResults,
    required this.hasMore,
    required this.onPlayTrack,
    required this.getArtistName,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: searchResults.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == searchResults.length) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator(color: Color(0xFFF43F5E))),
          );
        }
        
        final track = searchResults[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            tileColor: const Color(0xFF18181B),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8), 
              child: Image.network(track['albumArt'] ?? '', width: 50, height: 50, fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 50, height: 50, color: const Color(0xFF27272A),
                  child: const Icon(Icons.music_note, color: Color(0xFF52525B)),
                ),
              )
            ),
            title: Text(track['title'] ?? 'Unknown', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 1),
            subtitle: Text(getArtistName(track['artist']), style: const TextStyle(color: Color(0xFF71717A)), maxLines: 1),
            trailing: IconButton(
              icon: const Icon(Icons.play_circle_fill, color: Color(0xFFF43F5E), size: 36),
              onPressed: () => onPlayTrack(track),
            ),
          ),
        );
      },
    );
  }
}