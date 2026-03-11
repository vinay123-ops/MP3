import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';

class ApiService {
  static const String baseUrl = "https://13.203.223.205.nip.io/v1/music";
  
  // Generic user identity for a standalone app
  static const String currentUser = "LocalUser"; 

  static Future<Map<String, dynamic>> searchSongs(String query, int page) async {
    final response = await http.get(Uri.parse('$baseUrl/search?query=$query&page=$page'));
    if (response.statusCode == 200) return json.decode(response.body);
    throw Exception('Failed to search');
  }

  static Future<List<dynamic>> getSuggestions(String songId) async {
    final response = await http.get(Uri.parse('$baseUrl/$songId/suggestions'));
    if (response.statusCode == 200) return json.decode(response.body)['data'] ?? [];
    return [];
  }

  static Future<String> getLyrics(String songId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$songId/lyrics'));
      if (response.statusCode == 200) return json.decode(response.body)['lyrics'] ?? "No lyrics found... just vibe ✨";
      return "Instrumental or lyrics not found... just vibe ✨";
    } catch (e) {
      return "Could not fetch lyrics right now.";
    }
  }

  static Future<bool> toggleFavorite(Map<String, dynamic> track) async {
    final response = await http.post(
      Uri.parse('$baseUrl/favorites'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'songId': track['id'],
        'title': track['title'],
        'artist': track['artist'],
        'albumArt': track['albumArt'],
        'audioUrl': track['audioUrl'],
        'addedBy': currentUser,
      }),
    );
    if (response.statusCode == 200) return json.decode(response.body)['isLiked'];
    throw Exception('Failed to update vault');
  }

  static Future<List<dynamic>> getSharedFavorites() async {
    final response = await http.get(Uri.parse('$baseUrl/favorites'));
    if (response.statusCode == 200) return json.decode(response.body)['data'] ?? [];
    return [];
  }

  static Future<List<dynamic>> getPlaylists() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/playlists'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'] ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>?> createPlaylist(String name, String description) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/playlists'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'description': description,
          'createdBy': 'User' // Made generic
        }),
      );
      if (response.statusCode == 201) return json.decode(response.body)['data'];
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> addSongToPlaylist(String playlistId, Map<String, dynamic> song) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/playlists/$playlistId/songs'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'songId': song['id'] ?? song['songId'],
          'title': song['title'],
          'artist': song['artist'] is String ? song['artist'] : 'Unknown Artist',
          'albumArt': song['albumArt'],
          'audioUrl': song['audioUrl'],
          'duration': song['duration'] ?? 0,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> removeSongFromPlaylist(String playlistId, String songId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/playlists/$playlistId/songs/$songId'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> deletePlaylist(String playlistId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/playlists/$playlistId'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}