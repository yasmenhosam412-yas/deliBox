import 'dart:async'; // استيراد Timer للتحكم في توقيت البحث (Debounce)
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/api_handler.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../cart/logic/cart_cubit.dart';
import '../../../favorite/logic/favorite_cubit.dart';
import '../../../product_details/screens/product_details_screen.dart';
import '../../../store/models/store_response_model.dart';
import '../../data/models/product_item_model.dart';
import '../../logic/product_cubit.dart';
import '../../logic/product_state.dart';
import '../widgets/product_grid_card.dart';

class UnifiedProductsScreen extends StatelessWidget {
  final String title;
  final String serviceId;
  final String storeId;

  const UnifiedProductsScreen({
    super.key,
    required this.title,
    required this.serviceId,
    required this.storeId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
      ProductCubit()
        ..fetchProducts(serviceId: serviceId, storeId: storeId),
      child: _ProductsView(
        title: title,
        serviceId: serviceId,
        storeId: storeId,
      ),
    );
  }
}

class _ProductsView extends StatefulWidget {
  final String title;
  final String serviceId;
  final String storeId;

  const _ProductsView({
    required this.title,
    required this.serviceId,
    required this.storeId,
  });

  @override
  State<_ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<_ProductsView> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  /// دالة البحث التي تتصل بالسيرفر مباشرة
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    setState(() {});
    if (query.trim().isEmpty) {
      context.read<ProductCubit>().searchProducts(query: '');
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 600), () {
      if (mounted) {
        context.read<ProductCubit>().searchProducts(query: query);
      }
    });
  }

  Future<void> _onAddTap(BuildContext context, ProductItemModel item) async {
    final messenger = ScaffoldMessenger.of(context);

    if (!item.isAvailable) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('عذراً، نفدت الكمية'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    if (item.options.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ProductDetailsScreen(
                serviceId: widget.serviceId,
                storeId: widget.storeId,
                productId: item.id,
              ),
        ),
      );
      return;
    }

    final cartCubit = context.read<CartCubit>();
    try {
      await cartCubit.addToCart(
        productId: int.parse(item.id),
        quantity: 1,
      );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('تم إضافة المنتج إلى السلة بنجاح'),
            backgroundColor: ColorManager.primaryGreen,
            duration: Duration(seconds: 1),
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

  @override
  Widget build(BuildContext context) {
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
          widget.title,
          style: getBoldStyle(fontSize: 18, color: ColorManager.gradientDark),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE8EEEE)),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: BlocBuilder<ProductCubit, ProductState>(
              builder: (context, state) {
                if (state is ProductLoadingState) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: ColorManager.gradientLight,
                    ),
                  );
                }

                if (state is ProductErrorState) {
                  return CustomErrorWidget(
                    message: state.message,
                    onRetry: () =>
                        context.read<ProductCubit>().fetchProducts(
                          serviceId: widget.serviceId,
                          storeId: widget.storeId,
                        ),
                  );
                }

                if (state is ProductsLoadedState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // إظهار الأقسام فقط إذا كان شريط البحث فارغاً
                      if (state.categories.isNotEmpty &&
                          _searchController.text.isEmpty)
                        _CategoryChips(
                          categories: state.categories,
                          selectedId: state.selectedCategoryId,
                          onSelected: (category) =>
                              context
                                  .read<ProductCubit>()
                                  .selectCategory(category),
                        ),
                      Expanded(child: _buildProductsBody(context, state)),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsBody(BuildContext context, ProductsLoadedState state) {
    if (state.categories.isNotEmpty &&
        state.selectedCategoryId == null &&
        _searchController.text.isEmpty) {
      return const _EmptyState(
        icon: Icons.category_outlined,
        title: 'اختر قسماً لعرض منتجاته',
      );
    }

    final productsToShow = state.products;

    if (productsToShow.isEmpty) {
      if (_searchController.text.isNotEmpty) {
        return _EmptyState(
          icon: Icons.search_off_rounded,
          title: 'لا توجد نتائج للبحث عن "${_searchController.text}"',
        );
      }
      return const _EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'لا توجد منتجات متاحة حالياً',
      );
    }

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      physics: const BouncingScrollPhysics(),
      itemCount: productsToShow.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 14.h,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, i) {
        final item = productsToShow[i];

        item.isFavorite =
            context.read<FavoriteCubit>().isProductFavorite(item.id);

        return ProductGridCard(
          product: item,
          serviceId: widget.serviceId,
          storeId: widget.storeId,
          onFavoriteTap: () {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    item.isFavorite
                        ? 'تمت الإضافة للمفضلة'
                        : 'تم الحذف من المفضلة',
                  ),
                  duration: const Duration(milliseconds: 600),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
          onAddTap: () => _onAddTap(context, item),
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: getRegularStyle(fontSize: 14, color: ColorManager.titleColor),
        decoration: InputDecoration(
          hintText: 'ابحث عن منتج...',
          hintStyle: getRegularStyle(fontSize: 14, color: Colors.grey),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: Colors.grey.shade500,
            size: 22.sp,
          ),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
            icon: Icon(
              Icons.close_rounded,
              color: Colors.grey.shade500,
              size: 20.sp,
            ),
            onPressed: () {
              _searchController.clear();
              // العودة لجلب المنتجات العادية عند مسح البحث
              context.read<ProductCubit>().fetchProducts(
                serviceId: widget.serviceId,
                storeId: widget.storeId,
              );
              setState(() {});
            },
          ),
          filled: true,
          fillColor: const Color(0xFFF4F7F5),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 12.h,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: const BorderSide(
              color: ColorManager.gradientLight,
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final List<StoreCategoryModel> categories;
  final int? selectedId;
  final ValueChanged<StoreCategoryModel> onSelected;

  const _CategoryChips({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: EdgeInsets.only(bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
            child: Text(
              'الأقسام',
              style: getBoldStyle(
                fontSize: 14,
                color: ColorManager.gradientDark,
              ),
            ),
          ),
          SizedBox(
            height: 96.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: categories.length,
              separatorBuilder: (_, _) => SizedBox(width: 12.w),
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = selectedId == category.id;
                final imageUrl = category.iconUrl?.trim() ?? '';

                return InkWell(
                  onTap: () => onSelected(category),
                  borderRadius: BorderRadius.circular(12.r),
                  child: SizedBox(
                    width: 72.w,
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 58.w,
                          height: 58.w,
                          padding: EdgeInsets.all(2.w),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? ColorManager.gradientDark
                                  : const Color(0xFFE1E8E4),
                              width: selected ? 2.2 : 1,
                            ),
                            color: selected
                                ? ColorManager.gradientDark
                                .withValues(alpha: 0.08)
                                : const Color(0xFFF4F7F5),
                          ),
                          child: ClipOval(
                            child: imageUrl.isNotEmpty
                                ? CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              memCacheWidth: 160,
                              placeholder: (_, __) =>
                              const ColoredBox(
                                color: Color(0xFFF0F3F1),
                              ),
                              errorWidget: (_, __, ___) =>
                                  Icon(
                                    Icons.category_rounded,
                                    size: 26.sp,
                                    color: ColorManager.gradientDark,
                                  ),
                            )
                                : Icon(
                              Icons.category_rounded,
                              size: 26.sp,
                              color: ColorManager.gradientDark,
                            ),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: getMediumStyle(
                            fontSize: 11,
                            color: selected
                                ? ColorManager.gradientDark
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;

  const _EmptyState({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56.sp, color: Colors.grey.shade400),
          SizedBox(height: 12.h),
          Text(
            title,
            style: getMediumStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}