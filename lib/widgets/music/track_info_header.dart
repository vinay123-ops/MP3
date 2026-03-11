import 'package:flutter/material.dart';

class TrackInfoHeader extends StatelessWidget {
  final String title;
  final String artist;
  final bool hasTrack;
  final VoidCallback onShowLyrics;
  final VoidCallback onSaveVault;
  final VoidCallback onAddToPlaylist; // NEW CALLBACK

  const TrackInfoHeader({
    super.key,
    required this.title,
    required this.artist,
    required this.hasTrack,
    required this.onShowLyrics,
    required this.onSaveVault,
    required this.onAddToPlaylist, // NEW CALLBACK
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(artist, style: const TextStyle(color: Color(0xFFFB7185), fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        if (hasTrack) Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.lyrics, color: Color(0xFFA1A1AA)), onPressed: onShowLyrics),
            // THE NEW ADD TO PLAYLIST BUTTON
            IconButton(icon: const Icon(Icons.playlist_add, color: Color(0xFFE11D48)), onPressed: onAddToPlaylist),
            IconButton(icon: const Icon(Icons.favorite_border, color: Color(0xFFF43F5E)), onPressed: onSaveVault),
          ],
        )
      ],
    );
  }
}