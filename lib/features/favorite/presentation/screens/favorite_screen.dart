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

          final List<
              ProductItemModel> products = (state is FavoriteUpdatedState)
              ? state.favoriteProducts
              : favoriteCubit.favorites;

          if (products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 80.w,
                      color: Colors.grey.shade300),
                  SizedBox(height: 16.h),
                  Text(
                    "لا توجد منتجات في المفضلة حالياً",
                    style: getRegularStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // عرض قائمة المنتجات
          return ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            itemCount: products.length,
            separatorBuilder: (_, __) => SizedBox(height: 12.h),
            itemBuilder: (context, index) {
              final product = products[index];
              return _FavoriteItemCard(
                  product: product, favoriteCubit: favoriteCubit);
            },
          );
        },
      ),
    );
  }
}

class _FavoriteItemCard extends StatelessWidget {
  final ProductItemModel product;
  final FavoriteCubit favoriteCubit;

  const _FavoriteItemCard({required this.product, required this.favoriteCubit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          // صورة المنتج
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: SizedBox(
              width: 70.w,
              height: 70.w,
              child: product.imageUrl.isNotEmpty
                  ? Image.network(
                product.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(),
              )
                  : _buildPlaceholder(),
            ),
          ),
          SizedBox(width: 12.w),
          // تفاصيل المنتج
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              textDirection: TextDirection.rtl,
              children: [
                Text(
                  product.name,
                  style: getBoldStyle(fontSize: 15, color: Colors.black),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 5.h),
                Text(
                  "${product.price} جنيه",
                  style: getBoldStyle(fontSize: 14, color: Colors.green),
                ),
              ],
            ),
          ),
          // زر الحذف من المفضلة
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () {
              favoriteCubit.toggleFavorite(product);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey.shade100,
      child: const Icon(Icons.image_not_supported_rounded, color: Colors.grey),
    );
  }
}