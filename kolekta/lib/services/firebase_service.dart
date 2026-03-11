import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:uuid/uuid.dart';
import '../models/collectible.dart';
import '../models/user.dart' as model;

class FirebaseService {
  // Use a getter to access Firestore safely
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      // If Firebase isn't initialized, this will throw. 
      // We catch it here or ensure it's handled in methods.
      throw Exception("Firebase not initialized: $e");
    }
  }

  bool get _isFirebaseReady {
    try {
      Firebase.app();
      return true;
    } catch (_) {
      return false;
    }
  }

  // Get or create user by device token
  Future<model.User> getOrCreateUser(String deviceToken) async {
    if (!_isFirebaseReady) return _mockUser(deviceToken);

    try {
      final userQuery = await _firestore
          .collection('users')
          .where('deviceToken', isEqualTo: deviceToken)
          .limit(1)
          .get();

      if (userQuery.docs.isNotEmpty) {
        return model.User.fromFirestore(userQuery.docs.first);
      }
    } catch (e) {
      print("Firestore error (falling back to mock user): $e");
    }

    return _mockUser(deviceToken);
  }

  model.User _mockUser(String deviceToken) {
    return model.User(
      id: "mock_user_id",
      deviceToken: deviceToken,
      collectedIds: [],
      createdAt: DateTime.now(),
      totalPurchases: 0,
    );
  }

  // Get all collectibles
  Future<List<Collectible>> getAllCollectibles() async {
    if (!_isFirebaseReady) return [];

    try {
      final snapshot = await _firestore.collection('collectibles').get();
      return snapshot.docs.map((doc) => Collectible.fromFirestore(doc)).toList();
    } catch (e) {
      print("Firestore error (returning empty collectibles): $e");
      return [];
    }
  }

  // Redeem QR code
  Future<bool> redeemCode(String code, String collectibleId, String userId) async {
    if (!_isFirebaseReady) return false;

    final codeHash = _hashCode(code);

    try {
      final codeQuery = await _firestore
          .collection('codes')
          .where('codeHash', isEqualTo: codeHash)
          .limit(1)
          .get();

      if (codeQuery.docs.isEmpty) return false;

      final codeDoc = codeQuery.docs.first;
      final codeData = codeDoc.data();

      if (codeData['status'] == 'redeemed') return false;

      await _firestore.runTransaction((transaction) async {
        transaction.update(codeDoc.reference, {
          'status': 'redeemed',
          'redeemedBy': userId,
          'redeemedAt': FieldValue.serverTimestamp(),
        });

        final collectibleRef = _firestore.collection('collectibles').doc(collectibleId);
        transaction.update(collectibleRef, {
          'remainingStock': FieldValue.increment(-1),
        });
      });

      await _firestore.collection('users').doc(userId).update({
        'collectedIds': FieldValue.arrayUnion([collectibleId]),
        'totalPurchases': FieldValue.increment(1),
      });

      return true;
    } catch (e) {
      print("Redeem error: $e");
      return false;
    }
  }

  // Capture email for waitlist
  Future<void> captureEmail(String email, String userId) async {
    if (!_isFirebaseReady) return;
    
    try {
      await _firestore.collection('waitlist').add({
        'email': email,
        'userId': userId,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Email capture error: $e");
    }
  }

  // Track analytics event
  Future<void> trackEvent(String eventName, Map<String, dynamic> params) async {
    print("MOCK ANALYTICS: $eventName $params");
  }

  String _hashCode(String code) {
    var hash = 0;
    for (var i = 0; i < code.length; i++) {
      hash = code.codeUnitAt(i) + ((hash << 5) - hash);
    }
    return hash.toString();
  }
}
