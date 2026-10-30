import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../product_details/screens/product_details_screen.dart';
import '../../logic/product_cubit.dart';
import '../../logic/product_state.dart';
import '../widgets/product_grid_card.dart';

class UnifiedProductsScreen extends StatefulWidget {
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
  State<UnifiedProductsScreen> createState() => _UnifiedProductsScreenState();
}

class _UnifiedProductsScreenState extends State<UnifiedProductsScreen> {
  int activeMenuIndex = 0;
  final List<String> topScrollCategories = ["الكل", "مخبوزات طازجة", "معجنات", "مقرمشات"];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocProvider(
        create: (context) => ProductCubit()..fetchProducts(serviceId: widget.serviceId, storeId: widget.storeId),
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: ColorManager.gradientDark),
            title: Text(widget.title, style: getBoldStyle(fontSize: 18, color: ColorManager.gradientDark)),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded, color: ColorManager.gradientDark, size: 24),
                onPressed: () {},
              )
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                SizedBox(height: 10.h),
                SizedBox(
                  height: 95.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    itemCount: topScrollCategories.length,
                    separatorBuilder: (_, __) => SizedBox(width: 16.w),
                    itemBuilder: (context, idx) {
                      final isSelected = activeMenuIndex == idx;
                      return GestureDetector(
                        onTap: () => setState(() => activeMenuIndex = idx),
                        child: Column(
                          children: [
                            Container(
                              width: 54.w,
                              height: 54.w,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? ColorManager.gradientDark : Colors.grey.withValues(alpha: 0.2),
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: const Icon(Icons.storefront_rounded, color: ColorManager.gradientLight, size: 22),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              topScrollCategories[idx],
                              style: isSelected
                                  ? getBoldStyle(fontSize: 11, color: ColorManager.gradientDark)
                                  : getRegularStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 6.h),
                Expanded(
                  child: BlocBuilder<ProductCubit, ProductState>(
                    builder: (context, state) {
                      if (state is ProductLoadingState) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is ProductErrorState) {
                        return Center(child: Text(state.message, style: getRegularStyle(fontSize: 14, color: Colors.red)));
                      } else if (state is ProductsLoadedState) {
                        final productsList = state.products;

                        if (productsList.isEmpty) {
                          return Center(child: Text("لا توجد منتجات متاحة", style: getRegularStyle(fontSize: 14, color: Colors.grey)));
                        }

                        return GridView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                          physics: const BouncingScrollPhysics(),
                          itemCount: productsList.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14.w,
                            mainAxisSpacing: 16.h,
                            childAspectRatio: 0.58,
                          ),
                          itemBuilder: (context, i) {
                            final item = productsList[i];
                            return ProductGridCard(
                              product: item,
                              onFavoriteTap: () {
                                setState(() => item.isFavorite = !item.isFavorite);
                              },
                              onAddTap: () {
                                if (!item.isAvailable) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("عذراً، نفدت الكمية"),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                  return;
                                }

                                if (item.options.isNotEmpty) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailsScreen(product:item),
                                    ),
                                  );
                                } else {}
                              },
                            );
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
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