import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/error_widget.dart';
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
      create: (_) => ProductCubit()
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
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ProductItemModel> _filterBySearch(List<ProductItemModel> products) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return products;
    return products.where((p) => p.name.toLowerCase().contains(q)).toList();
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
    if (state.products.isEmpty) {
      return Center(
        child: Text(
          'لا توجد منتجات في هذا القسم',
          style: getRegularStyle(fontSize: 14, color: Colors.grey),
        ),
      );
    }

    final filtered = _filterBySearch(state.products);
    if (filtered.isEmpty) {
      return Center(
        child: Text(
          'لا توجد نتائج للبحث',
          style: getRegularStyle(fontSize: 14, color: Colors.grey),
        ),
      );
    }

    final showLoader = state.hasMore && _query.trim().isEmpty;
    // This route is pushed over the floating bar, so MediaQuery padding is
    // only the system inset. Keep the last row above that bar.
    final systemBottom =
        MediaQueryData.fromView(View.of(context)).padding.bottom;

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
          24.h + 110.h + systemBottom,
        ),
        physics: const BouncingScrollPhysics(),
        itemCount: filtered.length + (showLoader ? 1 : 0),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (context, i) {
          if (i >= filtered.length) {
            return const Center(
              child: CircularProgressIndicator(
                color: ColorManager.gradientLight,
              ),
            );
          }
          final item = filtered[i];
          return ProductGridCard(
            product: item,
            serviceId: widget.serviceId,
            storeId: widget.storeId,
            showAddButton: false,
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
        onChanged: (value) => setState(() => _query = value),
        style: getRegularStyle(fontSize: 14, color: ColorManager.titleColor),
        decoration: InputDecoration(
          hintText: 'ابحث عن منتج...',
          hintStyle: getRegularStyle(fontSize: 14, color: Colors.grey),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: Colors.grey.shade500,
            size: 22.sp,
          ),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: Colors.grey.shade500,
                    size: 20.sp,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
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
