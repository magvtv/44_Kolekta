import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:uuid/uuid.dart';
import '../models/collectible.dart';
import '../models/user.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // Get or create user by device token
  Future<User> getOrCreateUser(String deviceToken) async {
    // Check if user exists
    final userQuery = await _firestore
        .collection('users')
        .where('deviceToken', isEqualTo: deviceToken)
        .limit(1)
        .get();

    if (userQuery.docs.isNotEmpty) {
      return User.fromFirestore(userQuery.docs.first);
    }

    // Create new user
    final userId = const Uuid().v4();
    final newUser = User(
      id: userId,
      deviceToken: deviceToken,
      collectedIds: [],
      createdAt: DateTime.now(),
      totalPurchases: 0,
    );

    await _firestore.collection('users').doc(userId).set(newUser.toFirestore());
    return newUser;
  }

  // Get all collectibles
  Future<List<Collectible>> getAllCollectibles() async {
    final snapshot = await _firestore.collection('collectibles').get();
    return snapshot.docs.map((doc) => Collectible.fromFirestore(doc)).toList();
  }

  // Redeem QR code
  Future<bool> redeemCode(String code, String collectibleId, String userId) async {
    // Hash the code (in production, hash on server)
    final codeHash = _hashCode(code);

    // Find code in database
    final codeQuery = await _firestore
        .collection('codes')
        .where('codeHash', isEqualTo: codeHash)
        .limit(1)
        .get();

    if (codeQuery.docs.isEmpty) {
      return false; // Invalid code
    }

    final codeDoc = codeQuery.docs.first;
    final codeData = codeDoc.data();

    if (codeData['status'] == 'redeemed') {
      return false; // Already used
    }

    // Transaction to prevent double-spending
    await _firestore.runTransaction((transaction) async {
      transaction.update(codeDoc.reference, {
        'status': 'redeemed',
        'redeemedBy': userId,
        'redeemedAt': FieldValue.serverTimestamp(),
      });

      // Decrement stock
      final collectibleRef = _firestore.collection('collectibles').doc(collectibleId);
      transaction.update(collectibleRef, {
        'remainingStock': FieldValue.increment(-1),
      });
    });

    // Add to user's collection
    await _firestore.collection('users').doc(userId).update({
      'collectedIds': FieldValue.arrayUnion([collectibleId]),
      'totalPurchases': FieldValue.increment(1),
    });

    return true;
  }

  // Capture email for waitlist
  Future<void> captureEmail(String email, String userId) async {
    await _firestore.collection('waitlist').add({
      'email': email,
      'userId': userId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Track analytics event
  Future<void> trackEvent(String eventName, Map<String, dynamic> params) async {
    await _analytics.logEvent(name: eventName, parameters: params);
  }

  // Simple hash function (replace with server-side hashing in production)
  String _hashCode(String code) {
    var hash = 0;
    for (var i = 0; i < code.length; i++) {
      hash = code.codeUnitAt(i) + ((hash << 5) - hash);
    }
    return hash.toString();
  }
}