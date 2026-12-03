import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_handler.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../service/api/api_service.dart';
import '../../../cart/logic/cart_cubit.dart';
import '../../../product/data/models/product_item_model.dart';
import '../../../product_details/screens/product_details_screen.dart';
import '../../logic/favorite_cubit.dart';

class FavoriteScreen extends StatelessWidget {
  /// When true (tab inside MainLayout), leave room for the floating nav bar.
  final bool isTab;

  const FavoriteScreen({super.key, this.isTab = false});

  @override
  Widget build(BuildContext context) {
    // When embedded in FavoriteTab, MediaQuery bottom already includes nav clearance.
    final bottomPad =
        isTab ? MediaQuery.of(context).padding.bottom : 24.h;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: ColorManager.gradientDark),
        title: Text(
          'المفضلة',
          style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE8EEEE)),
        ),
      ),
      body: BlocBuilder<FavoriteCubit, FavoriteState>(
        builder: (context, state) {
          final cubit = context.read<FavoriteCubit>();
          final products = state is FavoriteUpdatedState
              ? state.favoriteProducts
              : cubit.favorites;

          if (products.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: isTab ? 60.h : 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 72.sp,
                      color: Colors.grey.shade300,
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      'لا توجد منتجات في المفضلة حالياً',
                      style: getMediumStyle(
                        fontSize: 15,
                        color: ColorManager.subtitleColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'اضغط على القلب في المنتجات لإضافتها هنا',
                      style: getRegularStyle(fontSize: 13, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, bottomPad),
            itemCount: products.length,
            separatorBuilder: (_, _) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              return _FavoriteItemCard(product: products[index]);
            },
          );
        },
      ),
    );
  }
}

class _FavoriteItemCard extends StatefulWidget {
  final ProductItemModel product;

  const _FavoriteItemCard({required this.product});

  @override
  State<_FavoriteItemCard> createState() => _FavoriteItemCardState();
}

class _FavoriteItemCardState extends State<_FavoriteItemCard> {
  var _busy = false;

  ProductItemModel get product => widget.product;

  String _formatPrice(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
  }

  bool get _canOpenDetails {
    final serviceId = product.serviceId?.trim() ?? '';
    final storeId = product.storeId?.trim() ?? '';
    return serviceId.isNotEmpty && storeId.isNotEmpty;
  }

  void _openDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(
          serviceId: product.serviceId!.trim(),
          storeId: product.storeId!.trim(),
          productId: product.id,
        ),
      ),
    );
  }

  Future<bool> _productHasOptions() async {
    if (product.options.isNotEmpty) return true;
    // The saved favorite does not keep the option list, so a stored
    // "no options" flag cannot be trusted. Ask the product itself.
    if (!_canOpenDetails) {
      return product.needsOptions == true || !product.listedPriceProvided;
    }

    final details = await ApiService(DioClient().dio).getProductDetails(
      product.serviceId!.trim(),
      product.storeId!.trim(),
      product.id,
    );
    return details.options.isNotEmpty;
  }

  Future<void> _addToCart() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);

    if (!product.isAvailable) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('عذراً، هذا المنتج غير متاح حالياً'),
            backgroundColor: ColorManager.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    setState(() => _busy = true);
    try {
      final hasOptions = await _productHasOptions();
      if (!mounted) return;
      if (hasOptions) {
        if (_canOpenDetails) {
          _openDetails();
        } else {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('افتح المنتج لاختيار الخيارات قبل إضافته للسلة'),
                backgroundColor: ColorManager.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
        }
        return;
      }
    } catch (_) {
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تعذر التحقق من خيارات المنتج'),
            backgroundColor: ColorManager.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }

    if (!mounted) return;
    final productId = int.tryParse(product.id);
    if (productId == null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تعذر إضافة المنتج للسلة'),
            backgroundColor: ColorManager.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    try {
      await context.read<CartCubit>().addToCart(
            productId: productId,
            quantity: 1,
          );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تم إضافة المنتج إلى السلة'),
            backgroundColor: ColorManager.primaryGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(ApiExceptionHandler.getErrorMessage(error)),
            backgroundColor: ColorManager.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _removeFromFavorites(BuildContext context) {
    context.read<FavoriteCubit>().toggleFavorite(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('تم الحذف من المفضلة'),
          duration: Duration(milliseconds: 800),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrl.trim();

    return Container(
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
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: SizedBox(
                  width: 76.w,
                  height: 76.w,
                  child: imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          memCacheWidth: 240,
                          fadeInDuration: const Duration(milliseconds: 200),
                          placeholder: (_, _) => ColoredBox(
                            color: Colors.grey.shade100,
                            child: const Center(
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: ColorManager.gradientLight,
                                ),
                              ),
                            ),
                          ),
                          errorWidget: (_, _, _) => Image.asset(
                            'assets/images/market.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const _Placeholder(),
                          ),
                        )
                      : Image.asset(
                          'assets/images/market.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const _Placeholder(),
                        ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: getBoldStyle(
                        fontSize: 15,
                        color: ColorManager.titleColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (product.quantity.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        product.quantity,
                        style: getRegularStyle(
                          fontSize: 12,
                          color: ColorManager.subtitleColor,
                        ),
                      ),
                    ],
                    SizedBox(height: 6.h),
                    Text(
                      product.priceDependsOnChoice
                          ? ProductItemModel.choicePriceLabel
                          : '${_formatPrice(product.price)} ج.م',
                      style: getBoldStyle(
                        fontSize: 14,
                        color: ColorManager.gradientDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42.h,
                  child: ElevatedButton.icon(
                    onPressed: product.isAvailable && !_busy
                        ? _addToCart
                        : null,
                    icon: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.add_shopping_cart_rounded, size: 18),
                    label: Text(
                      'أضف للسلة',
                      style: getBoldStyle(fontSize: 13, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.gradientDark,
                      disabledBackgroundColor:
                          ColorManager.gradientDark.withValues(alpha: 0.4),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              SizedBox(
                height: 42.h,
                child: OutlinedButton.icon(
                  onPressed: () => _removeFromFavorites(context),
                  icon: const Icon(
                    Icons.favorite_rounded,
                    color: Colors.redAccent,
                    size: 18,
                  ),
                  label: Text(
                    'إزالة',
                    style: getBoldStyle(fontSize: 13, color: Colors.redAccent),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Color(0xFFFFCDD2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.grey.shade100,
      child: Icon(
        Icons.image_not_supported_rounded,
        color: Colors.grey.shade400,
      ),
    );
  }
}
