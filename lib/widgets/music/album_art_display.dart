import 'package:flutter/material.dart';

class AlbumArtDisplay extends StatelessWidget {
  final String? albumArtUrl;

  const AlbumArtDisplay({super.key, required this.albumArtUrl});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF18181B),
          borderRadius: BorderRadius.circular(40),
        ),
        clipBehavior: Clip.antiAlias,
        child: albumArtUrl != null && albumArtUrl!.isNotEmpty
            ? Image.network(albumArtUrl!, fit: BoxFit.cover)
            : const Center(child: Icon(Icons.music_note, size: 80, color: Color(0xFF3F3F46))),
      ),
    );
  }
}