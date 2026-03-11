import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/collectible.dart';
import '../providers/collection_provider.dart';
import 'artist_detail_modal.dart';

class CollectibleCard extends StatelessWidget {
  final Collectible item;
  final bool showLock;

  const CollectibleCard({
    super.key,
    required this.item,
    this.showLock = true,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CollectionProvider>(context, listen: false);

    return GestureDetector(
      onTap: () {
        final artist = provider.artists.firstWhere((a) => a.id == item.artistId);
        final artistCollectibles = provider.getCollectiblesForArtist(item.artistId);
        ArtistDetailModal.show(context, artist, artistCollectibles);
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Color(item.rarityColorHex),
            width: item.isUnlocked ? 2 : 1,
          ),
          boxShadow: item.isUnlocked
              ? [
            BoxShadow(
              color: Color(item.rarityColorHex).withValues(alpha: 0.3),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Card Image
              Positioned.fill(
                child: item.isUnlocked
                    ? CachedNetworkImage(
                  imageUrl: item.silhouetteUrl ?? item.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: const Color(0xFF1A0000),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: const Color(0xFF1A0000),
                    child: const Icon(Icons.image, color: Colors.white24, size: 40),
                  ),
                )
                    : Container(
                  color: const Color(0xFF1A0000),
                  child: const Icon(Icons.lock, color: Colors.white24, size: 40),
                ),
              ),

              // Locked Overlay
              if (!item.isUnlocked && showLock)
                Container(
                  color: Colors.black.withValues(alpha: 0.7),
                  child: const Center(
                    child: Icon(Icons.lock_outline, color: Colors.white54, size: 32),
                  ),
                ),

              // Rarity Badge
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(item.rarityColorHex),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getRarityLabel(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // Bottom Info
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.9),
                        Colors.black.withValues(alpha: 0.6),
                        Colors.transparent,
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.artistName,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),

              // Glow Effect for Legendary
              if (item.rarity == Rarity.legendary && item.isUnlocked)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD50000).withValues(alpha: 0.5),
                          blurRadius: 20,
                          spreadRadius: -5,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRarityLabel() {
    switch (item.rarity) {
      case Rarity.common:
        return 'KADO';
      case Rarity.rare:
        return 'MZIGO';
      case Rarity.legendary:
        return 'CHUMA';
    }
  }
}
