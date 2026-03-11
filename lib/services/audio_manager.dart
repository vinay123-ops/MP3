import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'dart:math';

import 'api_service.dart';

class AudioManager {
  static final AudioManager instance = AudioManager._internal();
  factory AudioManager() => instance;
  AudioManager._internal();

  final AudioPlayer player = AudioPlayer();
  final Random _random = Random();
  
  // State Notifiers
  final ValueNotifier<Map<String, dynamic>?> currentTrack = ValueNotifier(null);
  final ValueNotifier<List<dynamic>> queue = ValueNotifier([]);
  final ValueNotifier<bool> isShuffle = ValueNotifier(false);
  final ValueNotifier<LoopMode> loopMode = ValueNotifier(LoopMode.off);

  final List<Map<String, dynamic>> _history = [];

  void init() {
    _setupAudioListeners();
  }

  void _setupAudioListeners() {
    player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed && loopMode.value != LoopMode.one) {
        playNext();
      }
    });
  }

  Future<void> loadAndPlayTrack(Map<String, dynamic> track) async {
    currentTrack.value = track;
    
    final audioSource = AudioSource.uri(
      Uri.parse(track['audioUrl']),
      tag: MediaItem(
        id: track['id'].toString(),
        title: track['title'] ?? 'Unknown Title',
        artist: _getArtistName(track['artist']),
        artUri: Uri.parse(track['albumArt'] ?? ''),
      ),
    );

    await player.setAudioSource(audioSource);
    player.play();

    // Auto-fetch suggestions if queue is empty
    if (queue.value.isEmpty && track['id'] != null) {
      final suggestions = await ApiService.getSuggestions(track['id']);
      if (suggestions.isNotEmpty) {
        var newQueue = List<dynamic>.from(queue.value)..addAll(suggestions);
        if (isShuffle.value) newQueue.shuffle(_random);
        queue.value = newQueue;
      }
    }
  }

  void playNext() async {
    if (currentTrack.value != null) _history.add(currentTrack.value!);

    if (queue.value.isNotEmpty) {
      final nextTrack = queue.value.first;
      queue.value = List<dynamic>.from(queue.value)..removeAt(0);
      loadAndPlayTrack(nextTrack);
    } else if (currentTrack.value != null) {
      final suggestions = await ApiService.getSuggestions(currentTrack.value!['id']);
      if (suggestions.isNotEmpty) {
        final nextTrack = suggestions.first;
        var newQueue = suggestions.sublist(1);
        if (isShuffle.value) newQueue.shuffle(_random);
        queue.value = newQueue;
        loadAndPlayTrack(nextTrack);
      }
    }
  }

  void playPrevious() {
    if ((player.position.inSeconds) > 3 || _history.isEmpty) {
      player.seek(Duration.zero);
    } else {
      final prevTrack = _history.removeLast();
      if (currentTrack.value != null) {
        queue.value = [currentTrack.value!, ...queue.value];
      }
      loadAndPlayTrack(prevTrack);
    }
  }

  void togglePlayback() async {
    if (currentTrack.value == null) return;
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  void seek(int pos) {
    player.seek(Duration(milliseconds: pos));
  }

  void toggleShuffle() {
    isShuffle.value = !isShuffle.value;
    if (isShuffle.value && queue.value.isNotEmpty) {
      var shuffled = List<dynamic>.from(queue.value)..shuffle(_random);
      queue.value = shuffled;
    }
  }

  void toggleRepeat() async {
    LoopMode nextMode = loopMode.value == LoopMode.off ? LoopMode.all : 
                        loopMode.value == LoopMode.all ? LoopMode.one : LoopMode.off;
    loopMode.value = nextMode;
    await player.setLoopMode(nextMode == LoopMode.one ? LoopMode.one : LoopMode.off);
  }

  void clearQueue() => queue.value = [];

  String _getArtistName(dynamic artistData) {
    if (artistData == null) return 'Unknown Artist';
    if (artistData is String) return artistData;
    if (artistData is Map) {
      try {
        final primary = artistData['primary'];
        if (primary != null && primary is List && primary.isNotEmpty) {
          return primary.map((a) => a['name'].toString()).join(', ');
        }
      } catch (_) {}
    }
    return 'Unknown Artist';
  }

  void dispose() {
    player.dispose();
  }
}