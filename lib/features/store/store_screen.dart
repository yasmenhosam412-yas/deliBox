import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/resources/color_manager.dart';
import '../../core/resources/styles_manager.dart';
import '../../core/widgets/error_widget.dart';
import '../product/presentation/screens/category_products_screen.dart';
import 'logic/store_screen_cubit.dart';
import 'logic/store_screen_state.dart';
import 'models/store_response_model.dart';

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

  void _openCategory(BuildContext context, StoreCategoryModel category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryProductsScreen(
          serviceId: serviceId,
          storeId: storeId,
          categoryId: category.id,
          categoryName: category.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFDFDFD),
        body: BlocBuilder<StoreScreenCubit, StoreScreenState>(
          builder: (context, state) {
            if (state is StoreScreenLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: ColorManager.gradientLight,
                ),
              );
            }

            if (state is StoreScreenError) {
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
            }

            if (state is StoreScreenSuccess) {
              final imageUrl = state.storeImageUrl?.trim() ?? '';
              final hasCategories = state.categories.isNotEmpty;

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    expandedHeight: 200.h,
                    pinned: true,
                    backgroundColor: Colors.white,
                    elevation: 0,
                    iconTheme: const IconThemeData(
                      color: ColorManager.gradientDark,
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          imageUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.cover,
                                  memCacheWidth: 900,
                                  errorWidget: (_, __, ___) => Image.asset(
                                    'assets/images/market.png',
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Image.asset(
                                  'assets/images/market.png',
                                  fit: BoxFit.cover,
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
                  SliverToBoxAdapter(
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24.r),
                        ),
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
                          Text(
                            storeName,
                            style: getBoldStyle(
                              fontSize: 20,
                              color: ColorManager.gradientDark,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            hasCategories
                                ? 'اختر قسماً لعرض منتجاته'
                                : 'لا توجد أقسام حالياً',
                            style: getRegularStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Divider(color: Colors.grey.withValues(alpha: 0.15)),
                        ],
                      ),
                    ),
                  ),
                  if (hasCategories) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                        child: Text(
                          'الأقسام',
                          style: getBoldStyle(
                            fontSize: 16,
                            color: ColorManager.gradientDark,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        16.w,
                        0,
                        16.w,
                        24.h + MediaQuery.of(context).padding.bottom,
                      ),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12.w,
                          mainAxisSpacing: 14.h,
                          childAspectRatio: 0.82,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final category = state.categories[index];
                            return _CategoryTile(
                              category: category,
                              onTap: () => _openCategory(context, category),
                            );
                          },
                          childCount: state.categories.length,
                        ),
                      ),
                    ),
                  ] else
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.category_outlined,
                              size: 48.sp,
                              color: Colors.grey.shade400,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'لا توجد أقسام',
                              style: getBoldStyle(
                                fontSize: 16,
                                color: ColorManager.gradientDark,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'لا توجد أقسام متاحة لهذا المتجر حالياً',
                              style: getRegularStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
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
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final StoreCategoryModel category;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = category.iconUrl?.trim() ?? '';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFE8EEEE)),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(10.w, 12.h, 10.w, 10.h),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F7F5),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            memCacheWidth: 240,
                            placeholder: (_, __) => const ColoredBox(
                              color: Color(0xFFF0F3F1),
                            ),
                            errorWidget: (_, __, ___) => Icon(
                              Icons.category_rounded,
                              size: 32.sp,
                              color: ColorManager.gradientDark,
                            ),
                          )
                        : Icon(
                            Icons.category_rounded,
                            size: 32.sp,
                            color: ColorManager.gradientDark,
                          ),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  category.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: getMediumStyle(
                    fontSize: 12,
                    color: ColorManager.titleColor,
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
