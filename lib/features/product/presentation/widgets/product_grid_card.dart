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
    final basePrice = hasDiscount ? product.discountPrice! : product.basePrice;
    final displayPrice = product.unitPriceFor(product.defaultRequiredSelection);
    final pricedFromOptions =
        displayPrice <= 0 && basePrice <= 0 && product.lowestOptionPrice > 0;
    final radius = compact ? 14.r : 18.r;
    final showAdd = showAddButton && onAddTap != null;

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
            border: Border.all(color: const Color(0xFFE6EEEA)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1B4332).withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(radius),
                      ),
                      child: ColoredBox(
                        color: const Color(0xFFF3F6F4),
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
                    ),
                    PositionedDirectional(
                      top: compact ? 8.h : 10.h,
                      start: compact ? 8.w : 10.w,
                      child: _FavoriteButton(
                        product: product,
                        serviceId: serviceId,
                        storeId: storeId,
                        onFavoriteTap: onFavoriteTap,
                        compact: compact,
                      ),
                    ),
                    PositionedDirectional(
                      top: compact ? 8.h : 10.h,
                      end: compact ? 8.w : 10.w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (product.isBestSeller)
                            const _Badge(
                              label: 'الأكثر مبيعاً',
                              background: Color(0xFFFFF4EC),
                              foreground: Color(0xFFC2410C),
                            ),
                          if (!available) ...[
                            if (product.isBestSeller) SizedBox(height: 6.h),
                            const _Badge(
                              label: 'غير متاح',
                              background: ColorManager.error,
                              foreground: Colors.white,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 8.w : 12.w,
                  compact ? 8.h : 10.h,
                  compact ? 8.w : 12.w,
                  compact ? 8.h : 12.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: getBoldStyle(
                        fontSize: compact ? 12 : 14,
                        color: ColorManager.titleColor,
                      ),
                      maxLines: compact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!compact && product.quantity.isNotEmpty) ...[
                      SizedBox(height: 3.h),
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
                    SizedBox(height: compact ? 6.h : 8.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: product.priceDependsOnChoice
                              ? Text(
                                  ProductItemModel.choicePriceLabel,
                                  style: getMediumStyle(
                                    fontSize: compact ? 11 : 12,
                                    color: ColorManager.primaryGreen,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pricedFromOptions
                                          ? 'من ${_formatPrice(displayPrice)} ج.م'
                                          : '${_formatPrice(displayPrice)} ج.م',
                                      style: getBoldStyle(
                                        fontSize: compact ? 13 : 15,
                                        color: ColorManager.gradientDark,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (hasDiscount)
                                      Text(
                                        '${_formatPrice(product.basePrice)} ج.م',
                                        style: getRegularStyle(
                                          fontSize: 11,
                                          color: ColorManager.subtitleColor,
                                        ).copyWith(
                                          decoration:
                                              TextDecoration.lineThrough,
                                          decorationColor:
                                              ColorManager.subtitleColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                        ),
                        if (showAdd) ...[
                          SizedBox(width: 8.w),
                          _AddButton(
                            enabled: available,
                            compact: compact,
                            onTap: onAddTap!,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _Badge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: getBoldStyle(fontSize: 10, color: foreground),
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
      memCacheWidth: 480,
      fadeInDuration: const Duration(milliseconds: 180),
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
        final size = compact ? 28.w : 32.w;

        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.white,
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
                width: size,
                height: size,
                child: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isFav ? const Color(0xFFE11D48) : const Color(0xFF8A9690),
                  size: compact ? 15.sp : 17.sp,
                ),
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
  final bool compact;
  final VoidCallback onTap;

  const _AddButton({
    required this.enabled,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = compact ? 28.w : 32.w;

    return Material(
      color: enabled ? ColorManager.gradientDark : const Color(0xFFE6ECE9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            Icons.add_rounded,
            color: enabled ? Colors.white : const Color(0xFF8A9690),
            size: compact ? 16.sp : 18.sp,
          ),
        ),
      ),
    );
  }
}
