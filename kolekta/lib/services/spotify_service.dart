import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class SpotifyService {
  final String clientId;
  final String clientSecret;
  String? _accessToken;

  SpotifyService({
    required this.clientId,
    required this.clientSecret,
  });

  // Get access token (cached)
  Future<String> _getAccessToken() async {
    if (_accessToken != null) return _accessToken!;

    try {
      final response = await http.post(
        Uri.parse('https://accounts.spotify.com/api/token'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Basic ${base64Encode(utf8.encode('$clientId:$clientSecret'))}',
        },
        body: {'grant_type': 'client_credentials'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _accessToken = data['access_token'];
        return _accessToken!;
      }
    } catch (e) {
      debugPrint('Spotify API Error: $e');
    }
    throw Exception('Failed to get Spotify token');
  }

  // Search for artist
  Future<Map<String, dynamic>?> searchArtist(String artistName) async {
    try {
      final token = await _getAccessToken();
      final response = await http.get(
        Uri.parse('https://api.spotify.com/v1/search?q=${Uri.encodeComponent(artistName)}&type=artist&limit=1'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['artists']['items'].isNotEmpty) {
          return data['artists']['items'][0];
        }
      }
    } catch (e) {
      debugPrint('Spotify Search Error: $e');
    }
    return null;
  }

  // Get artist's top tracks (Kenya market)
  Future<List<String>> getTopTracks(String artistId) async {
    try {
      final token = await _getAccessToken();
      final response = await http.get(
        Uri.parse('https://api.spotify.com/v1/artists/$artistId/top-tracks?market=KE'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['tracks'] as List)
            .map((track) => track['name'] as String)
            .take(5)
            .toList();
      }
    } catch (e) {
      debugPrint('Spotify Tracks Error: $e');
    }
    return [];
  }

  // Fetch full artist data
  Future<Map<String, dynamic>?> fetchArtistData(String artistName) async {
    final artistData = await searchArtist(artistName);
    if (artistData == null) return null;

    final topTracks = await getTopTracks(artistData['id']);

    return {
      'name': artistData['name'],
      'spotifyId': artistData['id'],
      'popularityScore': artistData['popularity'] ?? 0,
      'imageUrl': artistData['images']?.isNotEmpty == true
          ? artistData['images'][0]['url']
          : '',
      'genre': artistData['genres']?.isNotEmpty == true
          ? artistData['genres'][0]
          : 'Unknown',
      'topSongs': topTracks,
    };
  }
}