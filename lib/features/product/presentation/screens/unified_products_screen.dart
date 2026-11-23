import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../cart/logic/cart_cubit.dart';
import '../../../favorite/logic/favorite_cubit.dart';
import '../../../product_details/screens/product_details_screen.dart';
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocProvider(
        create: (context) =>
        ProductCubit()
          ..fetchProducts(serviceId: serviceId, storeId: storeId),
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: ColorManager.gradientDark),
            title: Text(
              title,
              style: getBoldStyle(
                  fontSize: 18, color: ColorManager.gradientDark),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded,
                    color: ColorManager.gradientDark, size: 24),
                onPressed: () {},
              )
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  SizedBox(height: 10.h),
                  Expanded(
                    child: BlocBuilder<ProductCubit, ProductState>(
                      builder: (context, state) {
                        if (state is ProductLoadingState) {
                          return const Center(
                            child: CircularProgressIndicator(
                                color: ColorManager.gradientLight),
                          );
                        } else if (state is ProductErrorState) {
                          return CustomErrorWidget(
                            message: state.message,
                            onRetry: () =>
                                context.read<ProductCubit>().fetchProducts(
                                      serviceId: serviceId,
                                      storeId: storeId,
                                    ),
                          );
                        } else if (state is ProductsLoadedState) {
                          final productsList = state.products;

                          if (productsList.isEmpty) {
                            return Center(
                              child: Text(
                                "لا توجد منتجات متاحة حالياً",
                                style: getRegularStyle(
                                    fontSize: 14, color: Colors.grey),
                              ),
                            );
                          }

                          return GridView.builder(
                            padding: EdgeInsets.symmetric(vertical: 8.h),
                            physics: const BouncingScrollPhysics(),
                            itemCount: productsList.length,
                            gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14.w,
                              mainAxisSpacing: 16.h,
                              childAspectRatio: 0.58,
                            ),
                            itemBuilder: (context, i) {
                              final item = productsList[i];
                              item.isFavorite = context.read<FavoriteCubit>().isProductFavorite(item.id);
                              return ProductGridCard(
                                product: item,
                                serviceId: serviceId,
                                storeId: storeId,
                                onFavoriteTap: () {
                                  context.read<FavoriteCubit>().toggleFavorite(item);

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(item.isFavorite ? "تمت الإضافة للمفضلة" : "تم الحذف من المفضلة"),
                                      duration: const Duration(milliseconds: 500),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                onAddTap: () async {
                                  if (!item.isAvailable) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("عذراً، نفدت الكمية"),
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                    return;
                                  }

                                  // إذا كان للمنتج خيارات (Options)، نذهب لصفحة التفاصيل
                                  if (item.options.isNotEmpty) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ProductDetailsScreen(
                                              serviceId: serviceId,
                                              storeId: storeId,
                                              productId: item.id,
                                            ),
                                      ),
                                    );
                                  } else {
                                    // إضافة سريعة للمنتجات التي لا تملك خيارات
                                    final cartCubit = context.read<CartCubit>();
                                    final messenger =
                                    ScaffoldMessenger.of(context);

                                    try {
                                      await cartCubit.addToCart(
                                        productId: int.parse(item.id),
                                        quantity: 1,
                                      );

                                      messenger.showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              "تم إضافة المنتج إلى السلة بنجاح"),
                                          duration: Duration(seconds: 1),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    } catch (e) {
                                      messenger.showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              "عذراً، تعذر إضافة المنتج للسلة"),
                                          backgroundColor: ColorManager.error,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  }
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
      ),
    );
  }
}