import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../favorite/logic/favorite_cubit.dart';
import '../../../product_details/screens/product_details_screen.dart';
import '../../data/models/product_item_model.dart';

class ProductGridCard extends StatelessWidget {
  final ProductItemModel product;
  final String serviceId;
  final String storeId;
  final VoidCallback onFavoriteTap;
  final VoidCallback? onAddTap;
  final bool showAddButton;
  final bool compact;

  const ProductGridCard({
    super.key,
    required this.product,
    required this.serviceId,
    required this.storeId,
    required this.onFavoriteTap,
    this.onAddTap,
    this.showAddButton = true,
    this.compact = false,
  });

  String _formatPrice(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final available = product.isAvailable;
    final hasDiscount =
        product.discountPrice != null && product.discountPrice! > 0;
    final basePrice =
        hasDiscount ? product.discountPrice! : product.basePrice;
    final defaultExtra = product.defaultOptionsPrice;
    final pricedFromOptions =
        defaultExtra <= 0 && basePrice <= 0 && product.lowestOptionPrice > 0;
    final displayPrice = basePrice +
        (defaultExtra > 0
            ? defaultExtra
            : (pricedFromOptions ? product.lowestOptionPrice : 0));
    final radius = compact ? 12.r : 16.r;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailsScreen(
                serviceId: serviceId,
                storeId: storeId,
                productId: product.id,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(radius),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: const Color(0xFFE8EEEE)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(radius),
                      ),
                      child: ColorFiltered(
                        colorFilter: available
                            ? const ColorFilter.mode(
                                Colors.transparent,
                                BlendMode.dst,
                              )
                            : const ColorFilter.mode(
                                Colors.grey,
                                BlendMode.saturation,
                              ),
                        child: _ProductImage(url: product.imageUrl),
                      ),
                    ),
                    if (product.isBestSeller)
                      Positioned(
                        top: 8.h,
                        left: 8.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBE3),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            'الأكثر مبيعاً',
                            style: getBoldStyle(
                              fontSize: 10,
                              color: const Color(0xFFE65100),
                            ),
                          ),
                        ),
                      ),
                    if (!available)
                      Positioned(
                        top: 8.h,
                        left: 8.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: ColorManager.error,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            'غير متاح',
                            style: getBoldStyle(
                              fontSize: 10,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: compact ? 6.h : 8.h,
                      right: compact ? 6.w : 8.w,
                      child: _FavoriteButton(
                        product: product,
                        serviceId: serviceId,
                        storeId: storeId,
                        onFavoriteTap: onFavoriteTap,
                        compact: compact,
                      ),
                    ),
                    if (showAddButton && onAddTap != null)
                      Positioned(
                        bottom: 8.h,
                        right: 8.w,
                        child: _AddButton(
                          enabled: available,
                          onTap: onAddTap!,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 8.w : 10.w,
                    compact ? 6.h : 8.h,
                    compact ? 8.w : 10.w,
                    compact ? 8.h : 10.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: getBoldStyle(
                          fontSize: compact ? 12 : 13,
                          color: ColorManager.titleColor,
                        ),
                        maxLines: compact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (!compact && product.quantity.isNotEmpty) ...[
                        SizedBox(height: 2.h),
                        Text(
                          product.quantity,
                          style: getRegularStyle(
                            fontSize: 11,
                            color: ColorManager.subtitleColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const Spacer(),
                      Row(
                        children: [
                          Text(
                            pricedFromOptions
                                ? 'من ${_formatPrice(displayPrice)} ج.م'
                                : '${_formatPrice(displayPrice)} ج.م',
                            style: getBoldStyle(
                              fontSize: compact ? 12 : 14,
                              color: ColorManager.gradientDark,
                            ),
                          ),
                          if (hasDiscount) ...[
                            SizedBox(width: 6.w),
                            Text(
                              '${_formatPrice(product.basePrice)} ج.م',
                              style: getRegularStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ).copyWith(
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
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
}

class _ProductImage extends StatelessWidget {
  final String url;

  const _ProductImage({required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Image.asset('assets/images/market.png', fit: BoxFit.cover);
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      memCacheWidth: 400,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (_, _) => Container(
        color: const Color(0xFFF4F7F5),
        alignment: Alignment.center,
        child: const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: ColorManager.gradientLight,
          ),
        ),
      ),
      errorWidget: (_, _, _) =>
          Image.asset('assets/images/market.png', fit: BoxFit.cover),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  final ProductItemModel product;
  final String serviceId;
  final String storeId;
  final VoidCallback onFavoriteTap;
  final bool compact;

  const _FavoriteButton({
    required this.product,
    required this.serviceId,
    required this.storeId,
    required this.onFavoriteTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoriteCubit, FavoriteState>(
      builder: (context, state) {
        final isFav =
            context.read<FavoriteCubit>().isProductFavorite(product.id);

        return Material(
          color: Colors.white.withValues(alpha: 0.95),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              context.read<FavoriteCubit>().toggleFavorite(
                    product,
                    serviceId: serviceId,
                    storeId: storeId,
                  );
              onFavoriteTap();
            },
            child: SizedBox(
              width: compact ? 26.w : 32.w,
              height: compact ? 26.w : 32.w,
              child: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? Colors.redAccent : Colors.grey,
                size: compact ? 14.sp : 16.sp,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AddButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onTap;

  const _AddButton({required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled
          ? ColorManager.gradientDark
          : Colors.grey.shade300,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 32.w,
          height: 32.w,
          child: Icon(
            Icons.add_rounded,
            color: enabled ? Colors.white : Colors.grey.shade600,
            size: 18.sp,
          ),
        ),
      ),
    );
  }
}
