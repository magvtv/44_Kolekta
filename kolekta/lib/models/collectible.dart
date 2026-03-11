import 'package:cloud_firestore/cloud_firestore.dart';

enum Rarity { common, rare, legendary }

class Collectible {
  final String id;
  final String artistId;
  final String artistName;
  final String name;
  final Rarity rarity;
  final int price; // In KES
  final String imageUrl;
  final String? silhouetteUrl; // Phase 0: 2D silhouette
  final String? modelUrl; // Phase 2+: GLTF 3D model
  final int totalSupply;
  final int remainingStock;
  final List<String> traits;
  final bool isUnlocked;
  final DateTime? hypeWindowStart;
  final DateTime? hypeWindowEnd;

  const Collectible({
    required this.id,
    required this.artistId,
    required this.artistName,
    required this.name,
    required this.rarity,
    required this.price,
    required this.imageUrl,
    this.silhouetteUrl,
    this.modelUrl,
    required this.totalSupply,
    required this.remainingStock,
    required this.traits,
    this.isUnlocked = false,
    this.hypeWindowStart,
    this.hypeWindowEnd,
  });

  factory Collectible.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Collectible(
      id: doc.id,
      artistId: data['artistId'] ?? '',
      artistName: data['artistName'] ?? '',
      name: data['name'] ?? '',
      rarity: Rarity.values.firstWhere(
            (r) => r.name == data['rarity'],
        orElse: () => Rarity.common,
      ),
      price: data['price'] ?? 0,
      imageUrl: data['imageUrl'] ?? '',
      silhouetteUrl: data['silhouetteUrl'],
      modelUrl: data['modelUrl'],
      totalSupply: data['totalSupply'] ?? 0,
      remainingStock: data['remainingStock'] ?? 0,
      traits: List<String>.from(data['traits'] ?? []),
      isUnlocked: data['isUnlocked'] ?? false,
      hypeWindowStart: (data['hypeWindowStart'] as Timestamp?)?.toDate(),
      hypeWindowEnd: (data['hypeWindowEnd'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'artistId': artistId,
      'artistName': artistName,
      'name': name,
      'rarity': rarity.name,
      'price': price,
      'imageUrl': imageUrl,
      'silhouetteUrl': silhouetteUrl,
      'modelUrl': modelUrl,
      'totalSupply': totalSupply,
      'remainingStock': remainingStock,
      'traits': traits,
      'isUnlocked': isUnlocked,
      'hypeWindowStart': hypeWindowStart != null ? Timestamp.fromDate(hypeWindowStart!) : null,
      'hypeWindowEnd': hypeWindowEnd != null ? Timestamp.fromDate(hypeWindowEnd!) : null,
    };
  }

  Collectible copyWith({
    String? id,
    String? artistId,
    String? artistName,
    String? name,
    Rarity? rarity,
    int? price,
    String? imageUrl,
    String? silhouetteUrl,
    String? modelUrl,
    int? totalSupply,
    int? remainingStock,
    List<String>? traits,
    bool? isUnlocked,
    DateTime? hypeWindowStart,
    DateTime? hypeWindowEnd,
  }) {
    return Collectible(
      id: id ?? this.id,
      artistId: artistId ?? this.artistId,
      artistName: artistName ?? this.artistName,
      name: name ?? this.name,
      rarity: rarity ?? this.rarity,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      silhouetteUrl: silhouetteUrl ?? this.silhouetteUrl,
      modelUrl: modelUrl ?? this.modelUrl,
      totalSupply: totalSupply ?? this.totalSupply,
      remainingStock: remainingStock ?? this.remainingStock,
      traits: traits ?? this.traits,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      hypeWindowStart: hypeWindowStart ?? this.hypeWindowStart,
      hypeWindowEnd: hypeWindowEnd ?? this.hypeWindowEnd,
    );
  }

  // Helper: Check if hype is active
  bool get isHypeActive {
    if (hypeWindowStart == null || hypeWindowEnd == null) return false;
    final now = DateTime.now();
    return now.isAfter(hypeWindowStart!) && now.isBefore(hypeWindowEnd!);
  }

  // Helper: Get rarity color
  int get rarityColorHex {
    switch (rarity) {
      case Rarity.common:
        return 0xFFB0B0B0; // Grey
      case Rarity.rare:
        return 0xFF00E5FF; // Cyan
      case Rarity.legendary:
        return 0xFFD50000; // Red
    }
  }
}