import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../service/api/api_service.dart';
import '../product/presentation/widgets/product_grid_card.dart';
import '../product_details/screens/product_details_screen.dart';

import 'logic/store_screen_cubit.dart';
import 'logic/store_screen_state.dart';
import 'repositories/store_screen_repository.dart';

class StoreScreen extends StatelessWidget {
  final String serviceId;
  final String storeId;
  final String storeName;

  const StoreScreen({
    super.key,
    required this.serviceId,
    required this.storeId,
    required this.storeName,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocProvider(
        create: (context) => StoreScreenCubit(
          StoreScreenRepository(ApiService(DioClient().dio)),
        )..fetchStoreData(serviceId, storeId),
        child: Scaffold(
          backgroundColor: const Color(0xFFFDFDFD),
          body: BlocBuilder<StoreScreenCubit, StoreScreenState>(
            builder: (context, state) {
              if (state is StoreScreenLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: ColorManager.gradientLight),
                );
              } else if (state is StoreScreenError) {
                return SafeArea(
                  child: Column(
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: EdgeInsets.all(8.w),
                          child: const BackButton(
                            color: ColorManager.gradientDark,
                          ),
                        ),
                      ),
                      Expanded(
                        child: CustomErrorWidget(
                          message: state.message,
                          onRetry: () => context
                              .read<StoreScreenCubit>()
                              .fetchStoreData(serviceId, storeId),
                        ),
                      ),
                    ],
                  ),
                );
              } else if (state is StoreScreenSuccess) {
                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // 1. صورة المتجر من الـ API
                    SliverAppBar(
                      expandedHeight: 200.h,
                      pinned: true,
                      backgroundColor: Colors.white,
                      elevation: 0,
                      iconTheme: const IconThemeData(color: ColorManager.gradientDark),
                      flexibleSpace: FlexibleSpaceBar(
                        background: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              "https://example.com/logos/carrefour.png",
                              fit: BoxFit.cover,
                              cacheWidth: 900,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset(
                                  "assets/images/market.png",
                                  fit: BoxFit.cover,
                                );
                              },
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.4),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // 2. معلومات المتجر الأساسية
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, -4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  storeName,
                                  style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                                  decoration: BoxDecoration(
                                    color: ColorManager.gradientLight.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                                      SizedBox(width: 4.w),
                                      Text(
                                        "4.8",
                                        style: getBoldStyle(fontSize: 13, color: ColorManager.gradientDark),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Row(
                              children: [
                                const Icon(Icons.access_time_rounded, color: Colors.grey, size: 16),
                                SizedBox(width: 4.w),
                                Text(
                                  "30-40 دقيقة",
                                  style: getRegularStyle(fontSize: 13, color: Colors.grey),
                                ),
                                SizedBox(width: 16.w),
                                const Icon(Icons.delivery_dining_rounded, color: Colors.grey, size: 16),
                                SizedBox(width: 4.w),
                                Text(
                                  "التوصيل: 25 ج.م",
                                  style: getRegularStyle(fontSize: 13, color: Colors.grey),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            Divider(color: Colors.grey.withValues(alpha: 0.15)),
                          ],
                        ),
                      ),
                    ),

                    // 3. شريط الأقسام الأفقية (Categories Header)
                    if (state.categories.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Container(
                          color: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 8.h),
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
                                height: 45.h,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                                  itemCount: state.categories.length,
                                  separatorBuilder: (_, __) => SizedBox(width: 8.w),
                                  itemBuilder: (context, index) {
                                    final categoryName = state.categories[index];
                                    final isSelected =
                                        state.selectedCategory == categoryName;

                                    return GestureDetector(
                                      onTap: () {
                                        context
                                            .read<StoreScreenCubit>()
                                            .filterByCategory(categoryName);
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 8.h,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? ColorManager.gradientDark
                                              : Colors.grey.withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(20.r),
                                        ),
                                        child: Text(
                                          categoryName,
                                          style: getMediumStyle(
                                            fontSize: 13,
                                            color: isSelected
                                                ? Colors.white
                                                : ColorManager.gradientDark,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // 4. عرض المنتجات الخاصة بالمتاجر
                    state.products.isEmpty
                        ? SliverFillRemaining(
                      child: Center(
                        child: Text(
                          "لا توجد منتجات متاحة في هذا القسم",
                          style: getRegularStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ),
                    )
                        : SliverPadding(
                      padding: EdgeInsets.all(16.w),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14.w,
                          mainAxisSpacing: 16.h,
                          childAspectRatio: 0.62,
                        ),
                        delegate: SliverChildBuilderDelegate(
                              (context, index) {
                            final product = state.products[index];
                            return ProductGridCard(
                              product: product,
                              serviceId: serviceId, // 👈 تمرير معرف الخدمة الصحيح
                              storeId: storeId,     // 👈 تمرير معرف المتجر الصحيح
                              onFavoriteTap: () {
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        product.isFavorite
                                            ? 'تمت الإضافة للمفضلة'
                                            : 'تم الحذف من المفضلة',
                                      ),
                                      duration: const Duration(milliseconds: 600),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                              },
                              onAddTap: () {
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
                            );
                          },
                          childCount: state.products.length,
                        ),
                      ),
                    ),
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}