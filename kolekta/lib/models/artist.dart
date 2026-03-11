import 'package:cloud_firestore/cloud_firestore.dart';

class Artist {
  final String id;
  final String name;
  final String bio;
  final String imageUrl;
  final String? spotifyId;
  final List<String> topSongs;
  final String genre;
  final int popularityScore;
  final List<String> iconicProps;
  final DateTime createdAt;

  const Artist({
    required this.id,
    required this.name,
    required this.bio,
    required this.imageUrl,
    this.spotifyId,
    required this.topSongs,
    required this.genre,
    required this.popularityScore,
    required this.iconicProps,
    required this.createdAt,
  });

  // Factory constructor for Firestore
  factory Artist.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Artist(
      id: doc.id,
      name: data['name'] ?? '',
      bio: data['bio'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      spotifyId: data['spotifyId'],
      topSongs: List<String>.from(data['topSongs'] ?? []),
      genre: data['genre'] ?? 'Unknown',
      popularityScore: data['popularityScore'] ?? 0,
      iconicProps: List<String>.from(data['iconicProps'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'bio': bio,
      'imageUrl': imageUrl,
      'spotifyId': spotifyId,
      'topSongs': topSongs,
      'genre': genre,
      'popularityScore': popularityScore,
      'iconicProps': iconicProps,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Immutability for performance: avoids full object rebuild
  Artist copyWith({
    String? id,
    String? name,
    String? bio,
    String? imageUrl,
    String? spotifyId,
    List<String>? topSongs,
    String? genre,
    int? popularityScore,
    List<String>? iconicProps,
    DateTime? createdAt,
  }) {
    return Artist(
      id: id ?? this.id,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      imageUrl: imageUrl ?? this.imageUrl,
      spotifyId: spotifyId ?? this.spotifyId,
      topSongs: topSongs ?? this.topSongs,
      genre: genre ?? this.genre,
      popularityScore: popularityScore ?? this.popularityScore,
      iconicProps: iconicProps ?? this.iconicProps,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}