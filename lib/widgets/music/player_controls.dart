import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class PlayerControls extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final bool hasTrack;
  final bool isShuffle;
  final LoopMode loopMode;
  final VoidCallback onTogglePlayback;
  final VoidCallback onPlayNext;
  final VoidCallback onPlayPrevious;
  final VoidCallback onToggleShuffle;
  final VoidCallback onToggleRepeat;
  final VoidCallback onOpenQueue;

  const PlayerControls({
    super.key,
    required this.audioPlayer,
    required this.hasTrack,
    required this.isShuffle,
    required this.loopMode,
    required this.onTogglePlayback,
    required this.onPlayNext,
    required this.onPlayPrevious,
    required this.onToggleShuffle,
    required this.onToggleRepeat,
    required this.onOpenQueue,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PlayerState>(
      stream: audioPlayer.playerStateStream,
      builder: (context, snapshot) {
        final isPlaying = snapshot.data?.playing ?? false;

        IconData repeatIcon = Icons.repeat;
        Color repeatColor = const Color(0xFF52525B);
        if (loopMode == LoopMode.all) {
          repeatColor = const Color(0xFFF43F5E);
        } else if (loopMode == LoopMode.one) {
          repeatIcon = Icons.repeat_one;
          repeatColor = const Color(0xFFF43F5E);
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: Icon(Icons.shuffle, color: isShuffle ? const Color(0xFFF43F5E) : const Color(0xFF52525B)),
              onPressed: hasTrack ? onToggleShuffle : null,
            ),
            IconButton(
              icon: Icon(Icons.skip_previous, size: 36, color: hasTrack ? Colors.white : const Color(0xFF52525B)),
              onPressed: hasTrack ? onPlayPrevious : null,
            ),
            GestureDetector(
              onTap: onTogglePlayback,
              child: Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isPlaying ? const Color(0xFF27272A) : const Color(0xFFE11D48),
                  boxShadow: isPlaying ? [] : [const BoxShadow(color: Color.fromRGBO(225, 29, 72, 0.4), blurRadius: 10)],
                ),
                child: Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 40),
              ),
            ),
            IconButton(
              icon: Icon(Icons.skip_next, size: 36, color: hasTrack ? Colors.white : const Color(0xFF52525B)),
              onPressed: hasTrack ? onPlayNext : null,
            ),
            IconButton(
              icon: Icon(repeatIcon, color: repeatColor),
              onPressed: hasTrack ? onToggleRepeat : null,
            ),
            IconButton(
              icon: const Icon(Icons.queue_music, color: Colors.white),
              onPressed: onOpenQueue,
            ),
          ],
        );
      }
    );
  }
}