import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalDataService {
  static const String _favoritesKey = 'local_favorites';
  static const String _playlistsKey = 'local_playlists';

  static late SharedPreferences _prefs;

  // Call this once in main.dart
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // --- FAVORITES (VAULT) ---
  static List<dynamic> getFavorites() {
    final String? data = _prefs.getString(_favoritesKey);
    return data != null ? json.decode(data) as List<dynamic> : [];
  }

  static Future<bool> toggleFavorite(Map<String, dynamic> track) async {
    List<dynamic> favorites = getFavorites();
    final trackId = track['id'] ?? track['songId'];
    final existingIndex = favorites.indexWhere((t) => (t['id'] ?? t['songId']) == trackId);
    
    bool isAdded;
    if (existingIndex >= 0) {
      favorites.removeAt(existingIndex); // Remove if already exists
      isAdded = false;
    } else {
      favorites.insert(0, track); // Add to top
      isAdded = true;
    }
    await _prefs.setString(_favoritesKey, json.encode(favorites));
    return isAdded;
  }

  // --- CUSTOM PLAYLISTS ---
  static List<dynamic> getPlaylists() {
    final String? data = _prefs.getString(_playlistsKey);
    return data != null ? json.decode(data) as List<dynamic> : [];
  }

  static Future<Map<String, dynamic>> createPlaylist(String name) async {
    List<dynamic> playlists = getPlaylists();
    final newPlaylist = {
      '_id': DateTime.now().millisecondsSinceEpoch.toString(), // Unique ID based on time
      'name': name,
      'createdBy': 'Me',
      'songs': [],
      'coverImage': null,
    };
    playlists.add(newPlaylist);
    await _prefs.setString(_playlistsKey, json.encode(playlists));
    return newPlaylist;
  }

  static Future<bool> addSongToPlaylist(String playlistId, Map<String, dynamic> song) async {
    List<dynamic> playlists = getPlaylists();
    final pIndex = playlists.indexWhere((p) => p['_id'] == playlistId);
    if (pIndex >= 0) {
      List<dynamic> songs = playlists[pIndex]['songs'] ?? [];
      // Prevent duplicates
      if (!songs.any((s) => (s['id'] ?? s['songId']) == (song['id'] ?? song['songId']))) {
        songs.add(song);
        playlists[pIndex]['songs'] = songs;
        // Update cover image to the first song added
        if (playlists[pIndex]['coverImage'] == null) {
          playlists[pIndex]['coverImage'] = song['albumArt'];
        }
        await _prefs.setString(_playlistsKey, json.encode(playlists));
        return true;
      }
    }
    return false;
  }

  static Future<bool> removeSongFromPlaylist(String playlistId, String songId) async {
    List<dynamic> playlists = getPlaylists();
    final pIndex = playlists.indexWhere((p) => p['_id'] == playlistId);
    if (pIndex >= 0) {
      List<dynamic> songs = playlists[pIndex]['songs'] ?? [];
      songs.removeWhere((s) => (s['id'] ?? s['songId']) == songId);
      playlists[pIndex]['songs'] = songs;
      if (songs.isEmpty) playlists[pIndex]['coverImage'] = null; // Clear cover if empty
      await _prefs.setString(_playlistsKey, json.encode(playlists));
      return true;
    }
    return false;
  }

  static Future<bool> deletePlaylist(String playlistId) async {
    List<dynamic> playlists = getPlaylists();
    playlists.removeWhere((p) => p['_id'] == playlistId);
    await _prefs.setString(_playlistsKey, json.encode(playlists));
    return true;
  }
}