import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/constants/app_constants.dart';

/// Shimmer skeleton that mimics the [JobCard] layout during loading.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.itemCount = 8});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final baseColor = isDark
        ? const Color(0xFF2A2A2A)
        : const Color(0xFFE0E0E0);
    final highlightColor = isDark
        ? const Color(0xFF3A3A3A)
        : const Color(0xFFF5F5F5);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacing16,
          vertical: AppConstants.spacing8,
        ),
        itemCount: itemCount,
        separatorBuilder: (_, __) =>
            const SizedBox(height: AppConstants.spacing12),
        itemBuilder: (_, __) => const _ShimmerJobCard(),
      ),
    );
  }
}

class _ShimmerJobCard extends StatelessWidget {
  const _ShimmerJobCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      padding: const EdgeInsets.all(AppConstants.spacing16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _shimmerBox(48, 48, radius: AppConstants.radiusMedium),
              const SizedBox(width: AppConstants.spacing12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBox(16, double.infinity),
                    const SizedBox(height: AppConstants.spacing8),
                    _shimmerBox(14, 160),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing16),
          Row(
            children: [
              _shimmerBox(14, 100),
              const SizedBox(width: AppConstants.spacing12),
              _shimmerBox(14, 80),
            ],
          ),
        ],
      ),
    );
  }

  Widget _shimmerBox(double height, double width, {double radius = 4}) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
