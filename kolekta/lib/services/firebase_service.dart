import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/collectible.dart';
import '../models/artist.dart';
import '../models/user.dart' as model;

class FirebaseService {
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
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
      collectedIds: ["collectible_1"],
      createdAt: DateTime.now(),
      totalPurchases: 1,
    );
  }

  Future<List<Collectible>> getAllCollectibles() async {
    if (!_isFirebaseReady) return _getMockCollectibles();

    try {
      final snapshot = await _firestore.collection('collectibles').get();
      if (snapshot.docs.isEmpty) return _getMockCollectibles();
      return snapshot.docs.map((doc) => Collectible.fromFirestore(doc)).toList();
    } catch (e) {
      print("Firestore error (returning mock collectibles): $e");
      return _getMockCollectibles();
    }
  }

  List<Collectible> _getMockCollectibles() {
    return [
      Collectible(
        id: "collectible_1",
        artistId: "nyashinski_id",
        artistName: "NYASHINSKI",
        name: "Malaika Gold Edition",
        rarity: Rarity.legendary,
        price: 2500,
        imageUrl: 'https://i.scdn.co/image/ab6761610000e5ebde6665792d4f3b0629696495',
        silhouetteUrl: 'https://via.placeholder.com/400x400/000000/D50000?text=NYASHINSKI',
        totalSupply: 100,
        remainingStock: 42,
        traits: ["Legendary", "Animated", "Audio Clip"],
        isUnlocked: true,
        hypeWindowStart: DateTime.now().subtract(const Duration(days: 1)),
        hypeWindowEnd: DateTime.now().add(const Duration(days: 5)),
      ),
      Collectible(
        id: "collectible_2",
        artistId: "khaligraph_id",
        artistName: "KHALIGRAPH JONES",
        name: "Mazishi Mask",
        rarity: Rarity.rare,
        price: 1200,
        imageUrl: 'https://i.scdn.co/image/ab6761610000e5eb81765942487e9118c4c79401',
        totalSupply: 500,
        remainingStock: 156,
        traits: ["Rare", "3D Accessory"],
        isUnlocked: false,
      ),
      Collectible(
        id: "collectible_3",
        artistId: "sauti_sol_id",
        artistName: "SAUTI SOL",
        name: "Midnight Train Vinyl",
        rarity: Rarity.common,
        price: 500,
        imageUrl: 'https://i.scdn.co/image/ab6761610000e5eb799047900b343715c0e7b89d',
        totalSupply: 1000,
        remainingStock: 890,
        traits: ["Common", "Digital Collectible"],
        isUnlocked: false,
      ),
    ];
  }

  Future<List<Artist>> getAllArtists() async {
    if (!_isFirebaseReady) return _getMockArtists();

    try {
      final snapshot = await _firestore.collection('artists').get();
      if (snapshot.docs.isEmpty) return _getMockArtists();
      return snapshot.docs.map((doc) => Artist.fromFirestore(doc)).toList();
    } catch (e) {
      print("Firestore error (returning mock artists): $e");
      return _getMockArtists();
    }
  }

  List<Artist> _getMockArtists() {
    return [
      Artist(
        id: "nyashinski_id",
        name: "NYASHINSKI",
        bio: "One of Kenya's most versatile artists, from rap to soul-stirring melodies.",
        imageUrl: 'https://i.scdn.co/image/ab6761610000e5ebde6665792d4f3b0629696495',
        spotifyId: '5Z1Yv9u6p6T7Y6N5Q6q7oJ',
        topSongs: ["Malaika", "Properly", "Lucky You"],
        genre: "Afro-Pop / Hip Hop",
        popularityScore: 85,
        iconicProps: ["Gold Mic", "Red Hoodie"],
        createdAt: DateTime.now(),
      ),
      Artist(
        id: "khaligraph_id",
        name: "KHALIGRAPH JONES",
        bio: "The OG of Kenyan Hip Hop, known for his high-speed delivery and lyrical prowess.",
        imageUrl: 'https://i.scdn.co/image/ab6761610000e5eb81765942487e9118c4c79401',
        spotifyId: '2H7uM5K0U5V8kX0eX4lU5Z',
        topSongs: ["Mazishi", "Tuma Kitu", "Yes Bana"],
        genre: "Hip Hop",
        popularityScore: 82,
        iconicProps: ["Crown", "Face Mask"],
        createdAt: DateTime.now(),
      ),
      Artist(
        id: "sauti_sol_id",
        name: "SAUTI SOL",
        bio: "Grammy-winning boy band that has defined a generation of East African music.",
        imageUrl: 'https://i.scdn.co/image/ab6761610000e5eb799047900b343715c0e7b89d',
        spotifyId: '4XpY0n6x5J5v7Y8kR6lM4N',
        topSongs: ["Suzanna", "Midnight Train", "Short N Sweet"],
        genre: "Afro-Pop",
        popularityScore: 88,
        iconicProps: ["Guitar", "Colorful Suit"],
        createdAt: DateTime.now(),
      ),
    ];
  }

  Future<bool> redeemCode(String code, String collectibleId, String userId) async {
    if (!_isFirebaseReady) return true;

    final codeHash = _hashCode(code);
    try {
      final codeQuery = await _firestore
          .collection('codes')
          .where('codeHash', isEqualTo: codeHash)
          .limit(1)
          .get();

      if (codeQuery.docs.isEmpty) return false;
      final codeDoc = codeQuery.docs.first;
      if (codeDoc.data()['status'] == 'redeemed') return false;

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
