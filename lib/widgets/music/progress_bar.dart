import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class ProgressBar extends StatelessWidget {
  final AudioPlayer audioPlayer;
  final Function(int) onSeek;

  const ProgressBar({super.key, required this.audioPlayer, required this.onSeek});

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration>(
      stream: audioPlayer.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final duration = audioPlayer.duration ?? Duration.zero;

        final posStr = "${position.inMinutes}:${_twoDigits(position.inSeconds.remainder(60))}";
        final durStr = "-${(duration - position).inMinutes}:${_twoDigits((duration - position).inSeconds.remainder(60))}";

        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                activeTrackColor: const Color(0xFFF43F5E),
                inactiveTrackColor: const Color(0xFF27272A),
                thumbColor: const Color(0xFFF43F5E),
              ),
              child: Slider(
                value: position.inMilliseconds.toDouble().clamp(0, duration.inMilliseconds.toDouble()),
                max: duration.inMilliseconds > 0 ? duration.inMilliseconds.toDouble() : 1,
                onChanged: (val) => onSeek(val.toInt()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(posStr, style: const TextStyle(color: Color(0xFF71717A), fontSize: 12)),
                  Text(durStr, style: const TextStyle(color: Color(0xFF71717A), fontSize: 12)),
                ],
              ),
            ),
          ],
        );
      }
    );
  }
}