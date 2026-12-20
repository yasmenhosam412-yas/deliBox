import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

/// Horizontal store row matching the restaurants list design:
/// image · name + verified · stars · delivery time · open/closed badge.
class StoreCard extends StatelessWidget {
  final String name;
  final String imagePath;
  final double rating;
  final String deliveryTime;
  final bool isOpen;
  final bool isVerified;
  final String description;
  final bool showStoreMeta;
  final VoidCallback onTap;

  const StoreCard({
    super.key,
    required this.name,
    required this.imagePath,
    required this.rating,
    required this.deliveryTime,
    this.description = '',
    this.isOpen = true,
    this.isVerified = true,
    this.showStoreMeta = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isOpen ? const Color(0xFF2E7D32) : const Color(0xFFC62828);

    return Opacity(
      opacity: isOpen ? 1 : 0.72,
      child: InkWell(
        // Closed stores cannot be opened.
        onTap: isOpen ? onTap : null,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFE8EEEE)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _StoreImage(imagePath: imagePath),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              style: getBoldStyle(
                                fontSize: 15,
                                color: ColorManager.titleColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isVerified) ...[
                            SizedBox(width: 4.w),
                            Icon(
                              Icons.verified_rounded,
                              color: const Color(0xFF1E88E5),
                              size: 16.sp,
                            ),
                          ],
                        ],
                      ),
                      if (showStoreMeta) ...[
                        SizedBox(height: 6.h),
                        _StarRow(rating: rating),
                        SizedBox(height: 6.h),
                        Text(
                          deliveryTime,
                          style: getMediumStyle(
                            fontSize: 12,
                            color: ColorManager.primaryGreen,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ] else if (description.trim().isNotEmpty) ...[
                        SizedBox(height: 6.h),
                        Text(
                          description.trim(),
                          style: getRegularStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    isOpen ? 'مفتوح' : 'مغلق',
                    style: getBoldStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StoreImage extends StatelessWidget {
  final String imagePath;

  const _StoreImage({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    final hasNetwork = imagePath.startsWith('http');

    return Container(
      width: 72.w,
      height: 72.w,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7F5),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE8EEEE)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: hasNetwork
            ? CachedNetworkImage(
                imageUrl: imagePath,
                fit: BoxFit.cover,
                memCacheWidth: 220,
                fadeInDuration: const Duration(milliseconds: 200),
                placeholder: (_, _) => const Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ColorManager.gradientLight,
                    ),
                  ),
                ),
                errorWidget: (_, _, _) => Icon(
                  Icons.storefront_rounded,
                  color: Colors.grey.shade400,
                  size: 28.sp,
                ),
              )
            : imagePath.isNotEmpty
                ? Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.storefront_rounded,
                      color: Colors.grey.shade400,
                      size: 28.sp,
                    ),
                  )
                : Icon(
                    Icons.storefront_rounded,
                    color: Colors.grey.shade400,
                    size: 28.sp,
                  ),
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  final double rating;

  const _StarRow({required this.rating});

  @override
  Widget build(BuildContext context) {
    final filled = rating.round().clamp(0, 5);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < filled ? Icons.star_rounded : Icons.star_border_rounded,
          color: const Color(0xFFFFC107),
          size: 16.sp,
        );
      }),
    );
  }
}
