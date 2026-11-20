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
  final VoidCallback onAddTap;

  const ProductGridCard({
    super.key,
    required this.product,
    required this.serviceId,
    required this.storeId,
    required this.onFavoriteTap,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 160.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: product.imageUrl.isNotEmpty
                        ? Image.network(
                      product.imageUrl,
                      fit: BoxFit.cover,
                      cacheWidth: 400,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          "assets/images/market.png",
                          fit: BoxFit.cover,
                        );
                      },
                    )
                        : Image.asset(
                      "assets/images/market.png",
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                if (product.isBestSeller)
                  Positioned(
                    top: 10.h,
                    left: 10.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBE3),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        "الأكثر مبيعاً",
                        style: getBoldStyle(fontSize: 10, color: const Color(0xFFE65100)),
                      ),
                    ),
                  ),

                Positioned(
                  top: 8.h,
                  right: 8.w,
                  child: GestureDetector(
                    onTap: () {
                      context.read<FavoriteCubit>().toggleFavorite(product);
                    },
                    child: CircleAvatar(
                      radius: 14.r,
                      backgroundColor: Colors.white.withValues(alpha: 0.9),
                      child: BlocBuilder<FavoriteCubit, FavoriteState>(
                        builder: (context, state) {
                          final favoriteCubit = context.read<FavoriteCubit>();
                          final isFav = favoriteCubit.isProductFavorite(product.id);

                          return InkWell(
                            onTap: () {
                              favoriteCubit.toggleFavorite(product);
                            },
                            child: Icon(
                              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              color: isFav ? Colors.redAccent : Colors.grey,
                              size: 16.sp,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                Positioned(
                  bottom: 8.h,
                  right: 8.w,
                  child: GestureDetector(
                    onTap: onAddTap,
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: ColorManager.primaryGreen,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            product.name,
            style: getMediumStyle(fontSize: 13, color: ColorManager.gradientDark),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2.h),
          Text(
            product.quantity,
            style: getRegularStyle(fontSize: 11, color: Colors.grey),
          ),
          SizedBox(height: 4.h),
          Text(
            "جنيه ${product.price}",
            style: getBoldStyle(fontSize: 14, color: ColorManager.gradientDark),
          ),
        ],
      ),
    );
  }
}