import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/spotify_config.dart';

class SpotifyService {
  final String clientId = SpotifyConfig.clientId;
  final String clientSecret = SpotifyConfig.clientSecret;
  String? _accessToken;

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
      debugPrint('Spotify Auth Error: $e');
    }
    throw Exception('Failed to get Spotify token');
  }

  // Get artist data by ID
  Future<Map<String, dynamic>?> getArtist(String artistId) async {
    try {
      final token = await _getAccessToken();
      final response = await http.get(
        Uri.parse('https://api.spotify.com/v1/artists/$artistId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint('Spotify Artist Error: $e');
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

  // Fetch full artist data for our model
  Future<Map<String, dynamic>?> fetchArtistData(String artistId) async {
    final artistData = await getArtist(artistId);
    if (artistData == null) return null;

    final topTracks = await getTopTracks(artistId);

    return {
      'name': artistData['name'],
      'spotifyId': artistData['id'],
      'popularityScore': artistData['popularity'] ?? 0,
      'imageUrl': artistData['images']?.isNotEmpty == true
          ? artistData['images'][0]['url']
          : '',
      'genre': artistData['genres']?.isNotEmpty == true
          ? artistData['genres'][0].toString().toUpperCase()
          : 'UNKNOWN',
      'topSongs': topTracks,
    };
  }
}
