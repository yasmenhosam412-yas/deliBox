import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../product/data/models/product_item_model.dart';
import '../../logic/favorite_cubit.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "المفضلة",
          style: getBoldStyle(fontSize: 20, color: Colors.black),
        ),
      ),
      body: BlocBuilder<FavoriteCubit, FavoriteState>(
        builder: (context, state) {
          final favoriteCubit = context.read<FavoriteCubit>();

          List<ProductItemModel> products = [];
          if (state is FavoriteUpdatedState) {
            products = state.favoriteProducts;
          } else {
            products = favoriteCubit.favorites;
          }

          if (products.isEmpty) {
            return Center(
              child: Text(
                "لا توجد منتجات في المفضلة حالياً",
                style: getRegularStyle(fontSize: 15, color: Colors.grey),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.all(16.w),
            itemCount: products.length,
            separatorBuilder: (_, __) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final product = products[index];
              return Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: SizedBox(
                        width: 60.w,
                        height: 60.w,
                        child: product.imageUrl.isNotEmpty
                            ? Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          cacheWidth: 200,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.broken_image_rounded, color: Colors.grey),
                            );
                          },
                        )
                            : Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image_not_supported_rounded, color: Colors.grey),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        textDirection: TextDirection.rtl,
                        children: [
                          Text(
                            product.name,
                            style: getBoldStyle(fontSize: 14, color: Colors.black),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            "${product.price} جنيه",
                            style: getRegularStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        favoriteCubit.toggleFavorite(product);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}