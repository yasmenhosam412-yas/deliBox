import 'dart:async'; // استيراد Timer للبحث
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../favorite/logic/favorite_cubit.dart'; // استيراد المفضلة
import '../../data/models/product_item_model.dart';
import '../../logic/product_cubit.dart';
import '../../logic/product_state.dart';
import '../widgets/product_grid_card.dart';

class CategoryProductsScreen extends StatelessWidget {
  final String serviceId;
  final String storeId;
  final int categoryId;
  final String categoryName;

  const CategoryProductsScreen({
    super.key,
    required this.serviceId,
    required this.storeId,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
      ProductCubit()
        ..fetchProductsByCategory(
          serviceId: serviceId,
          storeId: storeId,
          categoryId: categoryId,
          categoryName: categoryName,
        ),
      child: _CategoryProductsView(
        serviceId: serviceId,
        storeId: storeId,
        categoryId: categoryId,
        categoryName: categoryName,
      ),
    );
  }
}

class _CategoryProductsView extends StatefulWidget {
  final String serviceId;
  final String storeId;
  final int categoryId;
  final String categoryName;

  const _CategoryProductsView({
    required this.serviceId,
    required this.storeId,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<_CategoryProductsView> createState() => _CategoryProductsViewState();
}

class _CategoryProductsViewState extends State<_CategoryProductsView> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // دالة البحث عبر السيرفر مع تأخير (Debounce)
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      if (mounted) {
        // استدعاء دالة البحث من السيرفر (تأكد من تمرير query بالاسم)
        context.read<ProductCubit>().searchProducts(query: query);
      }
    });
    setState(() {}); // لتحديث أيقونة الـ X
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: ColorManager.gradientDark),
        title: Text(
          widget.categoryName,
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
                        context.read<ProductCubit>().fetchProductsByCategory(
                          serviceId: widget.serviceId,
                          storeId: widget.storeId,
                          categoryId: widget.categoryId,
                          categoryName: widget.categoryName,
                        ),
                  );
                }

                if (state is ProductsLoadedState) {
                  return _buildProductsBody(context, state);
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
    final favoriteCubit = context.read<FavoriteCubit>();
    final products = state.products;

    if (products.isEmpty) {
      return Center(
        child: Text(
          _searchController.text.isEmpty
              ? 'لا توجد منتجات في هذا القسم'
              : 'لا توجد نتائج للبحث عن "${_searchController.text}"',
          style: getRegularStyle(fontSize: 14, color: Colors.grey),
        ),
      );
    }

    // Loader للصفحات الإضافية (Pagination) فقط في حالة عدم وجود بحث
    final showLoader = state.hasMore && _searchController.text.isEmpty;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 200) {
          context.read<ProductCubit>().loadMore();
        }
        return false;
      },
      child: GridView.builder(
        padding: EdgeInsets.fromLTRB(
          16.w,
          8.h,
          16.w,
          24.h + MediaQuery
              .of(context)
              .padding
              .bottom,
        ),
        physics: const BouncingScrollPhysics(),
        itemCount: products.length + (showLoader ? 1 : 0),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 0.65, // تعديل بسيط ليناسب التصميم
        ),
        itemBuilder: (context, i) {
          if (i >= products.length) {
            return const Center(
              child: CircularProgressIndicator(
                color: ColorManager.gradientLight,
              ),
            );
          }
          final item = products[i];

          // مزامنة حالة المفضلة من الكيوبيت العالمي
          item.isFavorite = favoriteCubit.isProductFavorite(item.id);

          return ProductGridCard(
            product: item,
            serviceId: widget.serviceId,
            storeId: widget.storeId,
            showAddButton: true,
            // تفعيل زر الإضافة إذا كنت تريد ذلك
            onFavoriteTap: () {
              // تنفيذ عملية الإضافة/الحذف فعلياً في الكيوبيت
              favoriteCubit.toggleFavorite(
                item,
                serviceId: widget.serviceId,
                storeId: widget.storeId,
              );
              setState(() {}); // تحديث محلي لتغيير لون القلب فوراً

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
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged, // تم تغييرها لتستخدم دالة السيرفر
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
              // العودة لمنتجات القسم الأصلية عند مسح البحث
              context.read<ProductCubit>().fetchProductsByCategory(
                serviceId: widget.serviceId,
                storeId: widget.storeId,
                categoryId: widget.categoryId,
                categoryName: widget.categoryName,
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