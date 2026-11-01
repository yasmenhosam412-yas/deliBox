import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../data/repositories/sub_category_repository.dart';
import '../../data/web_services/sub_category_api_service.dart';
import '../../manager/sub_category_cubit.dart';
import '../../manager/sub_category_state.dart';
import '../../widgets/store_card.dart';

class SubCategoryScreen extends StatelessWidget {
  final String categoryTitle;
  final String serviceId;

  const SubCategoryScreen({
    super.key,
    required this.categoryTitle,
    required this.serviceId,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> innerCategoryTitles = categoryTitle == "مطاعم وكافيهات"
        ? const ["برجر", "بيتزا", "مشويات", "حلويات", "مشروبات", "شاورما"]
        : const ["أجبان", "منظفات", "معلبات", "مجمدات", "مخبوزات", "زيوت"];

    return BlocProvider(
      create: (context) => SubCategoryCubit(
        SubCategoryRepository(SubCategoryApiService()),
      )..fetchStores( serviceId),

      child: Scaffold(
        backgroundColor: const Color(0xFFFDFDFD),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: ColorManager.gradientDark),
          title: Text(
            categoryTitle,
            style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
          ),
        ),
        body: SafeArea(
          child: BlocBuilder<SubCategoryCubit, SubCategoryState>(
            builder: (context, state) {
              if (state is SubCategoryLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: ColorManager.gradientLight),
                );
              } else if (state is SubCategoryError) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Text(
                      state.message,
                      style: getMediumStyle(fontSize: 14, color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              } else if (state is SubCategorySuccess) {
                final stores = state.stores;

                return ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    SizedBox(height: 12.h),

                    SizedBox(
                      height: 100.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        itemCount: innerCategoryTitles.length,
                        separatorBuilder: (_, __) => SizedBox(width: 14.w),
                        itemBuilder: (context, index) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 60.w,
                                height: 60.w,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(color: ColorManager.gradientLight.withValues(alpha: 0.15)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.03),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.storefront_rounded,
                                  color: ColorManager.gradientLight,
                                  size: 24,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                innerCategoryTitles[index],
                                style: getMediumStyle(fontSize: 12, color: ColorManager.gradientDark),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Divider(height: 24.h, color: Colors.grey.withValues(alpha: 0.15)),

                          Text(
                            "المتاجر المتاحة",
                            style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
                          ),
                          SizedBox(height: 12.h),

                          stores.isEmpty
                              ? Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.h),
                              child: Text(
                                "لا توجد متاجر متاحة حالياً",
                                style: getMediumStyle(fontSize: 14, color: Colors.grey),
                              ),
                            ),
                          )
                              : ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: stores.length,
                            separatorBuilder: (_, __) => SizedBox(height: 12.h),
                            itemBuilder: (context, i) {
                              final store = stores[i];
                              return StoreCard(
                                name: store.name,
                                imagePath: store.imagePath,
                                rating: store.rating,
                                deliveryTime: store.deliveryTime,
                                deliveryPrice: store.deliveryPrice,
                                hasOffers: store.hasOffers,
                                exceptionalTag: store.tag,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    Routes.store,
                                    arguments: {'serviceId': serviceId.toString(),
                                      'storeId': store.id.toString(),
                                      'storeName': store.name
                                      },
                                  );
                                },
                              );
                            },
                          ),
                          SizedBox(height: 20.h),
                        ],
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