import 'package:flutter/material.dart';
import '../models/collectible.dart';
import '../models/user.dart' as model;
import '../services/firebase_service.dart';

class CollectionProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  List<Collectible> _collectibles = [];
  List<Collectible> _unlockedCollectibles = [];
  model.User? _currentUser;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Collectible> get collectibles => _collectibles;
  List<Collectible> get unlockedCollectibles => _unlockedCollectibles;
  model.User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize user & fetch data
  Future<void> initialize(String deviceToken) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get or create user
      _currentUser = await _firebaseService.getOrCreateUser(deviceToken);

      // Fetch all collectibles
      _collectibles = await _firebaseService.getAllCollectibles();

      // Filter unlocked for this user
      if (_currentUser != null) {
        _unlockedCollectibles = _collectibles
            .where((c) => _currentUser!.collectedIds.contains(c.id))
            .toList();
      }

      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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
        // Add to user's collection
        final updatedIds = List<String>.from(_currentUser!.collectedIds)
          ..add(collectibleId);

        _currentUser = _currentUser!.copyWith(
          collectedIds: updatedIds,
          totalPurchases: _currentUser!.totalPurchases + 1,
        );

        // Update unlocked list
        final collectible = _collectibles.firstWhere((c) => c.id == collectibleId);
        _unlockedCollectibles.add(collectible.copyWith(isUnlocked: true));

        // Track analytics event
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

  // Capture email for waitlist (Phase 0 validation)
  Future<void> captureEmail(String email) async {
    if (_currentUser != null) {
      await _firebaseService.captureEmail(email, _currentUser!.id);
    }
  }

  // Refresh data (pull to refresh)
  Future<void> refresh() async {
    await initialize(_currentUser?.deviceToken ?? 'unknown');
  }
}
