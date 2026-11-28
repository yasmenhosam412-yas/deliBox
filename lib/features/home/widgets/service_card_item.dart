import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class ServiceCardItem extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;
  final String badgeText;
  final String tagText;
  final VoidCallback onTap;

  const ServiceCardItem({
    super.key,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.badgeText,
    required this.tagText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasTag = tagText.trim().isNotEmpty;
    final hasBadge = badgeText.trim().isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Ink(
          width: double.infinity,
          height: 158.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _ServiceImage(url: imagePath),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.82),
                        Colors.black.withValues(alpha: 0.15),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                if (hasTag || hasBadge)
                  PositionedDirectional(
                    top: 12.h,
                    start: 12.w,
                    child: Row(
                      children: [
                        if (hasTag)
                          _Chip(
                            text: tagText,
                            background: Colors.white,
                            foreground: ColorManager.gradientDark,
                          ),
                        if (hasTag && hasBadge) SizedBox(width: 6.w),
                        if (hasBadge)
                          _Chip(
                            text: badgeText,
                            background: ColorManager.gradientLight,
                            foreground: Colors.white,
                            icon: Icons.flash_on_rounded,
                          ),
                      ],
                    ),
                  ),
                PositionedDirectional(
                  bottom: 14.h,
                  start: 14.w,
                  end: 60.w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: getBoldStyle(fontSize: 18, color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (description.trim().isNotEmpty) ...[
                        SizedBox(height: 3.h),
                        Text(
                          description,
                          style: getRegularStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                PositionedDirectional(
                  bottom: 14.h,
                  end: 14.w,
                  child: CircleAvatar(
                    radius: 17.r,
                    backgroundColor: Colors.white.withValues(alpha: 0.95),
                    child: _directionalIcon(
                      context,
                      Icons.arrow_back_rounded,
                      color: ColorManager.primaryGreen,
                      size: 18.sp,
                    ),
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

Widget _directionalIcon(
  BuildContext context,
  IconData icon, {
  required double size,
  required Color color,
}) {
  final glyph = Icon(icon, size: size, color: color);
  if (Directionality.of(context) != TextDirection.rtl) return glyph;
  return Transform.flip(flipX: true, child: glyph);
}

class _ServiceImage extends StatelessWidget {
  final String url;

  const _ServiceImage({required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return ColoredBox(
        color: Colors.grey.shade300,
        child: Icon(
          Icons.category_rounded,
          color: Colors.grey.shade500,
          size: 48.sp,
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      memCacheWidth: 800,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (_, _) => ColoredBox(
        color: Colors.grey.shade200,
        child: const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: ColorManager.gradientLight,
            ),
          ),
        ),
      ),
      errorWidget: (_, _, _) => ColoredBox(
        color: Colors.grey.shade300,
        child: Icon(
          Icons.broken_image_rounded,
          color: Colors.grey.shade500,
          size: 40.sp,
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;
  final IconData? icon;

  const _Chip({
    required this.text,
    required this.background,
    required this.foreground,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: foreground, size: 12.sp),
            SizedBox(width: 2.w),
          ],
          Text(text, style: getBoldStyle(fontSize: 11, color: foreground)),
        ],
      ),
    );
  }
}
