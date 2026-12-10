import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/tempat_makan_model.dart';
import 'star_rating_widget.dart';

/// Item baris daftar tempat makan (vertical list).
class TempatMakanListItem extends StatelessWidget {
  final TempatMakanModel tempat;
  final VoidCallback? onTap;

  const TempatMakanListItem({
    super.key,
    required this.tempat,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Thumbnail foto (72x72)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 72,
                height: 72,
                child: _buildImage(),
              ),
            ),
            const SizedBox(width: 12),
            // Nama + alamat
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tempat.nama,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.charcoalText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tempat.alamat,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.mutedGreyText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Rating bintang + label
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StarRatingDisplay(
                  rating: tempat.ratingRataRata,
                  size: 16,
                ),
                const SizedBox(height: 2),
                Text(
                  tempat.jumlahUlasan > 0
                      ? '${tempat.ratingRataRata.toStringAsFixed(1)} Ratings'
                      : 'Belum ada',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.mutedGreyText,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (tempat.fotoUrl.isEmpty) {
      return Container(
        color: AppColors.softOrangeBg,
        child: const Icon(
          Icons.restaurant,
          color: AppColors.primaryOrange,
          size: 32,
        ),
      );
    }

    // Base64 image
    if (tempat.fotoUrl.startsWith('data:') ||
        tempat.fotoUrl.length > 200) {
      try {
        String b64 = tempat.fotoUrl;
        if (b64.contains(',')) b64 = b64.split(',').last;
        return Image.memory(
          base64Decode(b64),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholder(),
        );
      } catch (_) {
        return _placeholder();
      }
    }

    // Network URL
    if (tempat.fotoUrl.startsWith('http')) {
      return Image.network(
        tempat.fotoUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.softOrangeBg,
      child: const Icon(
        Icons.restaurant,
        color: AppColors.primaryOrange,
        size: 32,
      ),
    );
  }
}

/// Kartu rekomendasi tempat makan (horizontal scroll).
class RekomendasiCard extends StatelessWidget {
  final TempatMakanModel tempat;
  final VoidCallback? onTap;

  const RekomendasiCard({
    super.key,
    required this.tempat,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.dividerGrey),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto atas
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              child: SizedBox(
                height: 90,
                width: double.infinity,
                child: _buildImage(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tempat.nama,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.charcoalText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tempat.kategori,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.mutedGreyText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star,
                          size: 14, color: AppColors.starColor),
                      const SizedBox(width: 2),
                      Text(
                        tempat.ratingRataRata.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.charcoalText,
                        ),
                      ),
                      Text(
                        ' (${tempat.jumlahUlasan})',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.mutedGreyText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (tempat.fotoUrl.isEmpty) {
      return Container(
        color: AppColors.softOrangeBg,
        child: const Center(
          child: Icon(Icons.restaurant, color: AppColors.primaryOrange, size: 36),
        ),
      );
    }

    if (tempat.fotoUrl.startsWith('data:') || tempat.fotoUrl.length > 200) {
      try {
        String b64 = tempat.fotoUrl;
        if (b64.contains(',')) b64 = b64.split(',').last;
        return Image.memory(
          base64Decode(b64),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.softOrangeBg,
            child: const Center(
              child: Icon(Icons.restaurant,
                  color: AppColors.primaryOrange, size: 36),
            ),
          ),
        );
      } catch (_) {
        // fall through
      }
    }

    if (tempat.fotoUrl.startsWith('http')) {
      return Image.network(
        tempat.fotoUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: AppColors.softOrangeBg,
          child: const Center(
            child: Icon(Icons.restaurant,
                color: AppColors.primaryOrange, size: 36),
          ),
        ),
      );
    }

    return Container(
      color: AppColors.softOrangeBg,
      child: const Center(
        child: Icon(Icons.restaurant, color: AppColors.primaryOrange, size: 36),
      ),
    );
  }
}
