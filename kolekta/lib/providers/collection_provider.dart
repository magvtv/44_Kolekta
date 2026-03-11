import 'package:flutter/material.dart';
import '../models/collectible.dart';
import '../models/artist.dart';
import '../models/user.dart' as model;
import '../services/firebase_service.dart';
import '../services/spotify_service.dart';
import '../services/wikipedia_service.dart';

class CollectionProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  final SpotifyService _spotifyService = SpotifyService();
  final WikipediaService _wikipediaService = WikipediaService();

  List<Collectible> _collectibles = [];
  List<Collectible> _unlockedCollectibles = [];
  List<Artist> _artists = [];
  model.User? _currentUser;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Collectible> get collectibles => _collectibles;
  List<Collectible> get unlockedCollectibles => _unlockedCollectibles;
  List<Artist> get artists => _artists;
  model.User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize user & fetch data
  Future<void> initialize(String deviceToken) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Get or create user
      _currentUser = await _firebaseService.getOrCreateUser(deviceToken);

      // 2. Fetch base artist data from Firebase (IDs and Names)
      final baseArtists = await _firebaseService.getAllArtists();
      
      // 3. Enrich artist data from Spotify & Wikipedia REAL-TIME
      List<Artist> enrichedArtists = [];
      for (var baseArtist in baseArtists) {
        try {
          // Spotify Enrichment
          Map<String, dynamic>? spotifyData;
          if (baseArtist.spotifyId != null && baseArtist.spotifyId!.isNotEmpty) {
            spotifyData = await _spotifyService.fetchArtistData(baseArtist.spotifyId!);
          }

          // Wikipedia Enrichment (Bio)
          final wikiBio = await _wikipediaService.fetchBio(baseArtist.name);

          enrichedArtists.add(baseArtist.copyWith(
            bio: wikiBio ?? baseArtist.bio,
            imageUrl: spotifyData?['imageUrl'] ?? baseArtist.imageUrl,
            genre: spotifyData?['genre'] ?? baseArtist.genre,
            popularityScore: spotifyData?['popularityScore'] ?? baseArtist.popularityScore,
            topSongs: (spotifyData?['topSongs'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? baseArtist.topSongs,
          ));
        } catch (e) {
          debugPrint("Enrichment error for ${baseArtist.name}: $e");
          enrichedArtists.add(baseArtist);
        }
      }
      _artists = enrichedArtists;

      // 4. Fetch all collectibles
      _collectibles = await _firebaseService.getAllCollectibles();

      // 5. Filter unlocked for this user
      if (_currentUser != null) {
        _unlockedCollectibles = _collectibles
            .where((c) => _currentUser!.collectedIds.contains(c.id))
            .toList();
      }

      _error = null;
    } catch (e) {
      _error = e.toString();
      debugPrint("Provider Initialization Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get collectibles for a specific artist
  List<Collectible> getCollectiblesForArtist(String artistId) {
    return _collectibles.where((c) => c.artistId == artistId).toList();
  }

  // Unlock a collectible with QR code
  Future<bool> unlockCollectible(String code, String collectibleId) async {
    if (_currentUser == null) return false;
    
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _firebaseService.redeemCode(
        code,
        collectibleId,
        _currentUser!.id,
      );

      if (success) {
        final updatedIds = List<String>.from(_currentUser!.collectedIds)
          ..add(collectibleId);

        _currentUser = _currentUser!.copyWith(
          collectedIds: updatedIds,
          totalPurchases: _currentUser!.totalPurchases + 1,
        );

        final collectible = _collectibles.firstWhere((c) => c.id == collectibleId);
        _unlockedCollectibles.add(collectible.copyWith(isUnlocked: true));
        
        _collectibles = _collectibles.map((c) {
          if (c.id == collectibleId) return c.copyWith(isUnlocked: true);
          return c;
        }).toList();

        await _firebaseService.trackEvent('collectible_unlocked', {
          'collectible_id': collectibleId,
          'rarity': collectible.rarity.name,
        });
      }

      _error = null;
      return success;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> captureEmail(String email) async {
    if (_currentUser != null) {
      await _firebaseService.captureEmail(email, _currentUser!.id);
    }
  }

  Future<void> refresh() async {
    await initialize(_currentUser?.deviceToken ?? 'unknown');
  }
}
