import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/widgets/loading_skeleton.dart';
import '../../core/resources/color_manager.dart';
import '../../core/resources/styles_manager.dart';
import '../../core/widgets/error_widget.dart';
import '../product/presentation/screens/category_products_screen.dart';
import '../product_details/screens/product_details_screen.dart';
import 'models/best_seller_model.dart';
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
              return const StoreScreenSkeleton();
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
                  if (state.bestSellers.isNotEmpty)
                    SliverToBoxAdapter(
                      child: _BestSellersSection(
                        items: state.bestSellers,
                        serviceId: serviceId,
                        storeId: storeId,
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

class _BestSellersSection extends StatelessWidget {
  final List<BestSellerModel> items;
  final String serviceId;
  final String storeId;

  const _BestSellersSection({
    required this.items,
    required this.serviceId,
    required this.storeId,
  });

  void _open(BuildContext context, BestSellerModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(
          serviceId: serviceId,
          storeId: storeId,
          productId: item.productId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
          child: Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: const Color(0xFFC2410C),
                size: 20.sp,
              ),
              SizedBox(width: 6.w),
              Text(
                'الأكثر مبيعاً',
                style: getBoldStyle(
                  fontSize: 16,
                  color: ColorManager.gradientDark,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 190.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 4.h),
            itemCount: items.length,
            separatorBuilder: (_, __) => SizedBox(width: 12.w),
            itemBuilder: (context, index) => _BestSellerCard(
              rank: index + 1,
              item: items[index],
              onTap: () => _open(context, items[index]),
            ),
          ),
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}

class _BestSellerCard extends StatelessWidget {
  final int rank;
  final BestSellerModel item;
  final VoidCallback onTap;

  const _BestSellerCard({
    required this.rank,
    required this.item,
    required this.onTap,
  });

  Widget _fallbackImage() =>
      Image.asset('assets/images/market.png', fit: BoxFit.cover);

  @override
  Widget build(BuildContext context) {
    final hasImage = item.imageUrl.isNotEmpty;
    final isFirst = rank == 1;

    return SizedBox(
      width: 150.w,
      child: Material(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16.r),
                        ),
                        child: ColoredBox(
                          color: const Color(0xFFF3F6F4),
                          child: hasImage
                              ? CachedNetworkImage(
                                  imageUrl: item.imageUrl,
                                  fit: BoxFit.cover,
                                  memCacheWidth: 400,
                                  fadeInDuration:
                                      const Duration(milliseconds: 180),
                                  placeholder: (_, __) => const SizedBox.shrink(),
                                  errorWidget: (_, __, ___) => _fallbackImage(),
                                )
                              : _fallbackImage(),
                        ),
                      ),
                      PositionedDirectional(
                        top: 8.h,
                        start: 8.w,
                        child: Container(
                          width: 26.w,
                          height: 26.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isFirst
                                ? const Color(0xFFFFF4EC)
                                : Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            '$rank',
                            style: getBoldStyle(
                              fontSize: 12,
                              color: isFirst
                                  ? const Color(0xFFC2410C)
                                  : ColorManager.gradientDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: getBoldStyle(
                          fontSize: 13,
                          color: ColorManager.titleColor,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'تم بيع ${item.totalSold} قطعة',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: getRegularStyle(
                          fontSize: 11,
                          color: ColorManager.subtitleColor,
                        ),
                      ),
                    ],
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
